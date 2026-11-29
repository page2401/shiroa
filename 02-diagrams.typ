#import "/book.typ": badge-row, book-page, callout, enable-mermaid, mermaid-diagram

#show: book-page.with(
  title: "02. 流程图与时序图 (Shiroa · Pure Typst)",
  description: "基于 Typst 0.15 html.elem(\"pre\", attrs: (class: \"mermaid\")) 与本地 mermaid@12.3.0 零 CDN 渲染复杂子图、时序图与状态机。",
)

#enable-mermaid()

#badge-row(
  "DOM Target: html.elem(\"pre\")",
  "Renderer: Local Mermaid 12.3.0",
  "Theme Sync: MutationObserver (data-theme)",
)

在标准 Typst 中，若直接书写围栏代码块 ```` ```mermaid ````，Shiroa 默认会将其交由 `zebraw` / `syntect` 当作普通文本块渲染。得益于 Typst `0.15` 的 HTML 导出原语 `html.elem("pre", attrs: (class: "mermaid"), ...)`，我们在 `templates/bench.typ` 中仅用十余行代码便封装了 `#mermaid-diagram(...)` 函数：在 HTML 目标下直接向 DOM 吐出纯净的 `<pre class="mermaid">`，并仅在本页按需挂载本地离线打包的 `vendor/mermaid.min.js`（`v12.3.0`），确保其余纯文本章节零额外 JS 体积负担。

#callout(kind: "note", title: [深浅双色自适应重绘机制])[
  本页脚本通过 `MutationObserver` 监听根节点 `html[data-theme]` 属性变化：当点击右上角主题按钮或在对比工作台中切换深浅模式时，三张复杂图表会自动在 `dark` 与 `default` 配色方案间无损重绘 `<svg>`。
]

= 1. 复杂子图与架构流程图（`flowchart TD`）

测试中文节点标签、子图嵌套（`subgraph`）、虚线边与条件分支在 Typst `raw` 原始块透传下的完整表现：

#mermaid-diagram(caption: [图 2-1：page2401 母版与 Shiroa Pure Typst 派生子仓库双分支发布拓扑])[
  ```mermaid
  flowchart TD
      subgraph MainRepo["主仓库 page2401.github.io"]
          Master["母版 docs/*.md (Pure GFM)"]
          SubPtr["Git Submodule 指针 (sites/*)"]
          Workbench["对比工作台源码 (main)"]
      end

      subgraph SubRepo["各独立派生子仓库 (sites/<id>)"]
          SrcBranch["main 分支: book.typ + 纯正派生版 *.typ"]
          Actions{"GitHub Actions (shiroa v0.4.0-rc2)"}
          PageBranch["page 孤儿分支: 纯静态 HTML/SVG + .nojekyll"]
          SrcBranch --> Actions
          Actions -->|"自动编译发布"| PageBranch
      end

      Master -.->|"按 Typst 函数式范式重写"| SrcBranch
      SubPtr -.->|"跟踪 main 分支"| SrcBranch
      Workbench -->|"对比母版与各派生版差异"| Portal["https://page.2401.xyz/"]
      PageBranch -->|"GitHub Organization Pages"| SubSite["https://page.2401.xyz/shiroa/"]
  ```
]

= 2. 编译管线交互时序图（`sequenceDiagram`）

测试多参与者生命线、`alt` 分支块及激活框（`activate`/`deactivate`）：

#mermaid-diagram(caption: [图 2-2：Shiroa 静态 HTML 编译管线与其他 SSG 流派的构建时序对照])[
  ```mermaid
  sequenceDiagram
      autonumber
      actor Author as 文档作者
      participant Master as 主仓母版 docs/*.md
      participant SubGit as 子模块 main 分支 (*.typ)
      participant CI as GitHub Actions (Shiroa CLI)
      participant Pages as GitHub Pages (page 分支)

      Author->>Master: 编写标准 GFM 基准母版
      Master->>SubGit: 派生重写为纯正 Typst (*.typ) 章节
      SubGit->>CI: 触发 deploy-page.yml 工作流
      activate CI
      alt Rust 静态编译型 (Shiroa --mode static-html)
          CI->>CI: 预编译语义 HTML + 原生 Typst 矢量 SVG 公式 + 本地 Mermaid 挂载点
      else 传统 Markdown / 运行时引擎 (VitePress / Docsify)
          CI->>CI: 外挂 KaTeX Webfont 插件或客户端动态解析 *.md
      end
      CI->>Pages: force_orphan 推送 dist/ 至孤儿分支 page
      deactivate CI
      Pages-->>Author: 同源子路径 /shiroa/ 即刻生效
  ```
]

= 3. 子模块同步状态机（`stateDiagram-v2`）

测试状态机语法与状态迁移说明标签：

#mermaid-diagram(caption: [图 2-3：基准母版至线上子站全链路同步状态机])[
  ```mermaid
  stateDiagram-v2
      [*] --> MasterEdited: 更新主仓母版 docs/*.md
      MasterEdited --> SubmoduleDerived: 同步派生适配至 Shiroa *.typ
      SubmoduleDerived --> SubmodulePushed: 子模块 commit & push origin main
      SubmodulePushed --> PageDeploying: 子仓库 Actions 自动更新 page 分支
      SubmodulePushed --> MainRepoUpdated: 主仓库更新子模块指针并构建对比数据
      PageDeploying --> LiveSynced: 线上渲染与母版源码差异视图全部就绪
      MainRepoUpdated --> LiveSynced: 计算相对母版改动行数完成
      LiveSynced --> [*]
  ```
]

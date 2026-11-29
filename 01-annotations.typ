#import "/book.typ": badge-row, book-page, callout, details-box

// Typst 原生强类型模块级元数据绑定（取代脆弱的 YAML Frontmatter）
#let chapter-meta = (
  id: "01-annotations",
  title: "01. 专属标注与元数据",
  paradigm: "Pure Functional Scripting (#let + #show)",
  zero-plugin-conflict: true,
)

#show: book-page.with(
  title: "01. 专属标注与元数据 (Shiroa · Pure Typst)",
  description: "实测 Typst #let 元数据绑定、零插件用户自定义函数 #callout(...)、html.elem(\"details\") 折叠容器与 GFM > [!NOTE] 语法边界。",
)

#badge-row(
  "Metadata: #let Dictionary",
  "Callouts: Pure Typst Function",
  "Details: html.elem(\"details\")",
)

不同静态网站生成器对“提示框 / 标注（Callouts / Admonitions）”和页面元数据的语法约定存在显著分歧。当从标准 GFM 母版（`01-annotations.md`）派生至 #strong[Shiroa + Typst (`01-annotations.typ`)] 时，最本质的变化是：#strong[元数据与自定义容器不再依赖任何预处理器补丁或第三方插件，而是直接退化为语言内建的变量绑定与普通函数调用]。

= 1. `#let` 与 `#show` 元数据机制（告别 YAML Frontmatter）

在 Markdown 生态中，文档顶部的 `---` YAML 头本质上是宿主框架强加的“带外文本协议”（Docsify 与 mdBook 默认甚至会将其误渲染为水平分割线与二级标题，Starlight 则需外挂 Zod Schema 校验）。而在 Typst 中，页面元数据就是一等公民数据结构：

- *当前页结构化字典*：`#let chapter-meta = (id: "`#raw(chapter-meta.id)`", paradigm: "`#raw(chapter-meta.paradigm)`")`
- *模板挂载规则*：`#show: book-page.with(title: "...", description: "...")`
- *派生观察点*：得益于 Typst 编译器级的词法与类型检查，拼错参数名会在毫秒级编译阶段直接定位到行列号报错，彻底消除了 YAML 缩进错位或冒号未加引号引发的静默故障。

```typ
#let chapter-meta = (
  title: "01. 专属标注与元数据",
  outline-depth: 3,
  strict-zero-cdn: true,
)

#show: book-page.with(
  title: chapter-meta.title,
  description: "编译器级参数校验，无需外部 YAML 解析器或 Zod Schema。",
)
```

= 2. 可编程语义提示块（零插件冲突的 `#callout` 函数）

在 Markdown 体系中，VitePress 使用 `::: tip 标题`、Astro Starlight 强制改为 `:::caution[标题]`、Docsify 使用 `?>` / `!>`、MkDocs 使用 4 空格缩进 `!!! warning`。而在本项目的 `templates/bench.typ` 中，`#callout(kind: ..., title: ...)[...]` 只是一个不到 40 行的普通 Typst 函数——在 HTML 目标下吐出 `<aside class="starlight-aside">`，在 PDF 目标下自动切换为带左侧色条的矢量 `block(...)`：

#callout(kind: "note", title: [默认信息提示块（NOTE）])[
  静态站点对比平台的每个子模块均独立维护 `main`（源码）与 `page`（纯静态构建产物 + `.nojekyll`）双分支，互不污染提交历史。
]

#callout(kind: "tip", title: [性能优化建议（自定义标题语义）])[
  在派生到三冒号体系时，VitePress / VuePress 写作 `::: tip 性能优化建议`，Astro Starlight 必须写作方括号形式 `:::tip[性能优化建议]`；而在 Typst 中直接传参 `#callout(kind: "tip", title: [...])[...]`，标题本身甚至可以嵌入行内代码或数学公式 $cal(O)(1)$。
]

#callout(kind: "warning", title: [版本边界注意（WARNING / CAUTION）])[
  注意区分各派系关键字命名——VitePress 与 VuePress 使用 `warning`，Starlight 使用 `caution`，Docsify 传统语法使用 `!>`；Typst 函数可通过字典映射同时接纳任意自定义枚举值并赋予精确类型签名。
]

#callout(kind: "danger", title: [不可逆分支覆盖警告（DANGER）])[
  自动化流水线在向 `page` 分支推送构建产物时会启用 `force_orphan: true`（或 `git push --force`），切勿在 `page` 分支直接手工修改构建文件！
]

= 3. 可折叠详情容器（`html.elem("details")` 原生交互）

Typst 0.15 引入的 `html.elem` 原语允许在保持 Typst 内容树语义的前提下直出任意原生 HTML5 标签。下方 `#details-box(...)` 内部无缝嵌套了语法高亮代码块、列表以及构建期矢量数学公式：

#details-box("点击展开查看母版与 Pure Typst 折叠容器源码对照")[
  母版 GFM 使用手写 HTML `<details>`，而 Typst 通过 `#details-box(...)` 函数将摘要与正文封装为可复用组件：

  ```typ
  #details-box("点击展开查看详情")[
    折叠容器内直接支持代码块、表格与原生数学公式 $f(x) = x^2 + 1$。
  ]
  ```

  除了代码块，折叠容器内同样原生支持列表、函数调用与构建期 SVG 数学公式 $f(x) = x^2 + 1$，展开前后均无需任何客户端 JS 重排计算。
]

= 4. GitHub 风格引用警报（GFM Alerts）跨语言边界实测

在标准 Typst（`*.typ`）语法中，行首 `>` #strong[并不是] Markdown 的引用块操作符（只会原样输出字面量大于号 `>` 字符），Typst 的标准引用块语法是 `#quote(block: true)[...]`。若将母版三段 GFM 警报文本放入 `#quote(block: true)[...]` 中不做语义转换，其原始 `[!NOTE]` / `[!IMPORTANT]` / `[!CAUTION]` 标记会诚实地按纯文本原样呈现，清晰展现了从 `.md` 迈向独立排版语言 `.typ` 的真实语法边界：

#quote(block: true)[
  \[!NOTE\]
  这是一段标准的 GitHub Flavored Markdown `[!NOTE]` 警报文本，用于检验各生成器对母版语法的零改造直通能力。
]

#quote(block: true)[
  \[!IMPORTANT\]
  跨平台迁移 Markdown 文档时，是否原生兼容 `> [!IMPORTANT]` 与 `> [!WARNING]` 直接决定了母版文档的派生改造成本；而在 Typst 中则统一收敛为 `#callout(...)` 函数调用。
]

#quote(block: true)[
  \[!CAUTION\]
  由于 Typst 是一门独立的编译型排版语言而非 Markdown 方言，`#quote(block: true)[...]` 不会隐式篡改正文开头的 `[!CAUTION]` 字符串，完全遵循显式语义原则。
]

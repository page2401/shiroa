#import "/book.typ": badge-row, book-page, callout, cross-link

#show: book-page.with(
  title: "00. 概览与版本档案 (Shiroa · Pure Typst)",
  description: "page2401/shiroa 纯正 Typst (*.typ) 电子书编译器基准实测子站总览与版本锁定档案。",
)

#badge-row(
  "Engine: Shiroa 0.4.0-rc2",
  "Compiler: Typst 0.15.1",
  "Syntax: Pure *.typ",
  "Diagrams: Mermaid 12.3.0 (Local)",
  "Strict Zero CDN",
)

本子站（`page2401/shiroa`）由主仓库 `page2401.github.io/docs/` 的#strong[标准 GitHub Flavored Markdown（GFM）基准母版]按 #strong[纯正 Typst（`*.typ`）语言范式]完整重写派生而来，用于实测由 Rust 编写的 Typst 在线电子书编译器 #strong[`Shiroa v0.4.0-rc2` + `Typst v0.15.1`] 在 `--mode static-html` 静态 HTML 导出模式与 100% 零外部 CDN 约束下的真实工程表现。

= 1. 锁定版本与技术栈档案

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  table.header([*模块 / 组件*], [*锁定版本*], [*架构角色与实测说明*]),
  [`shiroa`], [`0.4.0-rc2`], [Rust 单体二进制 Typst 电子书构建引擎（内置 `Libertinus Serif` / `DejaVu Sans Mono` 字体与 `elasticlunr` 全文检索索引）],
  [`typst`], [`0.15.1`], [新一代增量编译排版内核；`--mode static-html` 直出语义化 `<h1>`/`<h2>`/`<pre>`/HTML DOM，数学公式内联编译期矢量 SVG `html.frame`],
  [`@preview/shiroa`], [`0.4.0`], [官方书籍元数据与多目标模板包（统一管理 `#book-meta`、`#chapter`、Starlight 静态响应式主题与双色切换）],
  [`@preview/zebraw`], [`0.6.1`], [纯 Typst 代码块增强包，零 Node.js 运行时直出带文件名标题栏、行号、行高亮与一键复制按钮的静态 HTML 代码窗],
  [`mermaid`], [`12.3.0`], [本地 `vendor/mermaid.min.js` 按需挂载（仅图表章节加载），联动 `:root[data-theme]` 深浅色实时重绘 SVG],
)

= 2. 为什么 Typst (`*.typ`) 正在席卷学术与技术文档界？

相比 Markdown 派系（被迫靠 YAML + 三冒号指令 + MDX JSX + KaTeX/MathJax 拼装补丁）、AsciiDoc 派系以及传统宏展开的 LaTeX，Typst 带来了底层范式的代际跃迁：

+ *图灵完备的纯函数式脚本层（告别插件地狱）*：在 Markdown 中新增一种提示框或选项卡往往引发 `remark` / `markdown-it` 插件与 MDX 编译器冲突；而在 Typst 中，提示框 `#callout(...)`、折叠面板 `#details-box(...)`、代码窗 `#code-window(...)` 乃至 `html.elem(...)` 原生 DOM 节点全部只是几行普通的 `#let` 用户函数。
+ *零反斜杠的现代数学排版语法*：无需记忆冗长的 `\frac{\partial f_1}{\partial x_1}` 或排查 Markdown 解析器吞噬双反斜杠 `\\` 的顽疾——在 Typst 中直接书写 `(partial f_1) / (partial x_1)`、`mat(delim: "[", ...)` 与 `cases(...)`，由 Rust 排版引擎直接生成亚像素级精度的矢量 SVG 公式（彻底免疫 KaTeX / MathJax Webfont 外部字体依赖）。
+ *一套源码，HTML + 印刷级 PDF 双目标同源编译*：通过 `shiroa-sys-target()` 与 `html.elem` / `html.frame` 条件分支，同一份 `.typ` 工程既可导出响应式 Web 文档站，又可直接编译为出版级排印 PDF。

#callout(kind: "tip", title: [构建模式对比：static-html vs dyn-paged])[
  Shiroa 提供三种渲染管线：`dyn-paged`（全页 Wasm 矢量画布）、`static-html-dyn-paged`（HTML 正文 + 动态缩放矢量帧）以及本站采用的 #strong[`--mode static-html`]。`static-html` 将标题、段落、表格与代码块全部编译为原生语义化 HTML 标签，仅对复杂数学公式生成零运行时开销的内联 `<svg>`，兼顾首屏极速 FCP、无障碍阅读与原生浏览器文本检索。
]

= 3. 五大基准测试章节导航

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  table.header([*章节源码*], [*测试维度*], [*Pure Typst (`*.typ`) 派生适配实录*]),
  [#cross-link("/01-annotations.typ")[`01-annotations.typ`]], [专属标注与元数据], [以 `#let` 强类型字典与 `#show: book-page.with(...)` 取代脆弱的 YAML 头；`#callout` 与 `#details-box` 皆为纯 Typst 普通函数，零插件冲突],
  [#cross-link("/02-diagrams.typ")[`02-diagrams.typ`]], [流程图与时序图], [利用 Typst 0.15 `html.elem("pre", attrs: (class: "mermaid"), ...)` 原生吐出 DOM 挂载点，配合本地 `mermaid@12.3.0` 完成三类复杂图表渲染],
  [#cross-link("/03-math.typ")[`03-math.typ`]], [数学公式排版], [*Typst 皇冠明珠*：100% 纯原生无反斜杠公式（`integral`、`mat`、`cases`、`dif x`），构建期直接嵌出深浅双色矢量 `<svg>`，零外部字体请求],
  [#cross-link("/04-directory/index.typ")[`04-directory/index.typ`]], [目录结构与路由取舍], [由根级 `book.typ` 的 `#book-meta(summary: ...)` 显式声明章节树，天然隔离仓库 `README.md`，并用 `#cross-link` 实现跨目录路由安全跳转],
  [#cross-link("/05-code-blocks.typ")[`05-code-blocks.typ`]], [高阶代码块与语法高亮], [Rust 内置 `syntect` 词法高亮 + `@preview/zebraw:0.6.1` 实现文件名顶栏、`hl: (3, 7, 8, 9)` 聚焦高亮、保留语法着色的行级 Diff 与纯 CSS 多语言 Tabs],
)

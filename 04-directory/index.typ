#import "/book.typ": badge-row, book-page, callout, cross-link

#show: book-page.with(
  title: "04. 目录结构与路由取舍 (Shiroa · Pure Typst)",
  description: "检验 Shiroa 中心化 book.typ #book-meta 章节树、天然 README.md 隔离与多级子目录 *.typ 路由映射。",
)

#badge-row(
  "Manifest: book.typ (#book-meta)",
  "Route Style: *.html (mdBook Heritage)",
  "README.md Isolation: Native",
)

本章节在 `04-directory/` 下建立了一个标准的多级嵌套子目录 `nested/`，用于检验同一套物理文档树在派生到 Shiroa（Typst 电子书编译器）时的目录架构与路由权衡：

+ *中心化 `book.typ` 白名单驱动（继承自 mdBook 哲学）*：Shiroa 不采用文件系统隐式扫描，而是由根目录 `book.typ` 中的 `#book-meta(summary: [...])` 显式声明整本书的章节层级。未列入 `summary` 的仓库说明文件 `README.md` 与模板目录 `templates/*.typ` #strong[天然被编译器排除在公开页面之外]，无需像 VitePress 那样配置 `srcExclude` 或像 Astro Starlight 那样迁入 3 层深的 `src/content/docs/`。
+ *物理路径 1:1 映射 `.html` 静态产物*：声明为 `#chapter("04-directory/index.typ")[...]` 与缩进子项 `#chapter("04-directory/nested/01-order-and-url.typ")[...]` 后，Shiroa 严格按相对路径输出 `dist/04-directory/index.html` 与 `dist/04-directory/nested/01-order-and-url.html`，并在左侧边栏自动渲染多级缩进章节树。
+ *跨目录安全链接 `#cross-link`*：通过 `@preview/shiroa:0.4.0` 提供的 `#cross-link("/04-directory/nested/01-order-and-url.typ")[...]`，在 Web 构建时自动拼接 `--path-to-root /shiroa/` 前缀并转为 `.html`，在单文件 PDF 构建时则自动切换为书内页码锚点跳转！

#callout(kind: "note", title: [book.typ 中的多级嵌套声明片段])[
  ```typ
  - #chapter("04-directory/index.typ")[04. 目录结构与路由取舍]
    - #chapter("04-directory/nested/01-order-and-url.typ")[嵌套子页 A：排序前缀与 URL 纯净度]
    - #chapter("04-directory/nested/02-sidebar-sync.typ")[嵌套子页 B：多级子目录与侧边栏同步]
  ```
]

= 嵌套子文档入口

- #cross-link("/04-directory/nested/01-order-and-url.typ")[进入子文档 A：排序前缀与 URL 纯净度权衡]
- #cross-link("/04-directory/nested/02-sidebar-sync.typ")[进入子文档 B：多级子目录与侧边栏同步机制]

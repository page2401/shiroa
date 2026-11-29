#import "/book.typ": book-page, callout, cross-link

#show: book-page.with(
  title: "嵌套子页 A：排序前缀与 URL 纯净度权衡",
  description: "探讨 Shiroa 显式 book.typ 章节顺序编排下物理文件排序前缀与线上 .html 路由的解耦空间。",
)

在母版目录 `docs/04-directory/nested/` 中，文件名使用 `01-order-and-url.md` 以保证在 Git 与代码编辑器中按阅读先后顺序排列。当派生到不同框架时，往往必须在“保留 `01-` 污染线上 URL”、“维护 `rewrites` 映射破坏离线相对链接”和“改用 Frontmatter `order` 容忍本地文件乱序”三者之间做出妥协。

而在 #strong[Shiroa (`book.typ`)] 体系中，线上侧边栏阅读顺序完全由 `book.typ` 列表项的书写先后决定，与磁盘文件名的字典序彻底解耦——我们在此保留 `01-order-and-url.typ` 命名，既维持了与母版 1:1 的文件对照关系，也确保了编辑器文件树一目了然。

#callout(kind: "tip", title: [绝对根路径导入与跨页寻址优势])[
  得益于 Typst 的工作区根目录机制（`/` 始终指向 `book.typ` 所在目录），无论当前子文档嵌套在多深的子文件夹（如 `04-directory/nested/`），导入模板始终统一写作 `#import "/book.typ": book-page, cross-link`，彻底告别容易算错层级的 `../../../` 相对路径噩梦。
]

= 章节内导航验证

- #cross-link("/04-directory/index.typ")[返回上级：《04. 目录结构与路由取舍》]
- #cross-link("/04-directory/nested/02-sidebar-sync.typ")[下一篇：《嵌套子页 B：多级子目录与侧边栏同步机制》]

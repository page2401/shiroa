#import "/book.typ": book-page, callout, cross-link

#show: book-page.with(
  title: "嵌套子页 B：多级子目录与侧边栏同步机制",
  description: "对比 Shiroa book.typ 强校验章节树与传统 Markdown 生成器孤岛页及散落目录配置文件的取舍。",
)

在纯 Markdown 母版仓库中，新增一篇子目录文档无需修改任何外部配置文件；而派生到各静态网站生成器后，要么必须同步手改配置文件（防“孤岛页”），要么接受自动生成侧边栏无法优雅指定中文分组名的局限，要么在文档目录内散落 `_category_.json` / `_index.md` / `_sidebar.md` 等控制文件。

Shiroa 选择与 Rust `mdBook` 一脉相承的#strong[显式单文件目录树（Single-File Manifest）]方案：所有中文标题、分卷标题（`= 五大基准测试章节`）与父子嵌套关系集中收敛于根级 `book.typ`。更关键的是，如果 `book.typ` 中引用的 `.typ` 路径拼写错误或文件被重命名，#strong[`shiroa build` 会在编译期立即报错终止构建]，从根源杜绝线上 404 死链！

#callout(kind: "important", title: [单点维护 vs 编译期安全保障])[
  虽然新增 `.typ` 章节时需要同步在 `book.typ` 追加一行 `#chapter(...)`，但换来了两项硬核工程收益：① 目录内零元数据垃圾文件污染；② Web 侧边栏与电子书 PDF 目录大纲（Outline）100% 自动同源对齐。
]

= 章节内导航验证

- #cross-link("/04-directory/nested/01-order-and-url.typ")[返回上一篇：《嵌套子页 A：排序前缀与 URL 纯净度权衡》]
- #cross-link("/04-directory/index.typ")[返回上级：《04. 目录结构与路由取舍》]

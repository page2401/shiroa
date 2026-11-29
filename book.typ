#import "@preview/shiroa:0.4.0": *

#show: book

#book-meta(
  title: "Shiroa 基准实测子站 (Pure Typst)",
  description: "基于 Shiroa 0.4.0-rc2 与 Typst 0.15.1 纯正 *.typ 编写的新世代学术与技术电子书实测子站（100% 零外部 CDN）。",
  repository: "https://github.com/page2401/shiroa",
  authors: ("page2401",),
  language: "zh-CN",
  summary: [
    #prefix-chapter("index.typ")[00. 概览与版本档案]
    = 五大基准测试章节
    - #chapter("01-annotations.typ")[01. 专属标注与元数据]
    - #chapter("02-diagrams.typ")[02. 流程图与时序图]
    - #chapter("03-math.typ")[03. 数学公式排版]
    - #chapter("04-directory/index.typ")[04. 目录结构与路由取舍]
      - #chapter("04-directory/nested/01-order-and-url.typ")[嵌套子页 A：排序前缀与 URL 纯净度]
      - #chapter("04-directory/nested/02-sidebar-sync.typ")[嵌套子页 B：多级子目录与侧边栏同步]
    - #chapter("05-code-blocks.typ")[05. 高阶代码块与语法高亮]
  ],
)

// Re-export page template and pure-Typst benchmark helpers for all chapters
#import "/templates/page.typ": project
#let book-page = project
#import "/templates/bench.typ": (
  badge, badge-row, callout, code-tabs, code-window, cross-link, details-box, enable-mermaid, eq-ref, mermaid-diagram, numbered-eq,
)

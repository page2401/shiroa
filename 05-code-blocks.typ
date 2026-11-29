#import "/book.typ": badge-row, book-page, callout, code-tabs, code-window

#show: book-page.with(
  title: "05. 高阶代码块与语法高亮 (Shiroa · Pure Typst)",
  description: "实测 Typst 内置 syntect 词法引擎、@preview/zebraw:0.6.1 文件名标题栏、指定行聚焦高亮、保留语法着色的行级 Diff 与纯 CSS 多语言切换组。",
)

#badge-row(
  "Lexer: Typst Built-in Syntect (Rust)",
  "Window & Highlight: @preview/zebraw 0.6.1",
  "Code Tabs: Pure HTML/CSS Radio",
)

技术文档中超过 40% 的篇幅由代码块构成。不同于依赖 Node.js `Shiki` 或客户端 `Prism.js` / `highlight.js` 的 Markdown 框架，Typst 编译器内核直接集成了基于 Rust `syntect`（Sublime Text `.sublime-syntax` + `.tmTheme` 生态）的零运行时词法高亮器，配合纯 Typst 包 `@preview/zebraw:0.6.1`，#strong[无需任何外部脚本或魔改注释语法]，即可通过类型安全的函数参数同时获得双色主题静态 `<pre><code>`、文件名标题栏、行号、任意行背景高亮与行内数学批注！

= 1. 代码块文件名标题栏与双色语法高亮

在 `templates/bench.typ` 中，我们基于 `zebraw` 封装了 `#code-window(title: "scripts/resolve-route.ts", ...)`（覆盖核心路由解析函数 `formatDocRoute` / `resolveRoute`、`RouteContext`、`strictZeroCdn` 与 `.nojekyll` 静态部署标识）：在深色模式下应用 `tokyo-night.tmTheme`，浅色模式下应用内置语义主题，两者均在构建期预编译为纯静态内联样式并附带右上角一键复制按钮：

#code-window(title: "scripts/resolve-route.ts")[
  ```ts
  export interface RouteContext {
    basePath: string
    slug: string
    cleanUrls: boolean
  }

  export function formatDocRoute(ctx: RouteContext): string {
    const prefix = ctx.basePath.endsWith('/') ? ctx.basePath : `${ctx.basePath}/`
    const normalized = ctx.slug.replace(/^\/+|\/+$/g, '')
    if (!normalized || normalized === 'index') return prefix
    return ctx.cleanUrls ? `${prefix}${normalized}/` : `${prefix}${normalized}.html`
  }
  ```
]

= 2. 关键行聚焦与高亮（`hl: (3, 7, 8, 9)`）

当需要在配置示例中引导读者聚焦第 `3` 行与第 `7–9` 行时，无需在 JSON 源码中塞入破坏合法性的 `// [!code highlight]` 魔法注释，只需向 `#code-window` 传入纯正的 Typst 整数元组 `hl: (3, 7, 8, 9)`（甚至支持挂载行内说明批注）：

#code-window(
  title: "sites.config.json (excerpt)",
  hl: (3, 7, 8, 9),
)[
  ```json
  {
    "id": "shiroa",
    "routeStyle": "html",
    "strictZeroCdn": true,
    "typst": {
      "compiler": "0.15.1",
      "mathEngine": "native-typst-svg",
      "diagramEngine": "mermaid",
      "nojekyll": true
    }
  }
  ```
]

= 3. 代码增删对比着色（标准 `diff` 与保留词法着色的行级 Diff）

标准 `diff` 语法块由 Typst 内置词法器原生识别红绿增删标记：

#code-window(title: "security/mount-subsite.diff", numbering: false)[
  ```diff
   export function mountSubsite(baseDir: string, subPath: string): string | null {
  -  const cleanRel = decodeURIComponent(subPath).replace(/\.\./g, '')
  -  return `${baseDir}/${cleanRel}`
  +  const resolvedBase = path.resolve(baseDir)
  +  const target = path.resolve(resolvedBase, decodeURIComponent(subPath).replace(/^\/+/, ''))
  +  return target.startsWith(`${resolvedBase}${path.sep}`) ? target : null
   }
  ```
]

更进一步，借助 `zebraw` 的按行着色元组 `(line, color)`，Typst 还能像 Shiki 一样#strong[在完整保留 TypeScript 词法高亮的同时叠加红绿增删背景]：

#code-window(
  title: "security/mount-subsite.ts (Semantic TS + Line Diff)",
  hl: (
    (2, rgb("#ef4444").transparentize(78%)),
    (3, rgb("#ef4444").transparentize(78%)),
    (4, rgb("#22c55e").transparentize(78%)),
    (5, rgb("#22c55e").transparentize(78%)),
    (6, rgb("#22c55e").transparentize(78%)),
  ),
)[
  ```ts
  export function mountSubsite(baseDir: string, subPath: string): string | null {
    const cleanRel = decodeURIComponent(subPath).replace(/\.\./g, '') // [-] 存在目录穿越绕过风险
    return `${baseDir}/${cleanRel}`                                  // [-] 旧实现已移除
    const resolvedBase = path.resolve(baseDir)                       // [+] 规范化根路径
    const target = path.resolve(resolvedBase, decodeURIComponent(subPath).replace(/^\/+/, ''))
    return target.startsWith(`${resolvedBase}${path.sep}`) ? target : null
  }
  ```
]

= 4. 多语言运行时命令组（零 JS 纯 CSS `#code-tabs`）

在 Typst HTML 模式下，我们通过 `html.elem("input", attrs: (type: "radio", ...))` 编写了纯函数式 `#code-tabs(...)` 组件，零客户端脚本即可实现横向多语言运行时切换（包含 Shiroa 自身与四大主流生态对照）：

#code-tabs(
  "runtime-matrix",
  (
    label: "Node.js (package.json)",
    body: [
      ```bash
      npm ci && npm run build
      ```
    ],
  ),
  (
    label: "Deno 2 (deno.json)",
    body: [
      ```bash
      deno task build
      ```
    ],
  ),
  (
    label: "Python (requirements.txt)",
    body: [
      ```bash
      pip install -r requirements.txt && sphinx-build -b dirhtml . _build/dirhtml
      ```
    ],
  ),
  (
    label: "Ruby (Gemfile)",
    body: [
      ```bash
      bundle install && bundle exec jekyll build
      ```
    ],
  ),
)

#callout(kind: "tip", title: [Rust 单体二进制 Shiroa 构建命令])[
  对比上方需要预先安装 `node_modules`、`venv` 或 `Bundler` 的脚本语言工具链，本站仅需单行二进制指令即可完成编译并生成 `.nojekyll` 部署产物：
  `shiroa build --mode static-html --path-to-root /shiroa/ -d dist`
]

= 5. 五大底层高亮引擎能力对照小结

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, left, left, left, left),
  table.header([*高亮引擎代表*], [*典型采用框架*], [*构建期零运行时 JS*], [*原生行号 / 行高亮*], [*保留词法着色的 Diff*]),
  [*Typst Syntect + Zebraw*], [*Shiroa (`*.typ`)*], [✅ 纯静态 HTML 内联样式], [✅ `hl: (3, 7, 8, 9)` 参数], [✅ `(line, rgb)` 语义叠加],
  [*Shiki / Expressive Code*], [VitePress、Starlight、Fumadocs、Nextra、Rspress、Quartz], [✅ 纯静态内联样式], [✅ `{1,3-5}` / `[!code highlight]`], [✅ `// [!code ++]`],
  [*Prism.js*], [Docusaurus、VuePress、Eleventy、Gatsby], [✅ 静态 Token 类名], [✅ `{1,3-5}` / 魔法注释], [⚠️ 需配 diff-highlight 插件],
  [*Pygments / Rouge*], [MkDocs Material、Sphinx、Pelican、Jekyll], [✅ Python/Ruby 编译直出], [✅ `hl_lines` / `emphasize-lines`], [⚠️ 仅标准 `diff` 块红绿],
  [*Chroma / Giallo / hljs*], [Hugo (Chroma)、Zola (Giallo)、mdBook (hljs)], [✅ (mdBook 为客户端 hljs)], [✅ Hugo/Zola 原生 `hl_lines`], [⚠️ 仅标准 `diff` 块红绿],
)

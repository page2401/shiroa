# Shiroa 0.4 + Typst 0.15 基准实测子站 (`page2401/shiroa`)

本仓库为 [page.2401.xyz](https://page.2401.xyz/) 静态网站生成器多版本基准对比平台的 **纯正 Typst（`*.typ`）电子书编译器 `Shiroa v0.4.0-rc2` + `Typst v0.15.1`** 独立派生子模块。

- **线上实测地址**：<https://page.2401.xyz/shiroa/>
- **核心引擎**：`shiroa 0.4.0-rc2`（内置 `Typst 0.15.1` HTML/SVG 编译器、`syntect` 词法高亮与 `elasticlunr` 静态检索索引）
- **本地零 CDN 扩展**：`@preview/shiroa:0.4.0` + `@preview/zebraw:0.6.1` + 本地 `mermaid@12.3.0`（`vendor/mermaid.min.js`）
- **构建命令**：`shiroa build --mode static-html --path-to-root /shiroa/ -d dist && mkdir -p dist/vendor && cp vendor/mermaid.min.js dist/vendor/mermaid.min.js`（产物输出至 `dist/`，自动推送到孤儿分支 `page`）

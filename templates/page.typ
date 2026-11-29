// Pure Typst responsive multi-target page template for Shiroa 0.4.0-rc2
#import "@preview/shiroa:0.4.0": (
  get-page-width, is-html-target, is-pdf-target, is-web-target, plain-text, shiroa-sys-target, templates,
)
#import templates: *

#let web-theme = if is-html-target(exclude-wrapper: true) { "starlight" } else { "mdbook" }
#let is-starlight-theme = web-theme == "starlight"

// Target metadata
#let page-width = get-page-width()
#let is-html-target = is-html-target()
#let is-pdf-target = is-pdf-target()
#let is-web-target = is-web-target()
#let sys-is-html-target = ("html" in dictionary(std))

// Dual-theme color presets (light + Tokyo Night dark)
#let themes = theme-box-styles-from(toml("theme-style.toml"), read: it => read(it))
#let (
  default-theme: (
    style: theme-style,
    is-dark: is-dark-theme,
    is-light: is-light-theme,
    main-color: main-color,
    dash-color: dash-color,
    code-extra-colors: code-extra-colors,
  ),
) = themes
#let (default-theme: default-theme) = themes
#let theme-box = theme-box.with(themes: themes)

// Embedded Libertinus Serif / DejaVu Sans Mono + Linux Noto CJK fallback (zero external font CDN)
#let main-font = (
  "Libertinus Serif",
  "Noto Serif CJK SC",
  "Noto Sans CJK SC",
)
#let code-font = (
  "DejaVu Sans Mono",
  "Noto Sans Mono CJK SC",
  "Noto Sans CJK SC",
)

#let main-size = if is-web-target { 16pt } else { 10.5pt }
#let heading-sizes = if is-web-target {
  (2, 1.5, 1.17, 1, 0.83).map(it => it * main-size)
} else {
  (26pt, 22pt, 14pt, 12pt, main-size)
}
#let list-indent = 0.5em

#let extra-css = ```css
.site-title {
  font-size: 1.12rem;
  font-weight: 700;
  letter-spacing: -0.01em;
}

.sl-markdown-content p {
  margin-block: 0.75rem;
}

/* Starlight aside refinements + important/warning aliases */
.starlight-aside {
  margin: 1rem 0;
  border-radius: 0.5rem;
}
.starlight-aside--important {
  --sl-color-asides-text-accent: var(--sl-color-purple-high);
  --sl-color-asides-border: var(--sl-color-purple);
  background-color: var(--sl-color-purple-low);
}
.starlight-aside--warning {
  --sl-color-asides-text-accent: var(--sl-color-orange-high);
  --sl-color-asides-border: var(--sl-color-orange);
  background-color: var(--sl-color-orange-low);
}

/* Inline metadata badges */
.shiroa-badge-row {
  display: flex;
  flex-wrap: wrap;
  gap: 0.45rem;
  margin: 0.6rem 0 1rem;
}
.shiroa-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.3rem;
  padding: 0.16rem 0.58rem;
  border-radius: 999px;
  font-size: 0.78rem;
  font-weight: 600;
  border: 1px solid var(--sl-color-hairline-light);
  background: var(--sl-color-bg-nav);
  color: var(--sl-color-text-accent);
}

/* Collapsible <details> card */
details.shiroa-details {
  margin: 1rem 0;
  padding: 0.85rem 1.1rem;
  border-radius: 0.5rem;
  border: 1px solid var(--sl-color-gray-5);
  border-inline-start: 3px solid var(--sl-color-accent);
  background: var(--sl-color-bg-nav);
}
details.shiroa-details > .shiroa-details-body {
  margin-top: 0.75rem;
}

/* Blockquote styling for syntax boundary demos */
.sl-markdown-content blockquote {
  margin: 0.9rem 0;
  padding: 0.65rem 1rem;
  border-inline-start: 3px solid var(--sl-color-gray-4);
  background: var(--sl-color-bg-nav);
  border-radius: 0 0.4rem 0.4rem 0;
}

/* Mermaid diagram container */
.shiroa-mermaid-wrap {
  margin: 1.25rem 0;
  padding: 1.1rem 0.9rem;
  border-radius: 0.55rem;
  border: 1px solid var(--sl-color-gray-5);
  background: var(--sl-color-bg-nav);
  overflow-x: auto;
  text-align: center;
}
.shiroa-mermaid-wrap pre.shiroa-mermaid {
  margin: 0;
  background: transparent;
  border: none;
  text-align: center;
}
.shiroa-mermaid-wrap svg {
  display: inline-block !important;
  max-width: 100%;
  height: auto;
}
.shiroa-mermaid-caption {
  margin-top: 0.55rem;
  font-size: 0.82rem;
  color: var(--sl-color-gray-3);
}

/* Labeled & inline equations */
.inline-equation {
  display: inline-block;
  width: fit-content;
  vertical-align: middle;
  transform: translateY(-0.08em);
  padding: 0.15em 0.05em;
}
.block-equation {
  display: grid;
  place-items: center;
  overflow-x: auto;
  padding: 0.35rem 0;
}
.shiroa-eq-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
  margin: 1.1rem 0;
  padding: 0.35rem 0.5rem;
  overflow-x: auto;
}
.shiroa-eq-row .shiroa-eq-main {
  flex: 1 1 auto;
  display: flex;
  justify-content: center;
  overflow-x: auto;
}
.shiroa-eq-row .shiroa-eq-num {
  flex: 0 0 auto;
  font-size: 0.92rem;
  color: var(--sl-color-gray-3);
  font-variant-numeric: tabular-nums;
}

/* Zebraw / Expressive-Code window header polish */
.code-image.themed {
  margin: 0.9rem 0;
}
.expressive-code .ec-header {
  font-family: var(--__sl-font-mono);
  font-size: 0.8rem;
  font-weight: 600;
  background: var(--sl-color-bg-nav);
  border: 1px solid var(--sl-color-gray-5);
  border-bottom: none;
  border-radius: 0.45rem 0.45rem 0 0;
  color: var(--sl-color-white);
}
.expressive-code .ec-header + pre {
  border-top-left-radius: 0;
  border-top-right-radius: 0;
}

/* Pure HTML/CSS radio code tabs (zero runtime JS required) */
.shiroa-tabs {
  display: flex;
  flex-wrap: wrap;
  margin: 1.1rem 0;
  border: 1px solid var(--sl-color-gray-5);
  border-radius: 0.55rem;
  overflow: hidden;
  background: var(--sl-color-bg-nav);
}
.shiroa-tabs > input[type="radio"] {
  position: absolute;
  opacity: 0;
  pointer-events: none;
}
.shiroa-tabs > label.shiroa-tab-label {
  padding: 0.55rem 1rem;
  font-size: 0.84rem;
  font-weight: 600;
  cursor: pointer;
  color: var(--sl-color-gray-3);
  border-bottom: 2px solid transparent;
  border-right: 1px solid var(--sl-color-hairline);
  user-select: none;
  transition: color 0.15s ease, background-color 0.15s ease;
}
.shiroa-tabs > label.shiroa-tab-label:hover {
  color: var(--sl-color-white);
}
.shiroa-tabs > .shiroa-tab-panel {
  order: 99;
  width: 100%;
  display: none;
  padding: 0.85rem 1rem;
  background: var(--sl-color-bg);
  border-top: 1px solid var(--sl-color-gray-5);
}
.shiroa-tabs > .shiroa-tab-panel .code-image.themed {
  margin: 0;
}
.shiroa-tabs > input[type="radio"]:nth-of-type(1):checked ~ label.shiroa-tab-label:nth-of-type(1),
.shiroa-tabs > input[type="radio"]:nth-of-type(2):checked ~ label.shiroa-tab-label:nth-of-type(2),
.shiroa-tabs > input[type="radio"]:nth-of-type(3):checked ~ label.shiroa-tab-label:nth-of-type(3),
.shiroa-tabs > input[type="radio"]:nth-of-type(4):checked ~ label.shiroa-tab-label:nth-of-type(4) {
  color: var(--sl-color-text-accent);
  border-bottom-color: var(--sl-color-accent);
  background: var(--sl-color-bg);
}
.shiroa-tabs > input[type="radio"]:nth-of-type(1):checked ~ .shiroa-tab-panel:nth-of-type(1),
.shiroa-tabs > input[type="radio"]:nth-of-type(2):checked ~ .shiroa-tab-panel:nth-of-type(2),
.shiroa-tabs > input[type="radio"]:nth-of-type(3):checked ~ .shiroa-tab-panel:nth-of-type(3),
.shiroa-tabs > input[type="radio"]:nth-of-type(4):checked ~ .shiroa-tab-panel:nth-of-type(4) {
  display: block;
}
```

#let portal-theme-sync-js = ```js
(function () {
  var root = document.documentElement;
  try {
    var stored = localStorage.getItem('starlight-theme');
    if (!stored) {
      var portalTheme = localStorage.getItem('vitepress-theme-appearance');
      if (portalTheme === 'dark' || portalTheme === 'light') {
        root.dataset.theme = portalTheme;
        root.dataset.themeActive = portalTheme;
      }
    }
  } catch (_) {}
})();
```

#let project(title: "Shiroa Typst Book", description: auto, authors: (), kind: "page", plain-body) = {
  set document(
    author: authors,
    title: title,
  ) if not is-pdf-target

  set page(
    numbering: none,
    number-align: center,
    width: page-width,
  ) if not (sys-is-html-target or is-html-target)

  set page(
    margin: (
      top: 20pt,
      left: 20pt,
      bottom: 0.5em,
      rest: 0pt,
    ),
    height: auto,
  ) if is-web-target and not is-html-target

  let common = (
    web-theme: web-theme,
  )

  let indexed-description = {
    let body-str = plain-text(plain-body, limit: 4096).trim()
    if type(description) == str and description != "" {
      description + " — " + body-str
    } else {
      body-str
    }
  }

  let template-args = arguments(
    include "/book.typ",
    title: title,
    description: indexed-description,
    plain-body: plain-body,
    extra-assets: (extra-css, portal-theme-sync-js),
  )

  show: if web-theme == "starlight" {
    import "@preview/shiroa-starlight:0.4.0": starlight
    starlight.with(..template-args)
  } else if web-theme == "mdbook" {
    import "@preview/shiroa-mdbook:0.4.0": mdbook
    mdbook.with(..template-args)
  } else {
    panic("Unknown web theme: " + web-theme)
  }

  set text(
    font: main-font,
    size: main-size,
    fill: main-color,
    lang: "zh",
  )

  show: markup-rules.with(
    ..common,
    themes: themes,
    heading-sizes: heading-sizes,
    list-indent: list-indent,
    main-size: main-size,
  )
  // Label-safe dual-theme SVG equation rules supporting native <eq-...> labels and @eq-... references
  show math.equation: set text(weight: 400)
  show math.equation.where(block: true): it => context if shiroa-sys-target() == "html" {
    let clean-eq = math.equation(block: true, numbering: none, it.body)
    let has-lbl = it.has("label")
    let eq-num = if it.numbering != none {
      numbering(it.numbering, ..counter(math.equation).at(it.location()))
    } else {
      none
    }
    let framed = theme-box(tag: "div", theme => {
      set text(fill: if is-starlight-theme and theme.is-dark { rgb("#e2e8f0") } else { theme.main-color })
      html.elem("div", attrs: (class: "block-equation", role: "math"), html.frame(clean-eq))
    })
    if eq-num != none or has-lbl {
      html.elem(
        "div",
        attrs: (
          class: "shiroa-eq-row",
          ..(if has-lbl { (id: str(it.label)) } else { (:) }),
        ),
        {
          html.elem("div", attrs: (class: "shiroa-eq-main"), framed)
          if eq-num != none {
            html.elem("span", attrs: (class: "shiroa-eq-num"), eq-num)
          }
        },
      )
    } else {
      framed
    }
  } else {
    it
  }
  show math.equation.where(block: false): it => context if shiroa-sys-target() == "html" {
    let clean-inline = math.equation(block: false, it.body)
    theme-box(tag: "span", theme => {
      set text(fill: if is-starlight-theme and theme.is-dark { rgb("#e2e8f0") } else { theme.main-color })
      html.elem("span", attrs: (class: "inline-equation", role: "math"), html.frame(clean-inline))
    })
  } else {
    it
  }
  show ref: it => context if shiroa-sys-target() == "html" and it.element != none and it.element.func() == math.equation {
    let el = it.element
    let num-str = if el.numbering != none {
      numbering(el.numbering, ..counter(math.equation).at(el.location()))
    } else {
      ""
    }
    let sup = if it.supplement == auto { el.supplement } else { it.supplement }
    html.elem(
      "a",
      attrs: (href: "#" + str(it.target), class: "typst-content-link"),
      [#sup #num-str],
    )
  } else {
    it
  }
  show: code-block-rules.with(..common, themes: themes, code-font: code-font)

  set par(justify: true)

  plain-body
}

#let part-style = heading

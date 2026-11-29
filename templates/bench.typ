// Idiomatic Pure-Typst Benchmark Helper Functions for Shiroa 0.4.0-rc2
#import "@preview/shiroa:0.4.0": cross-link, shiroa-sys-target, x-url-base
#import "@preview/zebraw:0.6.1": zebraw, zebraw-init
#import "/templates/page.typ": code-font, sys-is-html-target, theme-box, themes

#let _callout-meta = (
  note: (
    cls: "note",
    default-title: "提示 (NOTE)",
    pdf-stroke: rgb("#3b82f6"),
    pdf-bg: rgb("#eff6ff"),
    icon-path: "M12 2a10 10 0 1 0 10 10A10.011 10.011 0 0 0 12 2Zm0 18a8 8 0 1 1 8-8 8.009 8.009 0 0 1-8 8Zm0-8.5a1 1 0 0 0-1 1v3a1 1 0 0 0 2 0v-3a1 1 0 0 0-1-1Zm0-4a1.25 1.25 0 1 0 1.25 1.25A1.25 1.25 0 0 0 12 7.5Z",
  ),
  tip: (
    cls: "tip",
    default-title: "技巧建议 (TIP)",
    pdf-stroke: rgb("#8b5cf6"),
    pdf-bg: rgb("#f5f3ff"),
    icon-path: "M9 21c0 .55.45 1 1 1h4c.55 0 1-.45 1-1v-1H9v1Zm3-19C8.14 2 5 5.14 5 9c0 2.38 1.19 4.47 3 5.74V17c0 .55.45 1 1 1h6c.55 0 1-.45 1-1v-2.26c1.81-1.27 3-3.36 3-5.74 0-3.86-3.14-7-7-7Z",
  ),
  important: (
    cls: "important",
    default-title: "重要约定 (IMPORTANT)",
    pdf-stroke: rgb("#a855f7"),
    pdf-bg: rgb("#faf5ff"),
    icon-path: "M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2Zm1 15h-2v-2h2v2Zm0-4h-2V7h2v6Z",
  ),
  warning: (
    cls: "caution",
    default-title: "边界注意 (WARNING)",
    pdf-stroke: rgb("#f59e0b"),
    pdf-bg: rgb("#fffbeb"),
    icon-path: "M1 21h22L12 2 1 21Zm12-3h-2v-2h2v2Zm0-4h-2v-4h2v4Z",
  ),
  danger: (
    cls: "danger",
    default-title: "高危警告 (CAUTION)",
    pdf-stroke: rgb("#ef4444"),
    pdf-bg: rgb("#fef2f2"),
    icon-path: "M12 2C6.47 2 2 6.47 2 12s4.47 10 10 10 10-4.47 10-10S17.53 2 12 2Zm5 13.59L15.59 17 12 13.41 8.41 17 7 15.59 10.59 12 7 8.41 8.41 7 12 10.59 15.59 7 17 8.41 13.41 12 17 15.59Z",
  ),
)

/// Pure-Typst user-defined callout function (works identically across HTML & PDF targets).
#let callout(kind: "note", title: auto, body) = {
  let cfg = _callout-meta.at(kind, default: _callout-meta.note)
  let resolved-title = if title == auto { cfg.default-title } else { title }
  context if shiroa-sys-target() == "html" {
    html.elem(
      "aside",
      attrs: (
        class: "starlight-aside starlight-aside--" + cfg.cls,
        "aria-label": if type(resolved-title) == str { resolved-title } else { cfg.default-title },
      ),
      {
        html.elem("p", attrs: (class: "starlight-aside__title", "aria-hidden": "true"), {
          html.elem(
            "svg",
            attrs: (
              class: "starlight-aside__icon",
              viewBox: "0 0 24 24",
              width: "16",
              height: "16",
              fill: "currentColor",
            ),
            html.elem("path", attrs: (d: cfg.icon-path)),
          )
          html.elem("span", resolved-title)
        })
        html.elem("div", attrs: (class: "starlight-aside__content"), body)
      },
    )
  } else {
    block(
      width: 100%,
      inset: (x: 12pt, y: 10pt),
      radius: 4pt,
      stroke: (left: 3pt + cfg.pdf-stroke),
      fill: cfg.pdf-bg,
      [
        #strong(resolved-title)
        #parbreak()
        #body
      ],
    )
  }
}

/// Inline metadata pill badge.
#let badge(label-text) = context if shiroa-sys-target() == "html" {
  html.elem("span", attrs: (class: "shiroa-badge"), label-text)
} else {
  box(inset: (x: 5pt, y: 2pt), radius: 99pt, stroke: 0.5pt + rgb("#64748b"), text(size: 0.85em, label-text))
}

#let badge-row(..items) = context if shiroa-sys-target() == "html" {
  html.elem("div", attrs: (class: "shiroa-badge-row"), items.pos().map(badge).join())
} else {
  items.pos().map(badge).join(h(6pt))
}

/// Native collapsible <details><summary> container supporting nested code & Typst math.
#let details-box(summary-title, open: false, body) = context if shiroa-sys-target() == "html" {
  html.elem(
    "details",
    attrs: (
      class: "shiroa-details",
      ..(if open { (open: "") } else { (:) }),
    ),
    {
      html.elem("summary", summary-title)
      html.elem("div", attrs: (class: "shiroa-details-body"), body)
    },
  )
} else {
  block(
    width: 100%,
    inset: 10pt,
    radius: 4pt,
    stroke: 0.6pt + rgb("#94a3b8"),
    [*▸ #summary-title* #parbreak() #body],
  )
}

/// Injects local vendor/mermaid.min.js (v12.3.0) + dark/light MutationObserver on diagram pages.
#let enable-mermaid() = context if shiroa-sys-target() == "html" {
  let mermaid-src = x-url-base + "vendor/mermaid.min.js"
  html.elem("script", attrs: (src: mermaid-src))[]
  html.elem(
    "script",
    ```js
    (function () {
      var lastDark = null;
      function isDark() {
        return document.documentElement.getAttribute('data-theme') !== 'light';
      }
      async function renderDiagrams(force) {
        if (!window.mermaid) return;
        var nodes = document.querySelectorAll('.shiroa-mermaid');
        if (!nodes.length) return;
        var dark = isDark();
        if (!force && lastDark === dark && nodes[0].getAttribute('data-rendered') === '1') {
          return;
        }
        lastDark = dark;
        window.mermaid.initialize({
          startOnLoad: false,
          theme: dark ? 'dark' : 'default',
          securityLevel: 'loose'
        });
        for (var i = 0; i < nodes.length; i++) {
          var el = nodes[i];
          var raw = el.getAttribute('data-mermaid-src');
          if (!raw) {
            raw = (el.textContent || '').trim();
            el.setAttribute('data-mermaid-src', raw);
          }
          if (!raw) continue;
          try {
            var res = await window.mermaid.render('shiroa-mmd-' + Date.now() + '-' + i, raw);
            el.innerHTML = res.svg;
            el.setAttribute('data-rendered', '1');
          } catch (err) {
            console.error('Shiroa Mermaid render error:', err);
          }
        }
      }
      function boot() {
        void renderDiagrams(true);
        var obs = new MutationObserver(function (muts) {
          for (var i = 0; i < muts.length; i++) {
            if (muts[i].attributeName === 'data-theme') {
              void renderDiagrams(false);
              break;
            }
          }
        });
        obs.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
      }
      if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', boot);
      } else {
        boot();
      }
    })();
    ```.text,
  )
}

#let _unwrap-raw(c) = {
  if type(c) == str { return raw(block: true, c) }
  if c.func() == raw { return c }
  if "children" in c.fields() {
    let found = c.children.find(ch => ch.func() == raw)
    if found != none { return found }
  }
  panic("Expected a raw code block, got: " + repr(c))
}

/// Emits a <pre class="mermaid shiroa-mermaid"> block rendered to <svg> by local mermaid@12.3.0.
#let mermaid-diagram(caption: none, diagram-raw) = {
  let raw-el = _unwrap-raw(diagram-raw)
  let src = raw-el.text
  context if shiroa-sys-target() == "html" {
    html.elem("figure", attrs: (class: "shiroa-mermaid-wrap"), {
      html.elem("pre", attrs: (class: "mermaid shiroa-mermaid"), src)
      if caption != none {
        html.elem("figcaption", attrs: (class: "shiroa-mermaid-caption"), caption)
      }
    })
  } else {
    raw(block: true, lang: "mermaid", src)
  }
}

/// Labeled & numbered display equation helper avoiding duplicate label collisions across dual-theme SVG frames.
#let numbered-eq(id: none, num: "(1)", eq-body) = context if shiroa-sys-target() == "html" {
  html.elem(
    "div",
    attrs: (
      class: "shiroa-eq-row",
      ..(if id != none { (id: id) } else { (:) }),
    ),
    {
      html.elem("div", attrs: (class: "shiroa-eq-main"), eq-body)
      html.elem("span", attrs: (class: "shiroa-eq-num"), num)
    },
  )
} else {
  eq-body
}

#let eq-ref(id, label-text) = context if shiroa-sys-target() == "html" {
  html.elem("a", attrs: (href: "#" + id, class: "typst-content-link"), label-text)
} else {
  strong(label-text)
}

#let _apply-raw-theme(theme-file, raw-input) = {
  let it = _unwrap-raw(raw-input)
  let r-lang = it.at("lang", default: none)
  if theme-file.len() > 0 {
    raw(
      tab-size: 2,
      block: true,
      lang: r-lang,
      theme: theme-file,
      it.text,
    )
  } else {
    raw(
      tab-size: 2,
      block: true,
      lang: r-lang,
      theme: auto,
      it.text,
    )
  }
}

/// Zebraw-powered dual-theme code window with filename title bar, line numbers & line highlighting.
#let code-window(
  title: none,
  hl: none,
  numbering: true,
  lang-badge: true,
  footer: none,
  code-block,
) = context if shiroa-sys-target() == "html" {
  theme-box(tag: "div", theme => {
    let ec = theme.code-extra-colors
    show: if theme.is-dark {
      zebraw-init.with(
        background-color: if ec.bg != none { (ec.bg, ec.bg) },
        highlight-color: rgb("#2e4578"),
        comment-color: rgb("#233554"),
        lang-color: rgb("#3d59a1"),
        inset: (left: 0.75em, top: 0.35em),
        numbering: numbering,
        lang: lang-badge,
      )
    } else {
      zebraw-init.with(
        background-color: if ec.bg != none { (ec.bg, ec.bg) },
        highlight-color: rgb("#dbeafe"),
        comment-color: rgb("#eff6ff"),
        inset: (left: 0.75em, top: 0.35em),
        numbering: numbering,
        lang: lang-badge,
      )
    }
    set text(font: code-font)
    set text(fill: if ec.fg != none { ec.fg } else if theme.is-dark { rgb("#dfdfd6") } else { black })
    set par(justify: false)
    let args = (
      block-width: 100%,
      wrap: false,
      numbering: numbering,
      lang: lang-badge,
    )
    if title != none {
      args.insert("header", strong(title))
    }
    if hl != none {
      args.insert("highlight-lines", hl)
    }
    if footer != none {
      args.insert("footer", footer)
    }
    zebraw(..args, _apply-raw-theme(theme.style.code-theme, code-block))
  })
} else {
  code-block
}

/// Pure HTML/CSS <input type="radio"> multi-language code switcher.
#let code-tabs(group-name, ..entries) = {
  let items = entries.pos()
  context if shiroa-sys-target() == "html" {
    html.elem("div", attrs: (class: "shiroa-tabs"), {
      for (idx, item) in items.enumerate() {
        let input-id = "tab-" + group-name + "-" + str(idx)
        html.elem(
          "input",
          attrs: (
            type: "radio",
            name: "grp-" + group-name,
            id: input-id,
            ..(if idx == 0 { (checked: "") } else { (:) }),
          ),
        )
      }
      for (idx, item) in items.enumerate() {
        let input-id = "tab-" + group-name + "-" + str(idx)
        html.elem("label", attrs: ("for": input-id, class: "shiroa-tab-label"), item.label)
      }
      for (idx, item) in items.enumerate() {
        html.elem("div", attrs: (class: "shiroa-tab-panel"), item.body)
      }
    })
  } else {
    for item in items [
      - *#item.label*
      #item.body
    ]
  }
}

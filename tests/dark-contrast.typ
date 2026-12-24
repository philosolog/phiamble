// Run from the package root: typst compile --root . tests/dark-contrast.typ
// Code, lines and diagram labels stay readable on dark pages.
#import "../lib.typ": *

#let luminance(color) = {
  let channels = rgb(color).components(alpha: false).map(c => {
    let c = float(c)
    if c <= 0.04045 { c / 12.92 } else { calc.pow((c + 0.055) / 1.055, 2.4) }
  })
  0.2126 * channels.at(0) + 0.7152 * channels.at(1) + 0.0722 * channels.at(2)
}
#let contrast(a, b) = {
  let (low, high) = (luminance(a), luminance(b)).sorted()
  (high + 0.05) / (low + 0.05)
}

#for theme in ("dark", "gruvbox", "academic-dark") {
  show: setup_theme.with(theme: theme)
  let colors = get_colors(theme)
  show raw.where(block: true): it => {
    show text: t => context {
      assert(contrast(text.fill, colors.bg_alt) >= 4.5, message: theme + ": " + repr(t))
      t
    }
    it
  }
  context assert.eq(stroke(line.stroke).paint, colors.text)
  [
    ```python
    # comment
    @decorator
    def f(x: int): return "s\n" + str(1.5)
    ```
    #fletcher.diagram(fletcher.edge((0, 0), (2, 0), [label], label-side: center))
    Text.#footnote[The line above this note is visible.]
  ]
}

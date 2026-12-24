// Run from the package root: typst compile --root . tests/cjk-latin.typ
// With `cjk_font`, apostrophes in Latin words keep the main font, and the CJK
// font is also used in math. An embedded Latin font stands in for a CJK one.
#import "../lib.typ": *

#show: setup_theme.with(cjk_font: "Libertinus Serif")

#context assert.eq(
  measure[don't].width,
  measure(text(font: main_text_font)[don't]).width,
)

don't, it's, `b'a'`

#show math.equation: it => {
  context assert("libertinus serif" in text.font)
  it
}
$x + "text"$

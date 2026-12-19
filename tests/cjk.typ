// Run from the package root: typst compile --root . tests/cjk.typ
// CJK characters come from `cjk_font`; Latin text keeps New Computer Modern.
// Compiles with a warning if the CJK font is not installed.
#import "../lib.typ": *

#show: setup_page.with(title: "CJK", cjk_font: "Noto Serif CJK JP", running_header: false)

#context assert.eq(text.font.first().name, lower(main_text_font))

漢字 are read with 音読み and 訓読み.

$gloss("漢", "かん", "Han") gloss("字", "じ", "character")$

Inline: #gloss("振", "ふ", "wave").

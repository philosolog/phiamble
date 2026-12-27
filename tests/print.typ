// Run from the package root: typst compile --root . tests/print.typ
// `--input print=true` does what `print: true` does here.
#import "../lib.typ": *
#show: setup_page.with(title: "Print", theme: "academic-dark", print: true)

#context assert.eq(theme_state.get(), "academic")
#assert.eq(print_theme("gruvbox"), "github-light")
#theorem[Black on white.]

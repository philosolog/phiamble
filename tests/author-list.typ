// Run from the package root: typst compile --root . tests/author-list.typ
// Several authors are listed by name in every title block.
#import "../lib.typ": *

#for theme in ("light", "academic") {
  setup_page(theme: theme, title: "Authors", author: ("Ada", "Emmy"), running_header: false)[Body.]
}

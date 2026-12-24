// Run from the package root: typst compile --root . tests/long-blocks.typ
// A numbered block longer than a page continues on the next page.
#import "../lib.typ": *

#show: setup_page.with(title: "Long blocks", running_header: false)

#theorem[#lorem(900) #metadata(none) <theorem-end>] <theorem-start>
#problem[#lorem(900) #metadata(none) <problem-end>] <problem-start>

#context {
  assert(locate(<theorem-end>).page() > locate(<theorem-start>).page())
  assert(locate(<problem-end>).page() > locate(<problem-start>).page())
}

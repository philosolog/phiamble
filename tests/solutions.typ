// Run from the package root: typst compile --root . tests/solutions.typ
// With solutions off, `solution` renders nothing. From the command line:
//   typst compile --root . hw.typ --input solutions=false
#import "../lib.typ": *

#show: setup_page.with(title: "Solutions toggle", solutions: false, running_header: false)

#problem[Find $x$ with $x + 1 = 2$.]
#solution[$x = 1$. #metadata("hidden") <inside-hidden>]

#solutions_state.update(true)
#problem[Find $y$ with $2y = 4$.]
#solution[$y = 2$. #metadata("shown") <inside-shown>]

#context {
  assert.eq(query(<inside-hidden>).len(), 0)
  assert.eq(query(<inside-shown>).len(), 1)
}

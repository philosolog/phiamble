// Run from the package root: typst compile --root . tests/solution-content.typ
// A solution made of one table, grid or stack keeps its layout.
#import "../lib.typ": *

#show: setup_page.with(title: "Solution content", running_header: false)

#solution[#table(columns: 2)[a][b][c][d]]
#show grid.where(columns: (auto, auto)): it => [#metadata(none) <kept-grid>#it]
#solution(grid(columns: 2, gutter: 1em)[a][b][c][d])
#solution[
  Text, then a trailing blank line.

]

#context {
  assert.eq(query(table).len(), 1)
  assert.eq(query(<kept-grid>).len(), 1)
}

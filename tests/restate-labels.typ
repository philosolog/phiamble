// Run from the package root: typst compile --root . tests/restate-labels.typ
// Restating a block with labelled parts keeps references to them unambiguous.
#import "../lib.typ": *

#show: setup_page.with(title: "Restate labels", running_header: false)

#theorem[
  Let $ x = 1 $ <eq-x>
  + an item with $ y = 2 $ <eq-y>
  By @eq-x, done.
] <thm>

See @eq-x and @eq-y.

#restate(<thm>)

#context {
  assert.eq(query(<eq-x>).len(), 1)
  assert.eq(query(<eq-y>).len(), 1)
  assert.eq(query(math.equation.where(block: true)).len(), 4)
}

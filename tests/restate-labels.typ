// Run from the package root: typst compile --root . tests/restate-labels.typ
// Restating a block with labelled parts keeps references to them unambiguous.
#import "../lib.typ": *

#show: setup_page.with(title: "Restate labels", running_header: false)

#theorem[
  Let $ x = 1 $ <eq-x>
  + an item with $ y = 2 $ <eq-y>
  #block(inset: 2pt)[#align(center)[$ z = 3 $ <eq-z>]]
  #table(columns: 2)[$u$ <eq-u>][#figure(box[$v$ <eq-v>], caption: [Fig.]) <fig>]
  By @eq-x, done.
] <thm>

See @eq-x, @eq-y, @eq-z and @fig.

#restate(<thm>)

#context {
  for target in (<eq-x>, <eq-y>, <eq-z>, <eq-u>, <eq-v>, <fig>) {
    assert.eq(query(target).len(), 1, message: repr(target))
  }
  assert.eq(query(math.equation.where(block: true)).len(), 6)
}

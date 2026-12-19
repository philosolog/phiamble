// Run from the package root: typst compile --root . tests/restate.typ
// `restate` repeats a labelled block with its original number and does not
// move any counter.
#import "../lib.typ": *

#show: setup_page.with(title: "Restate", start: 2, running_header: false)

#theorem(name: "Lagrange")[If $H <= G$ then $|H|$ divides $|G|$: $ |G| = [G : H] |H| $] <lagrange>
#theorem(num: "A")[A hand-numbered result.] <hand>
#problem[Prove @lagrange.] <prob>

== Summary
#restate(<lagrange>)
#restate(<hand>)
#restate(<prob>)

#theorem[After the restatements.] <after>

#context {
  let at(kind, lbl) = counter(figure.where(kind: kind)).at(locate(lbl)).first()
  assert.eq(at("theorem", <lagrange>), 2)
  assert.eq(at("theorem", <after>), 3)
  // The restated copies are not new figures.
  assert.eq(query(figure.where(kind: "theorem")).len(), 3)
  // The display equation inside was numbered once, not again in the copy.
  assert.eq(query(math.equation.where(block: true)).filter(e => e.numbering != none).len(), 1)
}

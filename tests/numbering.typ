// Run from the package root: typst compile --root . tests/numbering.typ
// Printed numbers, references and the counters must agree, including after
// `start:`, hand-numbered blocks and continuations.
#import "../lib.typ": *

#show: setup_page.with(title: "Numbering", start: 3, prob_start: 2, running_header: false)

#theorem[First.] <thm-a>
#theorem(continuing: true)[Second, part one.] <thm-b>
#theorem_continue[Second, part two.]
#theorem(num: "X")[Hand-numbered.] <thm-x>
#theorem[Third.] <thm-c>
#lemma[A lemma.] <lem-a>

#problem[First problem.] <prob-a>
#problem(continuing: true)[Second problem.]
#problem_continue[Still the second problem.]
#problem[Third problem.] <prob-c>

References: @thm-a, @thm-b, @thm-x, @thm-c, @lem-a, @prob-a, @prob-c.

#context {
  let at(kind, lbl) = counter(figure.where(kind: kind)).at(locate(lbl)).first()
  assert.eq(at("theorem", <thm-a>), 3)
  assert.eq(at("theorem", <thm-b>), 4)
  assert.eq(at("theorem", <thm-c>), 5)
  assert.eq(at("lemma", <lem-a>), 3)
  assert.eq(at("problem", <prob-a>), 2)
  assert.eq(at("problem", <prob-c>), 4)
  // Continuations are not separate figures, so nothing is listed twice.
  assert.eq(query(figure.where(kind: "theorem")).len(), 4)
  assert.eq(query(figure.where(kind: "problem")).len(), 3)
}

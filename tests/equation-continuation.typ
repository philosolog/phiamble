// Run from the package root: typst compile --root . tests/equation-continuation.typ
// Equations in a continued block go on from the block they continue. Inline math
// does not use up numbers, and several split blocks still converge.
#import "../lib.typ": *

#show: setup_page.with(title: "Continued equations", running_header: false)

#problem(continuing: true)[Inline $x$ and $y$. $ a $ <p1>]
#problem_continue(continuing: true)[Inline $z$. $ b $ <p2>]
#problem_continue[$ c $ <p3>]
#solution(continuing: true)[Inline $x$. $ a $ <s1>]
#solution_continue[$ b $ <s2>]
#proof(continuing: true)[Inline $x$. $ a $ <q1>]
#proof_continue[$ b $ <q2>]

#context {
  let number(target) = {
    let eq = query(target).first()
    numbering(eq.numbering, ..counter(math.equation).at(eq.location()))
  }
  assert.eq((<p1>, <p2>, <p3>).map(number), ("(1.1)", "(1.2)", "(1.3)"))
  assert.eq((<s1>, <s2>).map(number), ("(1.1)", "(1.2)"))
  assert.eq((<q1>, <q2>).map(number), ("(1)", "(2)"))
}

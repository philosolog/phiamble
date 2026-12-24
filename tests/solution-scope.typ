// Run from the package root: typst compile --root . tests/solution-scope.typ
// A solution takes its equation prefix from the last problem or exercise, also
// after a continuation, unless the document overrides it.
#import "../lib.typ": *

#show: setup_page.with(title: "Solution scope", running_header: false)

#problem(continuing: true)[A]
#exercise(num: "7")[Another block in between.]
#problem_continue[B]
#solution[$ x = 1 $ <after-continuation>]

#local_equation_scope.update("custom")
#solution[$ x = 1 $ <overridden>]

#context {
  let number(target) = {
    let eq = query(target).first()
    numbering(eq.numbering, ..counter(math.equation).at(eq.location()))
  }
  assert.eq(number(<after-continuation>), "(1.1)")
  assert.eq(number(<overridden>), "(custom.1)")
}

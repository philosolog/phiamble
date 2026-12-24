// Run from the package root: typst compile --root . tests/solution-scope.typ
// A solution takes its equation prefix from the last problem or exercise, also
// after many alternating continuations, unless the document overrides it.
#import "../lib.typ": *

#show: setup_page.with(title: "Solution scope", running_header: false)

#problem(num: "1", continuing: true)[A]
#exercise(num: "7", continuing: true)[B]
#for _ in range(8) [
  #problem_continue(continuing: true)[A, continued.]
  #solution[$ x = 1 $ <problem-eq>]
  #exercise_continue(continuing: true)[B, continued.]
  #solution[$ x = 1 $ <exercise-eq>]
]

#problem(num: "2")[Not continued.]
#problem_continue[Problem 1 again.]
#solution[$ x = 1 $ <problem-eq>]

#local_equation_scope.update("custom")
#solution[$ x = 1 $ <overridden>]

#context {
  let numbers(target) = query(target).map(eq => (
    numbering(eq.numbering, ..counter(math.equation).at(eq.location()))
  )).dedup()
  assert.eq(numbers(<problem-eq>), ("(1.1)",))
  assert.eq(numbers(<exercise-eq>), ("(7.1)",))
  assert.eq(numbers(<overridden>), ("(custom.1)",))
}

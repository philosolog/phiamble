// Run from the package root: typst compile --root . tests/exercise-sections.typ
// Exercises numbered by section start at 1.
#import "../lib.typ": *

#show: setup_page.with(title: "Exercises", running_header: false)

#exercise(section: 3)[First. #context [#metadata(local_equation_scope.get()) <scope>]]
#exercise(section: 3, continuing: true)[Second. #context [#metadata(local_equation_scope.get()) <scope>]]
#exercise_continue[Still the second.]
#exercise(section: 4)[First again. #context [#metadata(local_equation_scope.get()) <scope>]]

#context assert.eq(query(<scope>).map(it => it.value), ("3.1", "3.2", "4.1"))

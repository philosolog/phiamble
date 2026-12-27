// Run from the package root: typst compile --root . tests/course.typ
#import "../lib.typ": *
#let (homework, lecture) = course_templates(
	course: "MATH 1", author: "A. Student", term: "Fall 2026", theme: "academic",
)
#assert.eq(type(lecture), function)
#show: homework.with(3, due: deadline(year: 2026, month: 10, day: 22), theme: "github-light")

#context assert.eq(theme_state.get(), "github-light")
#context assert.eq(document.title, [Homework 3 Solutions])
#problem[P]
#solution[S]

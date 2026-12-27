// One place for what every file of a course repeats.
#import "page.typ": setup_page

/// Page setups for one course, to be kept in that course's `course.typ`:
/// ```typ
/// #import "/preamble/lib.typ": *
/// #let (homework, lecture) = course_templates(course: "MATH 210A", author: "Me", theme: "academic")
/// ```
/// A homework file then needs `#import "/current/MATH-210A/course.typ": *` and
/// `#show: homework.with(3, due: deadline(year: 2026, month: 10, day: 22))`.
/// Every `setup_page` option is accepted in both places; the file wins.
#let course_templates(..defaults) = {
	let page(title, options, body) = setup_page(..((title: title) + defaults.named() + options), body)
	(
		homework: (number, body, ..options) => page("Homework " + str(number) + " Solutions", options.named(), body),
		lecture: (number, body, ..options) => page("Lecture " + str(number) + " Notes", options.named(), body),
	)
}

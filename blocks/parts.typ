// Parts of a problem: (a), (b), (c), with (i), (ii) one level down.
#import "../core/state.typ": part_counter

/// Wraps a `+` list so that it counts (a), (b), and (i), (ii) one level down.
#let parts(body, start: 1) = {
	set enum(numbering: "(a)(i)", full: false, start: start)
	body
}

/// One lettered part with room for paragraphs, equations and figures.
/// Counts by itself and starts over in every problem, exercise, solution and
/// proof. `num: "c"` picks the letter, and later parts go on from there.
#let part(body, num: none) = {
	if num == none { part_counter.step() } else if type(num) == int {
		part_counter.update(num)
	} else {
		let letter = lower(str(num))
		assert(letter.match(regex("^[a-z]$")) != none, message: "part: `num` must be a letter or an integer")
		part_counter.update(letter.to-unicode() - 96)
	}
	block(width: 100%, breakable: true, above: 0.9em, below: 0.9em, grid(
		columns: (auto, 1fr),
		column-gutter: 0.5em,
		context part_counter.display("(a)"),
		body,
	))
}

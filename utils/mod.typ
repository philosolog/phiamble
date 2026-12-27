// Layout and mathematical typesetting utilities.
#import "../core/state.typ": theme_state
#import "../core/colors.typ": get_colors
#import "../blocks/base.typ": environment_box

// --- Equation Utilities ---

/// Renders an annotation label, ensuring spaces are non-breaking.
#let brace_label(s, width: 0pt) = {
	// A bare symbol such as `alpha` arrives as a symbol, not as content.
	let s = if type(s) in (str, content) { s } else { [#s] }
	let label = if type(s) == str {
		text(s.replace(" ", "\u{A0}"))
	} else if s.func() == math.equation {
		s
	} else {
		// box/stack leave math layout; re-enter it so variants (scr, cal) and math font survive.
		math.equation(math.script(s))
	}

	if width == auto {
		label
	} else {
		box(width: width, label)
	}
}

/// Renders an underbrace with a non-wrapping annotation label. The label takes
/// up its own width; `label_width: 0pt` lets it hang over its neighbours.
#let underbrace(eq, label, note: none, label_width: auto) = {
	let annotation = if note == none {
		label
	} else {
		stack(
			dir: ttb,
			spacing: 0pt,
			align(center, brace_label(label, width: auto)),
			align(center, brace_label(note, width: auto)),
		)
	}

	math.underbrace(eq, brace_label(annotation, width: label_width))
}

/// Frame around math, on the baseline of its surroundings: `$boxed(x = 1)$`,
/// `#boxed($x = 1$)`, or `#boxed($ x = 1 $)` for display size.
#let boxed(eq) = context {
	let colors = get_colors(theme_state.get())
	// From math, `eq` arrives as loose symbols that must go back into math.
	let is_words(it) = it.func() in (text, [ ].func())
	let body = if type(eq) != content { $#eq$ } else if (
		eq.func() == math.equation or is_words(eq)
			or (eq.func() == [].func() and eq.children.all(is_words))
	) { eq } else { $#eq$ }
	box(stroke: 0.5pt + colors.text, inset: (x: 3pt), outset: (y: 3pt), {
		set text(top-edge: "bounds", bottom-edge: "bounds")
		body
	})
}

// --- Layout Utilities ---

/// Renders an unnumbered front-matter heading included only in PDF bookmarks.
#let front_matter_heading(title, level: 1) = heading(
	level: level,
	numbering: none,
	outlined: false,
	bookmarked: true,
	title,
)

/// Placeholder block for hidden draft content. Use `visible: true` to render body.
#let wip(body, visible: false) = context {
	if visible {
		body
	} else {
		let colors = get_colors(theme_state.get())

		environment_box(
			title: "Missing content here",
			color: colors.todo,
			fill: colors.todo_fill,
			variant: "accent-left",
			header_mode: "stack",
			[
				_Content here is intentionally hidden for compilation purposes._
			],
		)
	}
}


/// Renders a theme-aware horizontal divider line.
#let divider = context {
	let colors = get_colors(theme_state.get())
	v(8pt)
	line(length: 100%, stroke: 0.5pt + colors.text_muted.transparentize(50%))
	v(8pt)
}

/// Runs `body` with a theme-aware stroke for table rules.
#let with_table_rule_stroke(body) = context {
	let colors = get_colors(theme_state.get())
	body(0.5pt + colors.text_muted.transparentize(35%))
}

/// Table with math-matrix row syntax.
/// Use inside math: `$ tbl(a, b; c, d) $`.
#let tbl(..args) = {
	let raw = args.pos()
	let rows = if raw.len() > 0 and type(raw.first()) == array {
		raw
	} else {
		(raw,)
	}
	let as_math(cell) = $#cell$
	let column_count = 0
	for row in rows {
		if row.len() > column_count {
			column_count = row.len()
		}
	}

	let cells = ()
	for row in rows {
		for cell in row {
			cells.push(as_math(cell))
		}
		for _ in range(row.len(), column_count) {
			cells.push([])
		}
	}

	table(columns: column_count, ..cells)
}

/// Reference an enum item by label string.
/// Enables native @-label support by aliasing to standard ref.
#let eref(name) = ref(label(name))

/// Character annotated with its reading above and its meaning below:
/// `$gloss("漢", "かん", "Han")$` or `#gloss("字", "じ", "character")`.
/// Uses the built-in braces (this file's `underbrace` takes other arguments).
#let gloss(char, reading, meaning) = math.equation(
	block: false,
	math.underbrace(math.overbrace(char, reading), meaning),
)

// Core block and environment machinery for the phiamble package.
#import "../core/state.typ": continued_block_refs, main_text_font, theme_state
#import "../core/colors.typ": get_colors, is_dark_theme, is_academic_theme

// --- Component Constructors ---

#let normalize_block_name(name) = {
	if name == none {
		none
	} else if type(name) == array {
		// Pieces that already have their parentheses, as in "(a) (Lagrange)".
		name.join([ ])
	} else if (
	type(name) == str and name.starts-with("(") and name.ends-with(")")
	) {
		[#name]
	} else {
		[(#name)]
	}
}

/// Whether a block body holds nothing but spaces, metadata and notes to self.
#let is_blank(body) = {
	if body == none { return true }
	if type(body) != content { return body == "" }
	let func = body.func()
	if func in (parbreak, [ ].func(), metadata) { return true }
	if func != [].func() { return false }
	// A note to self is its record followed by whatever it draws.
	let after_note = false
	for child in body.children {
		let is_note = (
			child.func() == metadata and type(child.value) == dictionary
				and "phiamble-note" in child.value
		)
		if not after_note and not is_blank(child) { return false }
		after_note = is_note
	}
	true
}

/// Ends `body` with a QED square on the right, also when it needs a new line.
/// Blank bodies get none: nothing has been shown yet.
#let with_qed(body, proven: true) = {
	if is_blank(body) { return body }
	// Only a sequence may be taken apart: tables, grids and stacks have
	// `children` too.
	let parts = if body.func() == [].func() { body.children } else { (body,) }
	while parts.len() > 0 and parts.last().func() in (parbreak, [ ].func()) {
		let _ = parts.pop()
	}
	parts.join() + h(1fr) + box(width: 0pt) + h(1fr) + if proven { $square.filled$ } else { $square.stroked$ }
}

#let block_gap = 14pt
#let linked_block_gap = 10pt

/// Renders a callout-style header with a title and optional name.
#let callout_header(title, color, muted, name: none) = context {
	let note = normalize_block_name(name)
	text(weight: "bold", fill: color, font: main_text_font)[#title]
	if note != none {
		h(0.3em)
		set text(
			weight: "regular",
			style: "italic",
			fill: muted,
			font: main_text_font,
		)
		show math.equation: set text(fill: muted)
		note
	}
	text(weight: "bold", fill: color, font: main_text_font)[.]
}

/// Packs block metadata into a consistent reference object.
#let pack_block_ref(kind, key, name: none, number: none, scope: none) = (
	kind: kind,
	key: key,
	name: name,
	number: number,
	scope: scope,
)

/// Build a continuation reference for theorem/problem/callout blocks.
#let block_ref(
	kind,
	name: none,
	number: none,
	scope: none,
	key: none,
) = pack_block_ref(
	kind,
	if key != none {
		key
	} else if type(name) == str and name != "" {
		kind + "-ref-" + name.replace(" ", "-")
	} else {
		none
	},
	name: name,
	number: number,
	scope: scope,
)

/// Stores a block reference in the document state for later continuation.
#let store_block_ref(ref) = continued_block_refs.update(refs => {
	refs.insert(ref.at("kind"), ref)
	refs
})

/// Whether a block has to store its reference. A continuation that took its
/// reference from the state must not write it back: every such round trip costs
/// one layout pass, and a few of them keep the document from converging.
#let should_store_ref(active_ref, continued: false, of: none) = (
	active_ref != none and (not continued or of != none)
)

/// Retrieves the most recent block reference of a specific kind.
#let latest_block_ref(kind) = continued_block_refs.get().at(kind, default: none)

/// Resolves a reference object for a block, optionally supporting continuations.
#let resolve_block_ref(kind, of: none, continued: false) = {
	if of != none {
		of
	} else if continued {
		latest_block_ref(kind)
	} else {
		none
	}
}

/// How many numbered equations the earlier parts of a continued block hold.
/// Needs context. Blocks read this in their own context, whose location does
/// not depend on any state; read further inside, it settles a pass later.
#let equation_offset(ref, continued: false) = {
	if continued and ref != none and ref.at("key") != none {
		state("block-eq-" + ref.at("key"), 0).get()
	} else { 0 }
}

/// Configures a local equation scope for a block, optionally continuing numbering.
#let with_local_equations(
	body,
	scope: none,
	continued: false,
	ref_key: none,
	offset: auto,
) = context {
	if ref_key != none {
		let eq_state = state("block-eq-" + ref_key, 0)
		let offset = if offset != auto {
			offset
		} else if continued {
			eq_state.get()
		} else {
			0
		}
		// Track equations incrementally instead of reading the laid-out counter back
		// at the end of the block, which can trigger pagination convergence retries.
		if not continued {
			eq_state.update(_ => 0)
		}
		counter(math.equation).update(0)
		set math.equation(numbering: if scope != none {
			n => "(" + scope + "." + str(offset + n) + ")"
		} else if offset > 0 {
			n => "(" + str(offset + n) + ")"
		} else {
			"(1)"
		})
		// Only numbered display equations use up a number.
		show math.equation.where(block: true): it => {
			if it.numbering != none { eq_state.update(n => n + 1) }
			it
		}
		body
	} else {
		let equation_numbering = if scope != none {
			n => "(" + scope + "." + str(n) + ")"
		} else {
			"(1)"
		}
		if not continued {
			counter(math.equation).update(0)
		}
		set math.equation(numbering: equation_numbering)
		body
	}
}

/// Resolves the continuation state (start, middle, end, or single) for a block.
#let resolve_continuation(
	continuation: "single",
	continued: false,
	continuing: false,
) = {
	if continuation != "single" {
		continuation
	} else if continued and continuing {
		"middle"
	} else if continued {
		"end"
	} else if continuing {
		"start"
	} else {
		"single"
	}
}

/// Low-level styled block renderer used by theorem, callout, and assignment environments.
#let environment_box(
	title: none,
	name: none,
	number: none,
	color: auto,
	fill: auto,
	variant: "box",
	header_mode: "auto",
	body_style: "roman",
	continuation: "single",
	continued: false,
	continuing: false,
	breakable: true,
	body,
) = context {
	let active_theme = theme_state.get()
	let is_dark = is_dark_theme(active_theme)
	let colors = get_colors(active_theme)
	let active_color = if color == auto { colors.theorem } else { color }
	let active_fill = if fill == auto {
		active_color.transparentize(if is_dark { 88% } else { 95% })
	} else {
		fill
	}
	let note = normalize_block_name(name)
	let header_uses_grid = number != none and variant != "plain"
	let stacked = if header_mode == "stack" {
		true
	} else if header_mode == "inline" {
		false
	} else {
		header_uses_grid or variant == "accent-left" or note != none
	}
	let link_state = resolve_continuation(
		continuation: continuation,
		continued: continued,
		continuing: continuing,
	)
	let dotted_top = link_state == "middle" or link_state == "end"
	let dotted_bottom = link_state == "middle" or link_state == "start"
	let top_radius = if link_state == "middle" or link_state == "end" {
		0pt
	} else { 6pt }
	let bottom_radius = if link_state == "middle" or link_state == "start" {
		0pt
	} else { 6pt }
	let accent_radius = (
		top-left: top_radius,
		top-right: top_radius,
		bottom-right: bottom_radius,
		bottom-left: bottom_radius,
	)
	let connector_paint = if variant == "box" {
		active_color
	} else if active_fill != none {
		if is_dark {
			active_fill.lighten(18%)
		} else {
			active_fill.darken(18%)
		}
	} else {
		colors.bg
	}
	let connector_stroke = (
		paint: connector_paint,
		thickness: 1pt,
		dash: "loosely-dotted",
		cap: "round",
	)
	let solid_stroke = 1pt + active_color

	let header_label = {
		set text(weight: "semibold", font: main_text_font)
		text(fill: active_color)[#title]
		if number != none { text(fill: active_color)[ #number] }
		if note != none {
			h(0.3em)
			set text(
				weight: "regular",
				style: "italic",
				fill: colors.text_muted,
				font: main_text_font,
			)
			show math.equation: set text(fill: colors.text_muted)
			note
		}
		if continued {
			h(0.3em)
			set text(
				weight: "regular",
				style: "italic",
				fill: colors.text_muted,
				font: main_text_font,
			)
			[(continued)]
		}
		text(fill: active_color)[.]
	}

	let header = if header_uses_grid {
		grid(
			columns: (1fr, auto),
			column-gutter: 10pt,
			align: (left, right),
			header_label, text(
				weight: "semibold",
				font: main_text_font,
				fill: active_color,
			)[#number],
		)
	} else {
		header_label
	}

	let rendered_body = if body_style == "italic" {
		text(style: "italic")[#body]
	} else {
		body
	}

	if is_academic_theme(active_theme) {
		// Semantic structure without panels, duplicate numbers, or connector rules.
		let is_answer = title in ("Proof", "Solution")
		block(
			width: 100%, breakable: breakable,
			above: 1.5em, below: 0.6em,
		)[
			#let label = {
				set text(size: 12pt) if title in ("Problem", "Exercise")
				set text(fill: colors.text, weight: if is_answer { "regular" } else { "bold" },
					style: if is_answer { "italic" } else { "normal" })
				title
				if number != none { [ #number] }
				if note != none { [ #note] }
				if continued { [ (continued)] }
				[.]
			}
			#if title in ("Problem", "Exercise") {
				block(above: 0pt, below: 0pt, sticky: true, label)
				v(0.6em, weak: false)
				rendered_body
			} else {
				label
				h(0.4em)
				rendered_body
			}
		]
	} else if variant == "plain" {
		block(
			width: 100%,
			above: if link_state == "single" or link_state == "start" {
				block_gap
			} else { linked_block_gap },
			below: if link_state == "single" or link_state == "end" {
				block_gap
			} else { linked_block_gap },
			breakable: breakable,
		)[
			#if dotted_top {
				line(length: 100%, stroke: connector_stroke)
				v(0.35em)
			}
			#if stacked {
				block(below: 0.35em, sticky: true, header)
				rendered_body
			} else {
				header
				h(0.4em)
				rendered_body
			}
			#if dotted_bottom {
				v(0.45em)
				line(length: 100%, stroke: connector_stroke)
			}
		]
	} else if variant == "accent-left" {
		block(
			width: 100%,
			inset: (left: 14pt, right: 8pt, top: 6pt, bottom: 6pt),
			radius: 0pt,
			fill: active_fill,
			stroke: (left: (paint: active_color, thickness: 4pt)),
			above: if link_state == "single" or link_state == "start" {
				block_gap
			} else { linked_block_gap },
			below: if link_state == "single" or link_state == "end" {
				block_gap
			} else { linked_block_gap },
			breakable: breakable,
		)[
			#if dotted_top {
				line(length: 100%, stroke: connector_stroke)
				v(0.45em)
			}
			#block(below: 0.45em, sticky: true, header)
			#rendered_body
			#if dotted_bottom {
				v(0.45em)
				line(length: 100%, stroke: connector_stroke)
			}
		]
	} else {
		block(
			width: 100%,
			inset: (left: 14pt, right: 14pt, top: 10pt, bottom: 10pt),
			radius: accent_radius,
			fill: active_fill,
			stroke: (
				left: solid_stroke,
				right: solid_stroke,
				top: if dotted_top { none } else { solid_stroke },
				bottom: if dotted_bottom { none } else { solid_stroke },
			),
			above: if link_state == "single" or link_state == "start" {
				block_gap
			} else { linked_block_gap },
			below: if link_state == "single" or link_state == "end" {
				block_gap
			} else { linked_block_gap },
			breakable: breakable,
		)[
			#if dotted_top {
				box(width: 100% + 28pt, height: 0pt)[
					#move(dx: -14pt, dy: -10pt)[
						#line(length: 100%, stroke: connector_stroke)
					]
				]
			}
			#if stacked {
				block(below: 0.5em, sticky: true, header)
				rendered_body
			} else {
				header
				h(0.4em)
				rendered_body
			}
			#if dotted_bottom {
				box(width: 100% + 28pt, height: 0pt)[
					#move(dx: -14pt, dy: 10pt)[
						#line(length: 100%, stroke: connector_stroke)
					]
				]
			}
		]
	}
}

// --- Block Metadata ---

/// Every numbered block carries one invisible metadata record inside its
/// figure: what it is, its name, and the body exactly as written. `restate`,
/// `results_outline` and named references read it, and `typst query` can
/// export it.
#let make_block_meta(..fields) = metadata(("phiamble-block": true, ..fields.named()))

/// The metadata record of a numbered block's figure, or `none`.
#let block_meta(fig) = {
	if fig == none or fig.func() != figure { return none }
	let children = if fig.body.has("children") { fig.body.children } else { (fig.body,) }
	let found = children.find(child => (
		child.func() == metadata
			and type(child.value) == dictionary
			and child.value.at("phiamble-block", default: false)
	))
	if found == none { none } else { found.value }
}

#let _sequence = [].func()
#let _styled = { set text(red); [] }.func()

// Elements whose only positional field is `body`, and those that take their
// `children` as positional arguments.
#let _body_elements = (
	math.equation, figure, block, box, pad, strong, emph, underline, list.item,
	table.cell, grid.cell,
)
#let _children_elements = (
	table, grid, stack, list, enum, table.header, table.footer, grid.header, grid.footer,
)

/// `body` without the labels on or inside its equations, figures, lists, tables
/// and layout containers, so that a second copy does not make references to
/// them ambiguous. Other elements are kept as they are.
#let without_labels(body) = {
	if type(body) != content { return body }
	let func = body.func()
	let fields = body.fields()
	let _ = fields.remove("label", default: none)
	if func == _sequence {
		body.children.map(without_labels).join()
	} else if func == _styled {
		func(without_labels(body.child), body.styles)
	} else if func == enum.item {
		let number = fields.at("number", default: auto)
		enum.item(..if number != auto { (number,) }, without_labels(body.body))
	} else if func == align {
		align(..if "alignment" in fields { (body.alignment,) }, without_labels(body.body))
	} else if func in _body_elements and "body" in fields {
		let inner = fields.remove("body")
		func(..fields, without_labels(inner))
	} else if func in _children_elements {
		let children = fields.remove("children")
		func(..fields, ..children.map(without_labels))
	} else {
		body
	}
}

/// Repeat a labelled numbered block elsewhere, with its original number:
/// `#restate(<lagrange>)`. Equations inside are left unnumbered so the copy
/// does not advance equation counters.
#let restate(target) = context {
	let matches = query(target)
	assert(matches.len() > 0, message: "restate: nothing is labelled " + repr(target))
	let fig = matches.first()
	let meta = block_meta(fig)
	assert(meta != none, message: "restate: " + repr(target) + " is not a numbered phiamble block")
	let colors = get_colors(theme_state.get())
	environment_box(
		title: meta.title,
		name: meta.name,
		number: numbering(fig.numbering, ..fig.counter.at(fig.location())),
		color: colors.at(meta.color_key),
		fill: if meta.fill_key != none { colors.at(meta.fill_key) } else { auto },
		variant: meta.variant,
		header_mode: meta.header_mode,
		body_style: meta.body_style,
		{
			set math.equation(numbering: none)
			without_labels(meta.body)
		},
	)
}

/// A list of named results with page numbers. Unnamed blocks show their
/// number only. `kinds` picks which environments are listed.
#let results_outline(
	title: [Results],
	kinds: ("theorem", "lemma", "proposition", "corollary", "definition"),
	..args,
) = {
	let target = kinds.map(kind => figure.where(kind: kind)).reduce((a, b) => a.or(b))
	show outline.entry: it => {
		let meta = block_meta(it.element)
		if meta == none or meta.name == none {
			it
		} else {
			link(
				it.element.location(),
				it.indented(it.prefix(), [#meta.name #box(width: 1fr, it.fill) #it.page()]),
			)
		}
	}
	outline(title: title, target: target, ..args)
}

// --- Specific Environments ---

// Factory function to create standard environments
/// Factory for numbered theorem-like environments.
#let create_numbered_environment(
	kind,
	supplement,
	color_key,
	counter_obj,
	fill_key: none,
	variant: "box",
	header_mode: "auto",
	equation_scope: none,
	body_style: "roman",
) = {
	return (
		body,
		name: none,
		num: none,
		breakable: true,
		continuation: "single",
		continued: false,
		continuing: false,
		ref: none,
		of: none,
	) => {
		// The figure's own counter numbers the block (see `counters` in
		// core/state.typ), so nothing is stepped here. Returning the figure alone
		// keeps a trailing `<label>` attachable.
		let rendered = (
			context {
				let prior_ref = resolve_block_ref(kind, of: of, continued: continued)
				if continued and prior_ref == none {
					panic(
						kind
						+ "_continue requires a prior continued block or explicit `of:` reference",
					)
				}

				let active_theme = theme_state.get()
				let is_dark = is_dark_theme(active_theme)
				let colors = get_colors(active_theme)
				let display_number = if continued {
					prior_ref.at("number")
				} else if num != none {
					num
				} else {
					counter_obj.display()
				}
				let scope_id = if continued {
					prior_ref.at("scope")
				} else if equation_scope != none {
					equation_scope
				} else if num != none {
					if type(num) == str { num } else { str(num) }
				} else {
					str(counter_obj.get().first())
				}
				let display_name = if name != none {
					name
				} else if continued {
					prior_ref.at("name", default: none)
				} else {
					none
				}
				let active_ref = if continued {
					prior_ref
				} else if ref != none {
					block_ref(
						kind,
						name: if ref.at("name", default: none) != none {
							ref.at("name")
						} else { display_name },
						number: display_number,
						scope: scope_id,
						key: if ref.at("key", default: none) != none {
							ref.at("key")
						} else {
							kind + "-ref-" + scope_id
						},
					)
				} else if continuing {
					block_ref(
						kind,
						name: display_name,
						number: display_number,
						scope: scope_id,
						key: kind + "-ref-" + scope_id,
					)
				} else {
					none
				}
				[
					#if should_store_ref(active_ref, continued: continued, of: of) {
						store_block_ref(active_ref)
					}
					#environment_box(
						title: supplement,
						name: display_name,
						number: display_number,
						color: colors.at(color_key),
						fill: if fill_key != none { colors.at(fill_key) } else { auto },
						variant: variant,
						header_mode: header_mode,
						body_style: body_style,
						continuation: continuation,
						continued: continued,
						continuing: continuing,
						breakable: breakable,
						with_local_equations(
							body,
							scope: scope_id,
							continued: continued,
							offset: equation_offset(active_ref, continued: continued),
							ref_key: if active_ref != none { active_ref.at("key") } else {
								none
							},
						),
					)
				]
			}
		)
		if continued {
			// A continuation repeats an existing number, so it is not a new figure.
			rendered
		} else {
			figure(
				{
					make_block_meta(
						kind: kind,
						title: supplement,
						name: name,
						body: body,
						color_key: color_key,
						fill_key: fill_key,
						variant: variant,
						header_mode: header_mode,
						body_style: body_style,
					)
					rendered
					// A hand-numbered block must not use up an automatic number. The
					// update stays inside the figure so the result is one element.
					if num != none { counter_obj.update(n => n - 1) }
				},
				kind: kind,
				supplement: supplement,
				numbering: if num != none { _ => num } else { "1" },
			)
		}
	}
}

/// Create a `*_continue` helper for an existing block environment.
#let make_continue_environment(env) = (
	body,
	..args,
) => env(
	body,
	continued: true,
	..args,
)

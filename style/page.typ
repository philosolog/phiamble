// Page setup and document-level styling.
#import "../core/state.typ": (
	continued_block_refs, main_math_font, main_text_font, numbered_block_figures,
	render_mode_state,
	notes_state, reset_counters, resolve_notes, resolve_solutions, resolve_switch,
	solutions_state, theme_state,
)
#import "../core/state.typ": problem_counter
#import "../core/colors.typ": get_colors, is_academic_theme, is_dark_theme, print_theme, resolve_theme
#import "lilaq.typ": phiamble_diagram_theme
#import "dates.typ": format_date
#import "../blocks/base.typ": block_meta, normalize_block_name

// Import itemize for native enum referencing
#import "@preview/itemize:0.2.0" as itemize

/// Configures the visual styling of the document (colors, fonts, math styles, etc.)
/// without applying page layout properties like margins or headers.
/// Useful for snippets or embedding content in other documents.
///
/// - theme (string): Overrides the default theme ("github-light", "github-dark", or "gruvbox").
/// - named_refs (bool): `@label` to a named block reads "Theorem 3 (Lagrange)".
/// - cjk_font (str, array, none): Font(s) for Chinese and Japanese characters;
///   Latin text keeps the main font.
/// - print (auto, bool): Swaps a dark theme for its light one. `auto` reads
///   `--input print=true`.
/// - body (content): The content to style.
#let setup_theme(
	theme: auto,
	named_refs: false,
	cjk_font: none,
	print: auto,
	body,
) = {
	let active_theme = resolve_theme(theme: theme)
	if resolve_switch(print, "print", default: "false") {
		active_theme = print_theme(active_theme)
	}
	theme_state.update(active_theme)
	let colors = get_colors(active_theme)
	set page(fill: colors.bg)

	set text(
		font: main_text_font,
		size: if is_academic_theme(active_theme) { 10pt } else { 11pt },
		fill: colors.text,
		hyphenate: is_academic_theme(active_theme),
	)
	// CJK fallback: the main font yields every codepoint that CJK fonts should
	// draw, so kanji and hanzi come from `cjk_font` while Latin stays put.
	set text(font: (
		(name: main_text_font, covers: "latin-in-cjk"),
		..if type(cjk_font) == array { cjk_font } else { (cjk_font,) },
	)) if cjk_font != none

	// `latin-in-cjk` leaves the apostrophe to the CJK font, where it is often a
	// full-width glyph. Between Latin letters it belongs to the main font.
	show: it => if cjk_font == none { it } else {
		show regex("\\p{Latin}(?:['’]\\p{Latin}+)+"): it => context {
			let first = if type(text.font) == array { text.font.first() } else { text.font }
			let name = if type(first) == dictionary { first.name } else { first }
			if name == lower(main_text_font) { text(font: main_text_font, it) } else { it }
		}
		it
	}

	// Named references: append the block's name from its metadata record.
	show ref: it => {
		let meta = if named_refs { block_meta(it.element) } else { none }
		if meta == none or meta.name == none { it } else { [#it #normalize_block_name(meta.name)] }
	}

	// Paragraphs
	set par(
		justify: is_academic_theme(active_theme),
		leading: if is_academic_theme(active_theme) { 0.4em } else { 0.65em },
	)

	// Tables
	let table_rule = 0.5pt + colors.text_muted.transparentize(35%)
	set table(
		align: center,
		inset: (x: 6pt, y: 4pt),
		stroke: (x, y) => (
			left: if x > 0 { table_rule } else { none },
			top: if y == 1 { table_rule } else { none },
			right: none,
			bottom: none,
		),
	)
	show table: it => align(center)[#it]

	// Headings
	set heading(numbering: "1.1")
	show heading: it => {
		set text(fill: colors.text, weight: "semibold")
		block(above: 1.5em, below: 0.7em, it)
	}

	show heading.where(level: 1): it => {
		set text(size: 15pt, weight: "semibold", fill: colors.text)
		block(above: 1.8em, below: 0.85em)[#it.body]
	}

	show heading.where(level: 2): it => {
		set text(size: 12pt, weight: "semibold", fill: colors.text)
		block(above: 1.3em, below: 0.5em)[#it.body]
	}

	// Math styling
	set math.equation(numbering: "(1)")
	// `lim` takes its limits underneath, inline too. This lives here because a
	// show rule at the top of an imported module never reaches the importer, and
	// the selector must compare against content (`[lim]`), not a string.
	show math.op.where(text: [lim]): it => math.limits(it)
	let cjk_fonts = if cjk_font == none { () } else if type(cjk_font) == array { cjk_font } else { (cjk_font,) }
	show math.equation: set text(font: (main_math_font, ..cjk_fonts), fill: colors.text)

	// Links — Blue underlined
	show link: it => {
		set text(fill: colors.text)
		underline(it)
	}

	// Apply itemize rule to enable native list references
	show: itemize.config.ref.with(supplement: none)
	show: itemize.default-enum-list


	// Figures (Environments) — Left aligned
	show figure: set align(left)
	// Figures do not break across pages by default; numbered blocks must, or a
	// long one runs off the page.
	show numbered_block_figures: set block(breakable: true)

	// Apply diagram theme for Lilaq diagrams
	show: phiamble_diagram_theme

	// Typst's own code colors and black lines are made for light pages.
	set raw(theme: "dark.tmTheme") if is_dark_theme(active_theme)
	set line(stroke: colors.text) if is_dark_theme(active_theme)

	// Code blocks
	show raw.where(block: true): it => {
		block(
			fill: colors.bg_alt,
			stroke: 1pt + colors.text_muted.transparentize(70%),
			inset: 12pt,
			radius: 4pt,
			width: 100%,
			it,
		)
	}

	show raw.where(block: false): it => {
		box(
			fill: colors.bg_alt,
			inset: (x: 3pt, y: 0pt),
			outset: (y: 3pt),
			radius: 2pt,
			it,
		)
	}

	// Strong/emphasis
	show strong: set text(fill: colors.text, weight: "bold")

	body
}

/// Configures the document-level styling, page layout, and preamble state.
///
/// - title (content): The document title.
/// - subtitle (content): A secondary title or description.
/// - author (content): The author(s) of the document.
/// - date (datetime/dictionary): Date-only datetime or explicit zoned record; see README.
/// - due (datetime/dictionary): Deadline using the same structured format as date.
/// - course (content): The course name/ID for the header.
/// - theme (string): Overrides the default theme ("github-light", "github-dark", or "gruvbox").
/// - named_refs (bool): See `setup_theme`. Off by default.
/// - cjk_font (str, array, none): See `setup_theme`. Off by default.
/// - solutions (auto, bool): Whether `solution` blocks render. `auto` reads
///   `typst compile ... --input solutions=false`; defaults to on.
/// - notes (auto, bool): Whether `q` and `later` render. `auto` reads
///   `--input notes=true`; defaults to off.
/// - print (auto, bool): See `setup_theme`.
/// - render_mode (string): Either "paged" (default) or "html" (skips headers/footers).
/// - running_header (bool): Whether paged output includes the running header.
/// - show_title_block (bool): Whether to render the default title/metadata block.
/// - show_first_page_footer (bool): Whether the page number appears on the first page.
/// - start (int): The starting number for headings and counters.
/// - prob_start (int): The starting number for the problem counter (defaults to `start`).
#let setup_page(
	title: none,
	subtitle: none,
	author: none,
	date: none,
	course: none,
	term: none,
	due: none,
	instructor: none,
	institution: none,
	theme: auto,
	named_refs: false,
	cjk_font: none,
	solutions: auto,
	notes: auto,
	print: auto,
	render_mode: "paged",
	running_header: true,
	show_title_block: true,
	show_first_page_footer: true,
	start: 1,
	prob_start: auto,
	body,
) = {
	// Initialize state and reset all counters
	let due = format_date(due, field: "due")
	let date = format_date(date, field: "date")
	let active_theme = resolve_theme(theme: theme)
	if resolve_switch(print, "print", default: "false") {
		active_theme = print_theme(active_theme)
	}
	let first = if start < 1 { 1 } else { start }
	let requested_prob_start = if prob_start == auto { first } else { prob_start }
	let active_prob_start = if requested_prob_start < 1 { 1 } else {
		requested_prob_start
	}
	render_mode_state.update(render_mode)
	solutions_state.update(resolve_solutions(solutions))
	notes_state.update(resolve_notes(notes))
	reset_counters(start: first)
	problem_counter.update(active_prob_start - 1)
	continued_block_refs.update((:))

	let colors = get_colors(active_theme)
	let author_line = if type(author) == array { author.join(", ") } else { author }
	let doc-meta = (:)
	if type(title) == str {
		doc-meta.insert("title", title)
	}
	if type(author) == str or type(author) == array {
		doc-meta.insert("author", author)
	}

	set document(..doc-meta) if doc-meta.len() > 0


	let page_background = context {
		box(fill: colors.bg, width: 100% + 2in, height: 100% + 2in)[
			#move(dx: -1in, dy: -1in)[]
		]
	}

	let page_args = if render_mode == "html" {
		(
			paper: "us-letter",
			margin: (x: 1in, y: 1in),
			fill: colors.bg,
			background: page_background,
		)
	} else {
		(
			paper: "us-letter",
			margin: (x: 1in, y: 1in),
			fill: colors.bg,
			background: page_background,
			header: if running_header {
				context {
					let show_running_header = counter(page).get().first() > 1
					let header_text_fill = if show_running_header {
						colors.text_muted
					} else {
						colors.text_muted.transparentize(100%)
					}
					let header_rule = if show_running_header {
						0.5pt + colors.text_muted.transparentize(50%)
					} else {
						0.5pt + colors.text_muted.transparentize(100%)
					}

					set text(fill: header_text_fill, size: 9pt)
					grid(
						columns: (1fr, 1fr),
						column-gutter: 12pt,
						align: (left, right),
						if is_academic_theme(active_theme) {
							if course != none { course } else { "" }
						} else { smallcaps(if course != none { course } else { "" }) },
						if is_academic_theme(active_theme) {
							if type(title) == str {
								title.replace(regex("\\s+Solutions$"), "")
							} else if title != none { title } else { "" }
						} else { smallcaps(if title != none { title } else { "" }) },
					)
					v(-8pt)
					line(length: 100%, stroke: header_rule)
				}
			} else {
				none
			},
			footer: context {
				let footer_fill = if show_first_page_footer or counter(page).get().first() > 1 {
					colors.text_muted
				} else {
					colors.text_muted.transparentize(100%)
				}
				set text(fill: footer_fill, size: 9pt)
				align(center)[#counter(page).display()]
			},
		)
	}

	set page(..page_args)

	show: setup_theme.with(theme: active_theme, print: false, named_refs: named_refs, cjk_font: cjk_font)

	// ─── TITLE BLOCK — Official centered header ───
	if show_title_block and title != none and is_academic_theme(active_theme) {
		block(width: 100%, breakable: false, below: 1.2em,
			stroke: 0.5pt + colors.text, inset: (x: 10pt, y: 6pt))[
			#if course != none { text(size: 10pt, weight: "bold", course) }
			#block(width: 100%, above: 0.6em, below: 0.6em)[
				#align(center, text(size: 14.4pt, title))
				#if subtitle != none { align(center, text(size: 11pt, style: "italic", subtitle)) }
			]
			#grid(
				columns: (1fr, 1fr), column-gutter: 16pt, align: (left, right),
				if author != none { text(style: "italic", author_line) } else { [] },
				text(style: "italic", if due != none { [Due: #due] } else if date != none { date } else { [] }),
			)
			#let extra = (if instructor != none { [Instructor: #instructor] }, institution, term,
				if due != none and date != none { [Date: #date] }).filter(x => x != none)
			#if extra.len() > 0 {
				v(0.3em)
				align(center, text(size: 10pt, extra.join(h(1em))))
			}
		]
	} else if show_title_block and title != none {
		align(left)[
			#block(
				inset: (top: 6pt, bottom: 20pt),
				below: 22pt,
				width: 100%,
			)[
				#if course != none {
					text(
						size: 10pt,
						fill: colors.text_muted,
						tracking: 0.08em,
					)[#smallcaps(course)]
					v(6pt)
				}
				#text(size: 19pt, weight: "semibold", fill: colors.text)[#title]
				#if subtitle != none {
					v(5pt)
					text(size: 11pt, fill: colors.text_muted, style: "italic")[#subtitle]
				}
				#let meta_cells = ()
				#if author != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Author])
					meta_cells.push(text(size: 10pt, fill: colors.text_muted)[#author_line])
				}
				#if instructor != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Instructor])
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
					)[#instructor])
				}
				#if institution != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Institution])
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
					)[#institution])
				}
				#if term != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Term])
					meta_cells.push(text(size: 10pt, fill: colors.text_muted)[#term])
				}
				#if due != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Due])
					meta_cells.push(text(size: 10pt, fill: colors.text_muted)[#due])
				}
				#if date != none {
					meta_cells.push(text(
						size: 10pt,
						fill: colors.text_muted,
						weight: "bold",
					)[Date])
					meta_cells.push(text(size: 10pt, fill: colors.text_muted)[#date])
				}
				#if meta_cells.len() > 0 {
					v(10pt)
					grid(
						columns: (72pt, 1fr),
						column-gutter: 10pt,
						row-gutter: 4pt,
						..meta_cells,
					)
				}
				#v(10pt)
				#line(
					length: 100%,
					stroke: 0.7pt + colors.text_muted.transparentize(60%),
				)
			]
		]
	}

	if render_mode == "html" {
		box(fill: colors.bg, width: 100%)[
			// Ensure the visible HTML preview gets the theme background even if the
			// viewer canvas is otherwise white. The inner block preserves normal
			// content flow while the box provides the background color.
			body
		]
	} else {
		body
	}
}

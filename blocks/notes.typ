// Notes to self: questions and things to come back to. Hidden unless notes are
// on (`--input notes=true` or `setup_page(notes: true)`), always collectable.
#import "../core/state.typ": notes_state, theme_state
#import "../core/colors.typ": get_colors

#let _notes_to_self(kind, label_text) = body => [#metadata(("phiamble-note": kind, body: body))<phiamble-note>#context {
	if notes_state.get() {
		let colors = get_colors(theme_state.get())
		text(fill: colors.todo)[*#label_text* #body]
	}
}]

/// A question to ask or look up: `#q[Is this enough?]`.
#let q = _notes_to_self("question", "Q:")
/// Something to finish or review: `#later[Prove this claim]`.
#let later = _notes_to_self("later", "Later:")

/// Lists every `#q`, `#later` and `#todo` with its page. Follows the notes
/// switch; `show_always: true` prints it regardless.
#let review_list(title: [To review], show_always: false) = context {
	let items = query(<phiamble-note>)
	if items.len() > 0 and (show_always or notes_state.get()) {
		heading(level: 1, numbering: none, outlined: false, title)
		let names = (question: [Q], later: [Later], todo: [TODO])
		list(..items.map(it => {
			let loc = it.location()
			[*#names.at(it.value.phiamble-note)* (#link(loc)[p. #counter(page).at(loc).first()]) #it.value.body]
		}))
	}
}

/// A hint inside a problem: `#hint[Apply Gram-Schmidt first.]`.
#let hint(body) = [_Hint:_ #body]

// Run from the package root: typst compile --root . tests/notes.typ
// `--input notes=true` shows the notes.
#import "../lib.typ": *
#show: setup_page.with(title: "Notes to self")

Text. #q[Is this enough?] More text. #later[Prove the claim.]
#todo[Always visible.]
#context assert.eq(query(<phiamble-note>).map(it => it.value.phiamble-note), ("question", "later", "todo"))
#context assert.eq(notes_state.get(), resolve_notes(auto))
#review_list()
#review_list(title: [Everything], show_always: true)

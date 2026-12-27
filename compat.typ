// Names that older documents use. Add this line under the main import of an old
// file and it compiles again, with a warning that names the replacement:
//   #import "/preamble/compat.typ": *
#import "lib.typ" as current

// Typst has no user-level warnings, but it warns about unknown font families.
#let _warn(message) = context { let _ = measure(text(font: message, fallback: true)[.]) }
// The warning goes inside the body, so that `<label>` still finds the block.
#let _renamed(old, new, target) = (..args) => {
	let (..front, body) = args.pos()
	target(..front, ..args.named(), _warn("phiamble: " + old + " is now " + new) + body)
}

#let thm = _renamed("thm", "theorem", current.theorem)
#let defn = _renamed("defn", "definition", current.definition)
#let lem = _renamed("lem", "lemma", current.lemma)
#let cor = _renamed("cor", "corollary", current.corollary)
#let prop = _renamed("prop", "proposition", current.proposition)
#let ex = _renamed("ex", "example", current.example)
#let rem = _renamed("rem", "remark", current.remark)
#let prob = _renamed("prob", "problem", current.problem)
#let sol = _renamed("sol", "solution", current.solution)
#let pf = _renamed("pf", "proof", current.proof)
#let nt = _renamed("nt", "note", current.note)
#let td = _renamed("td", "todo", current.todo)

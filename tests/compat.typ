// Run from the package root: typst compile --root . tests/compat.typ
// Compiles with one "unknown font family" warning per old name in use.
#import "../lib.typ": *
#import "../compat.typ": *
#show: setup_page.with(title: "Old names")

#thm(name: "Old")[Theorem.] <old>
#defn[Definition.]
#prob[Problem.]
#sol[Solution.]
#pf[Proof.]
@old

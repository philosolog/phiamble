// Run from the package root: typst compile --root . tests/math-helpers.typ
// Helpers that printed the wrong symbol or did not compile.
#import "../lib.typ": *

// A thin space, not a comma, before the differential.
#assert(not repr(mint($f$, measure: $mu$)).contains("[,]"))
$ mint(f, measure: mu, over: Omega) $

// The exponent may be positional, as documented.
#assert.eq(normp($f$, 3), normp($f$, p: 3))
$ normp(f) quad normp(f, 3) $

// A bare symbol as the label.
$ underbrace(x + y, alpha) $

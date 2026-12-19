// Run from the package root: typst compile --root . tests/no-shadowing.typ
// A glob import of the package must not replace the built-in `math` module.
#import "../lib.typ": *

#assert.eq(math.equation, std.math.equation)
#show math.equation: set text(fill: blue)
$x + 1$

// The math helpers stay reachable as a namespace.
#assert.eq(maths.calculus.dv, dv)

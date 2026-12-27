// Run from the package root: typst compile --root . tests/derivatives.typ
#import "../lib.typ": *

// `dd` is the differential function; measure-theory helpers keep their output.
#assert.eq(type(dd), function)
#assert(repr($dd(x)$) != repr($upright(d)(x)$))
#assert.eq(rn($nu$, $mu$), $frac(dif #$nu$, dif #$mu$)$)

// A numeric third argument is an order, anything else another variable.
#let d = $partial$
#let (f, x, y) = ($f$, $x$, $y$)
#assert.eq(pdv(f, x, 2), $frac(#d^#2 #f, #d #x^#2)$)
#assert.eq(pdv(f, x, 2), pdv(f, x, n: 2))
#assert.eq(pdv(f, x, [2]), $frac(#d^#[2] #f, #d #x^#[2])$)
#assert.eq(pdv(f, x), $frac(#d #f, #d #x)$)
#let mixed = pdv(f, x, y)
#assert.eq(mixed, $frac(#d^#2 #f, #($#d #x$, $#d #y$).join($thin$))$)
#assert.eq(pdv(f, x, x, y), $frac(#d^#3 #f, #($#d #x^#2$, $#d #y$).join($thin$))$)

$ dd(x) quad dd(x, 2) quad pdv(f, x, 2) quad pdv(f, x, y) quad pdv(f, x, x, y) quad pdv(f, x, n: k) quad pdv(x) quad mint(f) $
$ underbrace(a, "a long label here") + underbrace(b, "another long label") + underbrace(c, "third", note: "with note") $

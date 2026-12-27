// Run from the package root: typst compile --root . tests/expectation.typ
#let native-exponential = $exp(x)$
#import "../lib.typ": *

#assert.eq(Ex, E)
#let x = $X$
#let y = $Y$
#assert.eq(Ex(x), $EE #x$)
#let grouped = $(X + Y)$
#assert.eq(Ex(grouped), $EE #grouped$)
#assert.eq(Ex(x, given: y), $EE lr([#x mid(|) #y])$)
#assert.eq($exp(x)$, native-exponential)
#let rate = $lambda$
#assert.eq(Exponential, Exp)
#assert.eq(Exponential(rate), $op("Exp") lr((#rate))$)

$Ex(X)$
$Ex((X + Y))$
$Ex(X, given: Y)$
$exp(x)$
$X tilde Exp(lambda)$

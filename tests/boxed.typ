// Run from the package root: typst compile --root . tests/boxed.typ
#import "../lib.typ": *
#set page(width: 13cm, height: auto, margin: 8pt)
#set math.equation(numbering: none)

Text #boxed($x = 1$) and #boxed($y_g$) and #boxed($1/2$) xg. #boxed[Some words]
$ a = boxed(x_i + 1) = f(#boxed($x$)), quad boxed(2), quad #boxed($ sum_i y_i $), quad boxed(mat(1, 2; 3, 4)) $

// The frame does not move its content off the baseline: a box around a letter
// without depth is as tall as the letter.
#context assert.eq(measure(boxed($x$)).height, measure({
	set text(top-edge: "bounds", bottom-edge: "bounds")
	$x$
}).height)

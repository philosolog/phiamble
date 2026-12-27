// Stochastic calculus helpers.
#import "calculus.typ": pdv

/// Quadratic variation: `qv(X)` or `qv(X, t: s)`.
#let qv(process, t: $t$) = $lr(chevron.l #process chevron.r)_#t$
/// Quadratic covariation: `qcov(X, Y)`.
#let qcov(first, second, t: $t$) = $lr(chevron.l #first, #second chevron.r)_#t$
/// Right-hand side of Itô's lemma for f(t, X_t). With `drift:` and `vol:` it is
/// written out for dX = drift dt + vol dB: `ito(f, drift: mu, vol: sigma)`.
#let ito(f, process: $X_t$, noise: $B_t$, t: $t$, x: $x$, drift: none, vol: none) = {
	let (ft, fx, fxx) = (pdv(f, t), pdv(f, x), pdv(f, x, n: 2))
	if drift == none and vol == none {
		$#ft dif #t + #fx dif #process + 1/2 #fxx (dif #process)^2$
	} else {
		assert(drift != none and vol != none, message: "ito: give both `drift` and `vol`")
		$lr((#ft + #drift #fx + 1/2 #vol^2 #fxx)) dif #t + #vol #fx dif #noise$
	}
}

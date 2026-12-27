// Run from the package root: typst compile --root . tests/pictures.typ
#import "../lib.typ": *
#show: setup_page.with(title: "Pictures", theme: "github-light")

#plot(x => calc.sin(x))
#plot(domain: (0, 4), (x => calc.sqrt(x), $sqrt(x)$), (x => x, $x$), caption: [Two curves.])
#secant_plot(x => x * x * x / 4 + 1, 0.5, 2.5)
#epsdelta_plot(x => x * x, 1, eps: 0.5, delta: 0.2)
#number_line((-2, 2), points: ((-1, $-1$), (1, $1$)), nbhds: ((1, 0.35, $epsilon$),), intervals: ((-1.5, -0.5, $A$, "[)"),))
#payoff_plot(long_call(100, premium: 5), long_put(100, premium: 4))
#let straddle = (long_call(100, premium: 5), long_put(100, premium: 4))
#assert.eq(straddle.map(leg => (leg.value)(100)).sum(), -9)
#assert.eq((short_call(100, premium: 5).value)(120), -15)
#chain($mat(0.7, 0.3; 0.4, 0.6)$)
#chain($mat(0, 1/2, 1/2; 1/3, 1/3, 1/3; 1, 0, 0)$, states: ($A$, $B$, $C$))
#chain(((0, 1, 0, 0), (0.5, 0, 0.5, 0), (0, 0.5, 0, 0.5), (0, 0, 0, 1)), layout: "line")
$ dif f(t, X_t) = ito(f) = ito(f, drift: mu, vol: sigma) $
$ qv(X) = integral_0^t sigma_s^2 dif s, quad qcov(X, Y), quad PV = C annuity(r, n), quad disc(r, n) $
$ NPV, quad FV, quad X tilde Exp(lambda) $
#chain(((0.2, 0.3, 0.5, 0), (0.25, 0.25, 0.25, 0.25), (0, 0.1, 0, 0.9), (0.5, 0.5, 0, 0)))

// Plots and pictures with sensible defaults: centred, no equation number, no
// markers on function curves, legend beside the plot instead of on the curve.
#import "lilaq.typ": lq, tiptoe
#import "../core/state.typ": theme_state
#import "../core/colors.typ": get_colors

#let _curve(f, domain, samples, ..args) = {
	let xs = lq.linspace(..domain, num: samples)
	lq.plot(xs, xs.map(f), mark: none, ..args)
}
#let _frame(body, caption) = {
	if caption == none { align(center, block(breakable: false, body)) } else {
		// Left-aligned like the preamble's other figures.
		figure(body, caption: caption, kind: image)
	}
}
#let _beside = (position: left + horizon, dx: 100%, pad: 0.8em)

/// Plot functions: `#plot(x => x * x)` or, with labels,
/// `#plot(domain: (0, 4), (x => calc.sqrt(x), $sqrt(x)$), (x => x, $x$))`.
/// Anything from `lq` can be mixed in, and other named arguments go to
/// `lq.diagram`.
///
/// - domain (array): Range of x for the functions.
/// - legend (auto, none, dictionary): `auto` puts it to the right of the plot.
/// - caption (none, content): Makes the plot a numbered figure, set to the left
///   like every figure here.
#let plot(..items, domain: (-5, 5), samples: 300, width: 8cm, height: 5cm, legend: auto, caption: none) = {
	let labelled = false
	let drawn = ()
	for item in items.pos() {
		if type(item) == function { drawn.push(_curve(item, domain, samples)) } else if (
			type(item) == array and item.len() == 2 and type(item.first()) == function
		) {
			labelled = true
			drawn.push(_curve(item.first(), domain, samples, label: item.last()))
		} else { drawn.push(item) }
	}
	let legend = if legend != auto { legend } else { _beside }
	_frame(lq.diagram(width: width, height: height, legend: legend, ..items.named(), ..drawn), caption)
}

// Numerical derivative, good enough for pictures.
#let _slope(f, x, h: 1e-5) = (f(x + h) - f(x - h)) / (2 * h)
#let _axis_labels(ticks) = (ticks: ticks, subticks: none)

/// Secant of `f` through `a` and `b`, with the parallel tangent the Mean Value
/// Theorem promises: `#secant_plot(x => x * x, 0.5, 2)`.
///
/// - tangent (auto, none, float): `auto` finds the point, `none` leaves it out.
/// - labels (array): Tick labels for a, the tangent point and b.
#let secant_plot(f, a, b, tangent: auto, domain: auto, labels: ($a$, $c$, $b$), width: 8cm, height: 5cm, caption: none, ..args) = context {
	let colors = get_colors(theme_state.get())
	let domain = if domain == auto { (a - (b - a) * 0.25, b + (b - a) * 0.25) } else { domain }
	let m = (f(b) - f(a)) / (b - a)
	let c = if tangent != auto { tangent } else {
		let gap(x) = _slope(f, x) - m
		let xs = lq.linspace(a, b, num: 202).slice(1, -1)
		let k = range(xs.len() - 1).find(k => gap(xs.at(k)) * gap(xs.at(k + 1)) <= 0)
		if k != none {
			let (lo, hi) = (xs.at(k), xs.at(k + 1))
			for _ in range(30) {
				let mid = (lo + hi) / 2
				if gap(lo) * gap(mid) <= 0 { hi = mid } else { lo = mid }
			}
			(lo + hi) / 2
		}
	}
	let line_at(x0, slope) = _curve(x => f(x0) + slope * (x - x0), domain, 2, stroke: (paint: if x0 == a { colors.warning } else { colors.accent }, dash: if x0 == a { none } else { "dashed" }))
	let marks = ((a, labels.at(0)), ..if c != none { ((c, labels.at(1)),) }, (b, labels.at(2)))
	let xs = marks.map(p => p.first())
	_frame(lq.diagram(
		width: width, height: height, legend: none,
		xaxis: _axis_labels(marks), yaxis: (ticks: none),
		_curve(f, domain, 300, stroke: 1.2pt + colors.text),
		line_at(a, m),
		..if c != none { (line_at(c, _slope(f, c)),) },
		lq.plot(xs, xs.map(f), stroke: none, mark: "o", mark-color: colors.text),
		..args,
	), caption)
}

/// The ε–δ picture for `f` at `x0`: `#epsdelta_plot(x => x * x, 1, eps: 0.5, delta: 0.2)`.
///
/// - limit (auto, float): L, by default f(x0).
/// - names (array): Labels for x0 and L.
#let epsdelta_plot(f, x0, eps: 0.5, delta: 0.25, limit: auto, domain: auto, names: ($x_0$, $L$), width: 8cm, height: 5cm, caption: none, ..args) = context {
	let colors = get_colors(theme_state.get())
	let limit = if limit == auto { f(x0) } else { limit }
	let domain = if domain == auto { (x0 - 4 * delta, x0 + 4 * delta) } else { domain }
	let (x, y) = names
	let shade(color) = color.transparentize(75%)
	_frame(lq.diagram(
		width: width, height: height, legend: none, xlim: domain,
		xaxis: (position: bottom, .._axis_labels(((x0 - delta, $#x - #sym.delta$), (x0, x), (x0 + delta, $#x + #sym.delta$)))),
		yaxis: (position: left, .._axis_labels(((limit - eps, $#y - epsilon$), (limit, y), (limit + eps, $#y + epsilon$)))),
		lq.fill-between(domain, (limit - eps,) * 2, y2: (limit + eps,) * 2, fill: shade(colors.accent)),
		lq.fill-between((x0 - delta, x0 + delta), (limit - eps,) * 2, y2: (limit + eps,) * 2, fill: shade(colors.warning)),
		lq.vlines(x0 - delta, x0 + delta, stroke: (paint: colors.warning, dash: "dashed")),
		_curve(f, domain, 300, stroke: 1.2pt + colors.text),
		lq.plot((x0,), (limit,), stroke: none, mark: "o", mark-color: colors.text),
		..args,
	), caption)
}

/// Number line: `#number_line((-2, 2), points: ((-1, $-1$), (1, $1$)), nbhds: ((1, 0.25, $epsilon$),))`.
///
/// - points (array): Dots as (x, label).
/// - nbhds (array): Open neighbourhoods as (centre, radius, label).
/// - intervals (array): (from, to, label, "[)"), brackets optional.
#let number_line(range, points: (), nbhds: (), intervals: (), width: 9cm, caption: none) = context {
	let colors = get_colors(theme_state.get())
	let (lo, hi) = range
	let at(x) = (x - lo) / (hi - lo) * width
	let spans = (
		..nbhds.map(((c, r, ..rest)) => (c - r, c + r, rest.at(0, default: none), "()")),
		..intervals.map(((a, b, ..rest)) => (a, b, rest.at(0, default: none), rest.at(1, default: "[]"))),
	)
	let axis = 1.1cm
	let put(x, y, body) = place(top + left, dx: at(x), dy: y, place(center + horizon, body))
	_frame(box(width: width, height: 1.9cm, {
		for (a, b, name, ends) in spans {
			place(top + left, dx: at(a), dy: axis - 4pt, rect(width: at(b) - at(a), height: 8pt, fill: colors.accent.transparentize(70%)))
			for (x, end) in ((a, ends.first()), (b, ends.last())) { put(x, axis, text(1.3em, fill: colors.accent, end)) }
			if name != none { put((a + b) / 2, axis - 0.65cm, name) }
		}
		place(top + left, dy: axis, tiptoe.line(length: width, stroke: 0.8pt + colors.text, tip: tiptoe.stealth, toe: tiptoe.stealth))
		for (x, ..name) in points {
			put(x, axis, circle(radius: 2pt, fill: colors.text))
			if name.len() > 0 { put(x, axis + 0.5cm, name.first()) }
		}
	}), caption)
}

// --- Option payoffs ---
#let _leg(sign, payoff) = (strike, premium: 0) => (
	strike: strike,
	value: s => sign * (payoff(s, strike) - premium),
)
/// Option positions for `payoff_plot`: `long_call(100, premium: 5)`.
#let long_call = _leg(1, (s, k) => calc.max(s - k, 0))
#let short_call = _leg(-1, (s, k) => calc.max(s - k, 0))
#let long_put = _leg(1, (s, k) => calc.max(k - s, 0))
#let short_put = _leg(-1, (s, k) => calc.max(k - s, 0))

/// Profit at expiry of one or more option positions, added up:
/// `#payoff_plot(long_call(100, premium: 5), long_put(100, premium: 4))`.
#let payoff_plot(..legs, spot: auto, width: 8cm, height: 5cm, caption: none) = {
	let legs_drawn = legs.pos()
	let strikes = legs_drawn.map(leg => leg.strike)
	let (least, most) = (calc.min(..strikes), calc.max(..strikes))
	let spot = if spot == auto { (least * 0.6, most * 1.4) } else { spot }
	// Kinks sit at the strikes, so those points are exact.
	let xs = (spot.first(), ..strikes.filter(k => k > spot.first() and k < spot.last()).dedup().sorted(), spot.last())
	_frame(lq.diagram(
		width: width, height: height, legend: none, xlim: spot,
		xlabel: $S_T$, ylabel: [Profit],
		xaxis: (position: bottom),
		yaxis: (position: left),
		..legs.named(),
		lq.hlines(0, stroke: 0.5pt + gray),
		lq.plot(xs, xs.map(s => legs_drawn.map(leg => (leg.value)(s)).sum()), mark: none),
	), caption)
}

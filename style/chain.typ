// Markov chain state diagrams from a transition matrix.
#import "fletcher.typ" as fl

// The rows of `mat(...)`, `$mat(...)$` or an array of arrays.
#let _rows(matrix) = {
	if type(matrix) == array { return matrix }
	let it = matrix
	while it.func() != math.mat {
		let next = if it.has("body") { it.body } else if it.has("children") {
			it.children.find(child => child.func() == math.mat)
		}
		assert(next != none, message: "chain: expected a matrix such as $mat(0.5, 0.5; 1, 0)$")
		it = next
	}
	it.rows
}
#let _is_zero(cell) = {
	if type(cell) in (int, float) { cell == 0 } else {
		cell in ([], [0], [0.0], $0$, $$, $dot.c$.body)
	}
}

/// State diagram of a transition matrix: `#chain($mat(0.7, 0.3; 0.4, 0.6)$)`.
/// Zero entries draw no arrow.
///
/// - states (auto, array): Labels, 1, 2, ... by default.
/// - layout (str, array): "circle", "line", or one (x, y) position per state.
/// - spacing (length): Distance between neighbouring states.
#let chain(matrix, states: auto, layout: "circle", spacing: 3cm, ..args) = {
	let rows = _rows(matrix)
	let n = rows.len()
	assert(rows.all(row => row.len() == n), message: "chain: the matrix must be square")
	let states = if states == auto { range(1, n + 1).map(k => $#k$) } else { states }
	assert(states.len() == n, message: "chain: one label per state, please")
	let straight = layout == "line" or (layout == "circle" and n <= 2)
	let at = if type(layout) == array { layout } else if straight {
		range(n).map(k => (k, 0))
	} else {
		let radius = 0.5 / calc.sin(180deg / n)
		range(n).map(k => {
			let angle = 90deg - 360deg * k / n
			(radius * calc.cos(angle), -radius * calc.sin(angle))
		})
	}
	assert(at.len() == n, message: "chain: one position per state, please")
	let (cx, cy) = (at.map(p => p.at(0)).sum() / n, at.map(p => p.at(1)).sum() / n)
	let items = range(n).map(k => fl.node(at.at(k), states.at(k), shape: "circle", radius: 0.42cm, name: label("s" + str(k))))
	for i in range(n) {
		for j in range(n) {
			let p = rows.at(i).at(j)
			if _is_zero(p) { continue }
			let shown = text(0.85em, $#p$)
			let (a, b) = (label("s" + str(i)), label("s" + str(j)))
			if i == j {
				// Loops point away from the middle of the picture.
				let (dx, dy) = (at.at(i).at(0) - cx, at.at(i).at(1) - cy)
				let out = if straight or (calc.abs(dx) < 1e-6 and calc.abs(dy) < 1e-6) { 90deg } else { calc.atan2(dx, -dy) }
				items.push(fl.edge(a, b, shown, "-|>", bend: 130deg, loop-angle: out))
			} else {
				let both = not _is_zero(rows.at(j).at(i))
				let skips = straight and calc.abs(i - j) > 1
				let bend = if skips { 38deg } else if both { 18deg } else { 0deg }
				// Around a circle, labels sit nearer the start of their arrow, which
				// keeps the ones inside apart.
				items.push(fl.edge(a, b, shown, "-|>", bend: bend, label-pos: if straight { 0.5 } else if calc.abs(i - j) in (1, n - 1) { 0.36 } else { 0.25 }, label-side: left, label-sep: 0.25em))
			}
		}
	}
	align(center, block(breakable: false, fl.diagram(spacing: spacing, node-inset: 0pt, ..items, ..args)))
}

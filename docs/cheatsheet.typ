// One-page cheat sheet: typst compile --root . docs/cheatsheet.typ
// Every example is compiled from the code printed next to it.
#import "../lib.typ" as lib: *

#let version = toml("../typst.toml").package.version
#show: setup_theme.with(theme: "github-light")
#set page(paper: "us-letter", flipped: true, margin: (x: 0.8cm, top: 0.7cm, bottom: 0.6cm), columns: 3)
#set columns(gutter: 0.45cm)
#set text(size: 7.4pt)
#set par(leading: 0.42em, spacing: 0.55em)
#set math.equation(numbering: none)
#set heading(numbering: none)
#show heading: it => block(above: 0.75em, below: 0.4em, width: 100%, stroke: (bottom: 0.5pt + blue.darken(20%)), inset: (bottom: 2pt), text(9pt, blue.darken(30%), it.body))
#show raw.where(block: true): it => block(width: 100%, fill: luma(245), inset: 4pt, radius: 2pt, text(size: 0.86em, it.lines.map(line => line.body).join(linebreak())))
#show raw.where(block: false): it => text(fill: rgb("#0a3069"), it.text, font: "DejaVu Sans Mono", size: 0.86em)

#let row(..cells) = grid(columns: (1.55fr, 1fr), column-gutter: 5pt, row-gutter: 5pt, align: horizon, ..cells)
// Code on the left, its result on the right.
#let ex(..codes) = row(..codes.pos().map(code => (code, eval(code.text, mode: "markup", scope: dictionary(lib)))).flatten())
#let says(..cells) = row(..cells)

#place(top + center, scope: "parent", float: true, clearance: 1em)[
	#text(13pt, weight: "bold")[phiamble #version] #h(0.6em) #text(8pt)[`#import "/preamble/lib.typ": *`]
]

= Where this differs from standard Typst
#grid(
	columns: (1.25fr, 0.85fr, 1.25fr), column-gutter: 4pt, row-gutter: 4pt, align: horizon,
	[*You type, in math*], [*Here*], [*Standard Typst*],
	..(
		([`Pr(A)`], [$Pr(A)$], [$std.math.Pr (A)$]),
		([`Ex(X)` or `#E($X$)`], [$Ex(X)$], [undefined]),
		([`E(X)`], [$E(X)$], [$E(X)$, only a letter]),
		([`Exp(lambda)`], [$Exp(lambda)$], [undefined, `exp` is $exp$]),
		([`Re z`, `Im z`], [$Re z, Im z$], [$std.sym.Re z, std.sym.Im z$]),
		([`A^TT`], [$A^TT$], [$A^std.sym.TT$, use `A^top`]),
		([`II`], [$II$], [$std.sym.II$]),
		([`iff`, `implies`], [$iff, implies$], [`<==>`, `==>`]),
		([`to`, `eps`, `veps`, `vphi`], [$to, eps, veps, vphi$], [`->`, `epsilon`, `epsilon.alt`, `phi.alt`]),
		([`dd(x)`, `pd(x)`], [$dd(x), pd(x)$], [`dif x`, `partial x`]),
		([`tbl(a, b; c, d)`], [a table], [undefined]),
		([`lim_(x -> 0)` in a line], [$lim_(x -> 0)$], [limit at the side]),
	).flatten(),
)
- Names with an underscore need `#` in math: `#to_as`, `#conv_hull`. Without it, `_` starts a subscript.
- `cancelto` wants its own dollars: `#cancelto($x$, 0)`.
- `divider`, `note`, `op` and `underbrace` are this preamble's. The originals are `std.divider`, `sym.note`, `math.op`, `math.underbrace`.
- `math` is untouched. The preamble's math modules are under `maths`, such as `maths.calculus`.
- Display equations are numbered, and start over in each problem: (3.1), (3.2). For none, `#set math.equation(numbering: none)`.
- `figure` is set to the left. Tables have no outer border.
- `date:` and `due:` take `deadline(...)` or `datetime(...)`, never text.

= Page
```typ
#show: setup_page.with(title: "Homework 3",
  course: "MATH 1", author: "Me", term: "Fall 2026",
  due: deadline(year: 2026, month: 10, day: 22, hour: 17),
  theme: "academic")
```
Themes: `github-light`, `github-dark`, `gruvbox`, `academic`, `academic-dark`. More options: `subtitle`, `named_refs`, `cjk_font`, `prob_start`.

*One file per course*, `course.typ`:
```typ
#import "/preamble/lib.typ": *
#let (homework, lecture) = course_templates(
  course: "MATH 1", author: "Me", theme: "academic")
```
then `#show: homework.with(3, due: ...)` or `lecture.with(12)`.

*Switches*, also as `setup_page` options:
#says(
	[`--input solutions=false`], [hide solutions],
	[`--input notes=true`], [show `#q`, `#later`],
	[`--input print=true`], [light theme],
)

= Blocks
`theorem` `definition` `lemma` `axiom` `corollary` `proposition` `fact` `example` `remark` `proof` `problem` `exercise` `solution` `note` `recall` `warning` `todo`
#says(
	[`#theorem(name: "Euler")[...] <eu>`], [named; cite with `@eu`],
	[`#problem(num: "2.4")[...]`], [your own number],
	[`#exercise(section: "1.2")[...]`], [numbered 1.2.1],
	[`#proof(proven: false)[...]`], [open square $square.stroked$],
	[`#proof(qed: false)[...]`], [no square],
	[`#solution[]`], [blank: no square],
	[`#solution(continuing: true)[...]`], [go on with `#solution_continue`],
	[`#restate(<eu>)`], [repeat a theorem],
	[`#divider`, `#wip[...]`], [rule, hidden draft],
	[`#results_outline()`], [list of named results],
	[`#eref("a")`], [cite a list item `<a>`],
)

#colbreak()
= Parts, hints, notes to self
#says(
	[`#parts[...]` around a `+` list], [(a), (b); nested (i), (ii)],
	[`#part[...]` each], [same, for long parts],
	[`#solution(part: auto)[...]`], [_Solution (a)_, then (b)],
	[`#solution(part: "c")[...]`], [_Solution (c)_],
	[`#hint[Use @eu.]`], [#hint[Use Theorem 1.]],
	[`#q[Why?]` `#later[Prove it]`], [hidden unless notes are on],
	[`#review_list()`], [all of these, with pages],
)

= Calculus and stochastic calculus
#ex(
	`$dv(f, x), dv(f, x, n: 2)$`,
	`$pdv(f, x), pdv(f, x, 2)$`,
	`$pdv(f, x, y), pdv(f, x, x, y)$`,
	`$dd(x), dd(x, 2), grad f, lap f$`,
	`#cancelto($x - x$, 0)`,
	`$qv(X), qcov(X, Y)$`,
	`$ito(f)$`,
	`$ito(f, drift: mu, vol: sigma)$`,
)

= Probability and measure
#ex(
	`$Pr(A), Pr(A, given: B)$`,
	`$Ex(X), Ex(X, given: Y)$`,
	`$Var(X), Cov(X, Y), ind(A)$`,
	`$X_n #to_d X, X_n #to_p X, X_n #to_as X$`,
	`$X_i iid Exp(lambda), X indep Y$`,
	`$mint(f, measure: mu, over: A)$`,
	`$rn(nu, mu), sigalg, borel, Lp(2)$`,
	`$f_n #to_m f, f_n #to_ae f$`,
)

= Analysis, algebra, notation
#ex(
	`$argmin_x f, sup_x f, supp f$`,
	`$clos(A), intr(A), bdy(A), ball(x, r)$`,
	`$A^TT, rank A, nullity A, span S$`,
	`$dmat(1, 2), imat(2), zmat(2)$`,
	`$iprod(u, v), Set(x, x > 0)$`,
	`$Union_n A_n, Inter_n A_n$`,
	`$ub(P), calF, a st b$`,
	`$underbrace(x + y, "label")$`,
	`$boxed(x = 1)$`,
)

= Finance
#ex(
	`$PV = C annuity(r, n)$`,
	`$FV, NPV, disc(r, n)$`,
)

#colbreak()
= Pictures
#let shown(code, scale: 42%) = block(breakable: false, above: 0.6em, below: 0.6em, grid(columns: (1.35fr, 1fr), column-gutter: 4pt, align: horizon, code, std.scale(scale, reflow: true, block(width: 9.4cm, { set text(12pt); eval(code.text, mode: "markup", scope: dictionary(lib)) }))))
#shown(```typ
#plot(domain: (0, 4),
  (x => calc.sqrt(x), $sqrt(x)$),
  (x => x / 2, $x / 2$))
```, scale: 32%)
#shown(```typ
#secant_plot(x => x * x, 0.5, 2)
```, scale: 32%)
#shown(```typ
#epsdelta_plot(x => x * x, 1,
  eps: 0.5, delta: 0.2)
```, scale: 32%)
#shown(```typ
#number_line((-2, 2),
  points: ((0, $0$), (1, $1$)),
  nbhds: ((1, 0.4, $epsilon$),))
```, scale: 38%)
#shown(```typ
#payoff_plot(
  long_call(100, premium: 5),
  short_call(120, premium: 2))
```, scale: 32%)
#shown(```typ
#chain($mat(0.7, 0.3; 0.4, 0.6)$)
```, scale: 50%)
`caption:` turns a plot into a figure. `lq` (Lilaq) and `fletcher` are there for anything else.

= Updating, and old files
- Take the newest version: `git submodule update --remote preamble`. A given version: `git -C preamble checkout v0.3.0`.
- A file that says `unknown variable: thm` (or `defn`, `lem`, `cor`, `prop`, `ex`, `rem`, `prob`, `sol`, `pf`, `nt`, `td`) needs one more line under its import:
```typ
#import "/preamble/compat.typ": *
```
- `CHANGELOG.md` lists what changed in every version.

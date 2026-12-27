# Changelog

A change that can alter or break an existing document is listed under **Breaking**. A block name that is removed or renamed stays in `compat.typ`, so that old documents compile with one more import.

## 0.3.0 (2026-12-27)

**Breaking**

- `Exp(lambda)` is the exponential distribution, same as `Exponential`. The expectation is `Ex(X)` or `E($X$)`.
- `dd` is the differential function, `dd(x)`. The upright "d" from the measure theory helpers used to replace it. For a bare "d", use `dif`.
- `pdv(f, x, y)` is a mixed partial. A numeric third argument is still an order, `pdv(f, x, 2)`. A symbolic order is now `pdv(f, x, n: k)`.
- `underbrace` labels take up their own width, so neighbours no longer overlap. `label_width: 0pt` restores the old look.
- Blank `solution` and `proof` blocks have no QED square.

**Fixed**

- `boxed` sits on the baseline, leaves room for subscripts and fractions, and sets `$boxed(x)$` as math.
- The QED square stays on the right when the last line is full.

**Added**

- `parts` and `part` for (a), (b), (c), and `solution(part: auto)` for a solution to each.
- `q` and `later`, notes to self that only show with `--input notes=true`, and `review_list` to collect them with the todos.
- `hint`.
- `course_templates`, which keeps course, author and theme in one file.
- `--input print=true`, which swaps a dark theme for a light one.
- `plot`, `secant_plot`, `epsdelta_plot`, `number_line`, `payoff_plot`, and `chain` for Markov chains.
- `ito`, `qv`, `qcov`, `PV`, `NPV`, `FV`, `annuity`, `disc`.
- `compat.typ`, with the short block names removed in May 2026 (`thm`, `defn`, `prob`, `sol` and others). Each use warns and names the replacement.
- A one-page cheat sheet, `docs/cheatsheet.typ`.
- Tests that run on every pull request, and a release for every new version in `typst.toml`.

## 0.2.0 (2026-12-19)

- Solutions toggle, named results, `restate`, CJK fonts and `gloss`.
- Later fixes under the same number: continued equation numbers, page breaks, dark theme contrast, author lists.

## 0.1.1 (2026-12-19)

- The preamble no longer replaces Typst's `math` module. Block counters are unified, and `lim` takes its limits below.

## 0.1.0 (2026-05-11)

- First version.

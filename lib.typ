// phiamble Package Entry Point
// This module consolidates all components and provides a comprehensive default preamble.

// --- External Dependencies ---
#import "@preview/mannot:0.4.0": markrect
#import "@preview/algorithmic:1.0.7"
#import "@preview/suiji:0.5.1" as suiji
#import "@preview/pavemat:0.2.0": pavemat
#import "@preview/zero:0.6.1" as zero
#import "@preview/zebraw:0.6.3" as zebraw
#import "@preview/taskize:0.2.13": tasks

// --- Core & Style ---
#import "core/state.typ": *
#import "core/colors.typ": *
#import "style/lilaq.typ": *
#import "style/fletcher.typ" as fletcher
#import "style/page.typ": setup_page, setup_theme
#import "style/dates.typ": deadline
#import "style/course.typ": course_templates
#import "style/chain.typ": chain
#import "style/plots.typ": (
	epsdelta_plot, long_call, long_put, number_line, payoff_plot, plot,
	secant_plot, short_call, short_put,
)

// --- Templates ---
// Vendored from arkheion 0.1.3 (MIT, see templates/arkheion/LICENSE).
#import "templates/arkheion/arkheion.typ": arkheion, arkheion-appendices

// --- Blocks ---
#import "blocks/base.typ": *
#import "blocks/theorem.typ": *
#import "blocks/callouts.typ": *
#import "blocks/assignment.typ": *
#import "blocks/continuations.typ": *
#import "blocks/parts.typ": part, parts
#import "blocks/notes.typ": hint, later, q, review_list

// --- Mathematics ---
#import "math/symbols.typ": *
#import "math/calculus.typ": *
#import "math/linear-algebra.typ": *
#import "math/analysis.typ": *
#import "math/probability.typ": *
#import "math/measure-theory.typ": *
#import "math/stochastic.typ": ito, qcov, qv
#import "math/finance.typ": NPV, PV, FV, annuity, disc
#import "utils/mod.typ": *

// --- Re-exports as Namespaces ---
#import "blocks/mod.typ" as blocks
#import "core/mod.typ" as core
#import "style/mod.typ" as style
// Not `math`: a glob import would replace the built-in `math` module.
#import "math/mod.typ" as maths
#import "utils/mod.typ" as utils

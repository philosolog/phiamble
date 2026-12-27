// Assignment/problem/solution blocks.
#import "../core/state.typ": (
exercise_counter, local_equation_scope, part_counter, problem_counter,
solution_part_counter, solutions_state, theme_state,
)
#import "../core/colors.typ": get_colors
#import "base.typ": (
block_ref, environment_box, equation_offset, make_block_meta,
normalize_block_name, resolve_block_ref, should_store_ref, store_block_ref,
with_local_equations, with_qed,
)

// Which kind of block published the current scope, if `*_continue` can go on from
// it. Only constants are written here, so it is settled after one layout pass.
#let _scope_source = state("phiamble-scope-source", none)

// Leaves the scope for the solutions that follow. When a block is continued with
// no other block in between, the scope is still the current one. Writing back a
// value that was read from the state would then only cost another layout pass,
// which `problem_continue` plus `solution_continue` cannot spare.
#let _publish_scope(kind, scope, continued: false, of: none, linked: false) = {
	let is_current = (
		continued and of == none and _scope_source.get() == kind
			and local_equation_scope.get() == scope
	)
	if not is_current { local_equation_scope.update(scope) }
	_scope_source.update(if linked { kind } else { none })
	if not continued {
		part_counter.update(0)
		solution_part_counter.update(0)
	}
}

/// Numbered problem block with local equation numbering.
#let problem(
	body,
	name: none,
	num: none,
	breakable: true,
	continuation: "single",
	continued: false,
	continuing: false,
	ref: none,
	of: none,
) = {
	// Numbered by the figure's own counter; see `create_numbered_environment`.
	let rendered = (
		context {
			let prior_ref = resolve_block_ref("problem", of: of, continued: continued)
			if continued and prior_ref == none {
				panic(
					"problem_continue requires a prior problem marked `continuing: true` or explicit `of:` reference",
				)
			}

			let colors = get_colors(theme_state.get())
			let display_num = if continued {
				prior_ref.at("number")
			} else if num != none {
				num
			} else {
				problem_counter.display()
			}
			let scope_id = if continued {
				prior_ref.at("scope")
			} else if num != none {
				if type(num) == str { num } else { str(num) }
			} else {
				str(problem_counter.get().first())
			}
			let display_name = if name != none { name } else if continued {
				prior_ref.at("name", default: none)
			} else { none }
			let active_ref = if continued {
				prior_ref
			} else if ref != none {
				block_ref(
					"problem",
					name: if ref.at("name", default: none) != none {
						ref.at("name")
					} else {
						display_name
					},
					number: display_num,
					scope: scope_id,
					key: if ref.at("key", default: none) != none { ref.at("key") } else {
						"problem-ref-" + scope_id
					},
				)
			} else if continuing {
				block_ref(
					"problem",
					name: display_name,
					number: display_num,
					scope: scope_id,
					key: "problem-ref-" + scope_id,
				)
			} else {
				none
			}
			_publish_scope(
				"problem", scope_id,
				continued: continued, of: of, linked: active_ref != none,
			)

			[
				#if should_store_ref(active_ref, continued: continued, of: of) {
					store_block_ref(active_ref)
				}
				#environment_box(
					title: "Problem",
					name: display_name,
					number: display_num,
					color: colors.problem,
					fill: colors.example_fill,
					header_mode: "stack",
					continuation: continuation,
					continued: continued,
					continuing: continuing,
					breakable: breakable,
					with_local_equations(
						body,
						scope: scope_id,
						continued: continued,
						offset: equation_offset(active_ref, continued: continued),
						ref_key: if active_ref != none { active_ref.at("key") } else {
							none
						},
					),
				)
			]
		}
	)
	if continued {
		rendered
	} else {
		figure(
			{
				make_block_meta(
					kind: "problem",
					title: "Problem",
					name: name,
					body: body,
					color_key: "problem",
					fill_key: "example_fill",
					variant: "box",
					header_mode: "stack",
					body_style: "roman",
				)
				rendered
				if num != none { problem_counter.update(n => n - 1) }
			},
			kind: "problem",
			supplement: "Problem",
			numbering: if num != none { _ => num } else { "1" },
		)
	}
}

/// Solution block. Appends a filled QED square, unless the solution is blank.
/// `part: auto` titles consecutive solutions (a), (b), ... within a problem;
/// `part: "c"` picks the letter.
/// Renders nothing while solutions are off (see `setup_page(solutions:)`).
#let _solution(
	body,
	name: none,
	part: none,
	breakable: true,
	proven: true,
	qed: true,
	continuation: "single",
	continued: false,
	continuing: false,
	ref: none,
	of: none,
) = context {
	let colors = get_colors(theme_state.get())
	let prior_ref = resolve_block_ref("solution", of: of, continued: continued)
	if continued and prior_ref == none {
		panic(
			"solution_continue requires a prior solution marked `continuing: true` or explicit `of:` reference",
		)
	}
	let scope = if continued { prior_ref.at("scope") } else {
		local_equation_scope.get()
	}
	let part_name = if part == auto {
		numbering("(a)", solution_part_counter.get().first() + 1)
	} else if part != none { "(" + str(part) + ")" }
	if part == auto { solution_part_counter.step() }
	if not continued { part_counter.update(0) }
	let display_name = if part_name != none and name != none {
		(part_name, normalize_block_name(name))
	} else if part_name != none { part_name } else if name != none { name } else if continued {
		prior_ref.at("name", default: none)
	} else { none }
	let fresh_ref_key = if not continued and ref == none and continuing {
		"solution-ref-" + str(counter("solution-ref-serial").get().first() + 1)
	} else {
		none
	}
	if fresh_ref_key != none { counter("solution-ref-serial").step() }

	let active_ref = if continued {
		prior_ref
	} else if ref != none {
		block_ref(
			"solution",
			name: if ref.at("name", default: none) != none { ref.at("name") } else {
				display_name
			},
			scope: scope,
			key: ref.at("key", default: none),
		)
	} else if continuing {
		block_ref("solution", name: display_name, scope: scope, key: fresh_ref_key)
	} else {
		none
	}
	let show_qed = qed and not continuing
	let content = if show_qed { with_qed(body, proven: proven) } else { body }

	[
		#if should_store_ref(active_ref, continued: continued, of: of) {
			store_block_ref(active_ref)
		}
		#environment_box(
			title: "Solution",
			name: display_name,
			color: colors.solution,
			fill: colors.solution_fill,
			variant: "accent-left",
			header_mode: "stack",
			continuation: continuation,
			continued: continued,
			continuing: continuing,
			breakable: breakable,
			with_local_equations(
				content,
				scope: scope,
				continued: continued,
				offset: equation_offset(active_ref, continued: continued),
				ref_key: if active_ref != none { active_ref.at("key") } else { none },
			),
		)
	]
}

#let solution(..args) = context {
	if solutions_state.get() { _solution(..args) }
}

/// Numbered exercise block. Supports automatic, manual `num:`, and section-based numbering.
#let exercise(
	body,
	name: none,
	num: none,
	section: none,
	breakable: true,
	continuation: "single",
	continued: false,
	continuing: false,
	ref: none,
	of: none,
) = {
	if not continued and num == none { exercise_counter.step() }
	// Stepped before it is read, so that a section starts at 1.
	if not continued and section != none {
		counter("exercise_sec_" + str(section)).step()
	}
	context {
		let colors = get_colors(theme_state.get())
		let prior_ref = resolve_block_ref(
			"exercise",
			of: of,
			continued: continued,
		)
		if continued and prior_ref == none {
			panic(
				"exercise_continue requires a prior exercise marked `continuing: true` or explicit `of:` reference",
			)
		}

		if continued {
			let scope_id = prior_ref.at("scope")
			let display_num = prior_ref.at("number")
			let display_name = if name != none { name } else {
				prior_ref.at("name", default: none)
			}
			let active_ref = prior_ref
			_publish_scope("exercise", scope_id, continued: true, of: of, linked: true)

			[
				#if should_store_ref(active_ref, continued: true, of: of) {
					store_block_ref(active_ref)
				}
				#environment_box(
					title: "Exercise",
					name: display_name,
					number: display_num,
					color: colors.exercise,
					fill: colors.exercise_fill,
					header_mode: "stack",
					continuation: continuation,
					continued: true,
					continuing: continuing,
					breakable: breakable,
					with_local_equations(
						body,
						scope: scope_id,
						continued: true,
						offset: equation_offset(active_ref, continued: true),
						ref_key: active_ref.at("key"),
					),
				)
			]
		} else {
			if section != none {
				// Section-based numbering using per-section counter (content-based)
				let sec_counter = counter("exercise_sec_" + str(section))
				let serial = str(sec_counter.get().first())
				let scope_id = str(section) + "." + serial
				let display_num = [#scope_id]
				let active_ref = if ref != none {
					block_ref(
						"exercise",
						name: if ref.at("name", default: none) != none {
							ref.at("name")
						} else { name },
						number: display_num,
						scope: scope_id,
						key: if ref.at("key", default: none) != none {
							ref.at("key")
						} else { "exercise-ref-" + scope_id },
					)
				} else if continuing {
					block_ref(
						"exercise",
						name: name,
						number: display_num,
						scope: scope_id,
						key: "exercise-ref-" + scope_id,
					)
				} else {
					none
				}
				_publish_scope("exercise", scope_id, linked: active_ref != none)

				[
					#if active_ref != none {
						store_block_ref(active_ref)
					}
					#environment_box(
						title: "Exercise",
						name: name,
						number: display_num,
						color: colors.exercise,
						fill: colors.exercise_fill,
						header_mode: "stack",
						continuation: continuation,
						continuing: continuing,
						breakable: breakable,
						with_local_equations(
							body,
							scope: scope_id,
							ref_key: if active_ref != none { active_ref.at("key") } else {
								none
							},
						),
					)
				]
			} else {
				// String-based numbering (manual or auto)
				let display_num = if num != none {
					if type(num) == str { num } else { str(num) }
				} else {
					exercise_counter.display("1")
				}
				let active_ref = if ref != none {
					block_ref(
						"exercise",
						name: if ref.at("name", default: none) != none {
							ref.at("name")
						} else { name },
						number: display_num,
						scope: display_num,
						key: if ref.at("key", default: none) != none {
							ref.at("key")
						} else { "exercise-ref-" + display_num },
					)
				} else if continuing {
					block_ref(
						"exercise",
						name: name,
						number: display_num,
						scope: display_num,
						key: "exercise-ref-" + display_num,
					)
				} else {
					none
				}
				_publish_scope("exercise", display_num, linked: active_ref != none)

				[
					#if active_ref != none {
						store_block_ref(active_ref)
					}
					#environment_box(
						title: "Exercise",
						name: name,
						number: display_num,
						color: colors.exercise,
						fill: colors.exercise_fill,
						header_mode: "stack",
						continuation: continuation,
						continuing: continuing,
						breakable: breakable,
						with_local_equations(
							body,
							scope: display_num,
							ref_key: if active_ref != none { active_ref.at("key") } else {
								none
							},
						),
					)
				]
			}
		}
	}
}

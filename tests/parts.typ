// Run from the package root: typst compile --root . tests/parts.typ
#import "../lib.typ": *
#show: setup_page.with(title: "Parts")

#problem[
	Let $f$ be continuous.
	#parts[
		+ First.
		+ Second.
			+ Nested.
			+ Nested.
		+ Third.
	]
	#hint[Use the *definition*.]
]
#solution(part: auto)[First. #context assert.eq(solution_part_counter.get().first(), 1)]
#solution(part: auto)[Second. #context assert.eq(solution_part_counter.get().first(), 2)]
#solution(part: "c", name: "by contradiction")[Third.]

#problem[
	#part[A part with a display: $ x = 1 $ and more text.]
	#part[Another.]
	#part(num: "e")[Out of order.]
	#part[Goes on. #context assert.eq(part_counter.get().first(), 6)]
]
#solution(part: auto)[Starts over. #context assert.eq(solution_part_counter.get().first(), 1)]
#solution[
	#part[One. #context assert.eq(part_counter.get().first(), 1)]
	#part[Two.]
]

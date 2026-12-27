// Run from the package root: typst compile --root . tests/blank-solutions.typ
#import "../lib.typ": *
#import "../blocks/base.typ": is_blank

#assert(is_blank([]))
#assert(is_blank([

]))
#assert(is_blank([#later[prove it]]))
#assert(is_blank([
	#q[why?]
	#later[prove it]
]))
#assert(not is_blank([a]))
#assert(not is_blank([$x$]))
#assert(not is_blank([#later[prove it] Then it follows.]))
#assert(not is_blank([#table([a])]))

#show: setup_page.with(title: "Blank solutions")
#problem[Blank, no square.]
#solution[]
#problem[Only a note.]
#solution[
	#later[finish]
]
#theorem[T]
#proof[]
#proof[Done.]
#solution[A line that is just long enough to leave no room for the square at its end, so it has to go right.]
#solution[
	A display:
	$ x = 1 $
]

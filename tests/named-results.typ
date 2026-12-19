// Run from the package root: typst compile --root . tests/named-results.typ
// Named blocks keep their name in a metadata record, which named references
// (opt-in) and `results_outline` read.
#import "../lib.typ": *

#show: setup_page.with(title: "Named results", named_refs: true, running_header: false)

#results_outline()

#definition(name: "Subgroup")[A subset closed under the operation and inverses.] <subgroup>
#theorem(name: "Lagrange")[If $H <= G$ then $|H|$ divides $|G|$.] <lagrange>
#lemma[Cosets partition $G$.] <cosets>
#problem(name: "Warm-up")[Show $e$ is unique.] <warmup>

By @lagrange and @cosets, using @subgroup; see @warmup.

#context {
  assert.eq(block_meta(query(<lagrange>).first()).name, "Lagrange")
  assert.eq(block_meta(query(<cosets>).first()).name, none)
  assert.eq(block_meta(query(<warmup>).first()).kind, "problem")
}

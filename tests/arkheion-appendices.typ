// Run from the package root: typst compile --root . tests/arkheion-appendices.typ
// Unnumbered headings and `#heading(..)` calls work in the appendices.
#import "../lib.typ": *

#show: arkheion.with(title: "Appendices", date: datetime(year: 2026, month: 1, day: 2))

= Section

#show: arkheion-appendices

= First <first>
== Part <part>
#heading(level: 1)[Second] <second>
#heading(level: 2)[Part] <second-part>
#front_matter_heading[References]

@first, @part, @second, @second-part.

#context {
  assert.eq(query(<second>).first().supplement, [Appendix])
  assert.eq(query(<second-part>).first().supplement, [Section])
}

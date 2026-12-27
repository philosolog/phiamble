// Mathematical finance helpers.
#import "symbols.typ": op

/// Present, net present and future value operators.
#let PV = op("PV")
#let NPV = op("NPV")
#let FV = op("FV")
/// Discount factor: `disc(r, n)`.
#let disc(rate, periods) = $1/(1 + #rate)^#periods$
/// Present value of 1 paid for `periods` periods: `annuity(r, n)`.
#let annuity(rate, periods) = $1/#rate lr((1 - #disc(rate, periods)))$

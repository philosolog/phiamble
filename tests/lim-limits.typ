// Run from the package root: typst compile --root . tests/lim-limits.typ
// The document setup places `lim` limits underneath, even in inline math.
#import "../lib.typ": *

#show: setup_theme

#context {
  let with-op = measure($lim_(n -> oo) a_n$).height
  let plain = measure($"lim"_(n -> oo) a_n$).height
  assert(with-op > plain, message: "lim limits should sit underneath in inline math")
}
Inline: $lim_(n -> oo) a_n = 0$.

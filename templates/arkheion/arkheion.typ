#import "../../core/state.typ": numbered_block_figures, theme_state
#import "../../style/dates.typ": format_date

#let arkheion(
  title: "",
  abstract: none,
  keywords: (),
  authors: (),
  custom-authors: none,
  date: auto,
  body,
) = {
  // phiamble blocks read their look from theme_state; "academic" is the plain paper style.
  theme_state.update("academic")
  // Set the document's basic properties.
  set document(author: authors.map(a => a.name), title: title)
  set page(
    margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 30mm),
    numbering: "1",
    number-align: center,
  )
  set text(font: "New Computer Modern", lang: "en")
  show math.equation: set text(weight: 400)
  show math.equation: set block(spacing: 0.65em)
  set math.equation(numbering: "(1)")
  set heading(numbering: "1.1")
  // phiamble blocks are figures with string kinds; keep them left-aligned, real figures centered.
  show figure: it => if type(it.kind) == str { set align(left); it } else { it }
  // Figures do not break across pages by default; numbered blocks must.
  show numbered_block_figures: set block(breakable: true)

  // Set run-in subheadings, starting at level 4.
  show heading: it => {
    // H1 and H2
    if it.level == 1 {
      pad(
        bottom: 10pt,
        it
      )
    }
    else if it.level == 2 {
      pad(
        bottom: 8pt,
        it
      )
    }
    else if it.level > 3 {
      text(11pt, weight: "bold", it.body + " ")
    } else {
      it
    }
  }

  line(length: 100%, stroke: 2pt)
  // Title row.
  pad(
    bottom: 4pt,
    top: 4pt,
    align(center)[
      #block(text(weight: 500, 1.75em, title))
      #v(1em, weak: true)
    ]
  )
  line(length: 100%, stroke: 2pt)

  // Author information.
  if custom-authors != none {
    custom-authors
  } else {
    pad(
      top: 0.5em,
      x: 2em,
      grid(
        columns: (1fr,) * calc.min(3, authors.len()),
        gutter: 1em,
        ..authors.map(author => align(center)[
          #if author.keys().contains("orcid") {
            link("http://orcid.org/" + author.orcid)[
              #pad(bottom: -8pt,
                grid(
                  columns: (8pt, auto, 8pt),
                  rows: 10pt,
                  [],
                  [*#author.name*],
                  [
                    #pad(left: 4pt, top: -4pt, image("orcid.svg", width: 8pt))
                  ]
                )
              )
            ]
          } else {
            grid(
              columns: (auto),
              rows: 2pt,
              [*#author.name*],
            )
          }
          #("email", "affiliation").map(k => author.at(k, default: none)).filter(x => x not in (none, "", [])).join(linebreak())
        ]),
      ),
    )
  }

  align(center)[#format_date(if date == auto { datetime.today() } else { date })]

  // Abstract.
  if abstract != none {
    pad(
      x: 3em,
      top: 1em,
      bottom: 0.4em,
      align(center)[
        #heading(
          outlined: false,
          numbering: none,
          text(0.85em, smallcaps[Abstract]),
        )
        #set par(justify: true)
        #set text(hyphenate: false)

        #align(left, abstract)
      ],
    )
  }

  // Keywords
  if keywords.len() > 0 {
      [*_Keywords_* #h(0.3cm)] + keywords.map(str).join(" · ")
  }
  // Main body.
  set par(justify: true)
  set text(hyphenate: false)

  body
}

#let arkheion-appendices(body) = {
  counter(heading).update(0)
  counter("appendices").update(1)

  // Number appendices as "A", "A.1", ... so that outline entries stay aligned
  // with the main sections. The "APPENDIX" label is only added to the heading.
  set heading(
    numbering: "A.1",
    // `#heading(..)` calls carry no `depth` yet when this runs, only a `level`.
    supplement: it => {
      let level = it.at("level", default: auto)
      if level == auto { level = it.at("depth", default: 1) }
      if level == 1 [Appendix] else [Section]
    },
  )
  show heading.where(level: 1): it => pad(
    bottom: 10pt,
    // Unnumbered headings: bibliography, outline, front matter.
    if it.numbering == none { block(it.body) } else {
      block[Appendix #counter(heading).display(it.numbering) #it.body]
    },
  )
  [#pagebreak() #body]
}

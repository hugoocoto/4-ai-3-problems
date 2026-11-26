// Cover and table of contents for the combined book. scripts/build.sh passes
// the papers as JSON: --input papers='[{"title":…,"author":…,"page":…}, …]'.
#let papers = json(bytes(sys.inputs.at("papers", default: "[]")))

#set document(title: "4 AIs, 3 Problems: Runtime Arena Round 6")
#set page(paper: "us-letter", margin: (x: 1in, y: 1.1in))
#set text(font: "TeX Gyre Termes", size: 11pt)

#v(1fr)
#align(center)[
  #text(26pt)[4 AIs, 3 Problems]
  #v(0.4em)
  #text(14pt)[Four AI coding agents in Runtime Arena round 6, \ "Constructive Challenges"]
  #v(1.2em)
  #text(11pt, style: "italic")[A comparative analysis and the agents' own reports]
]
#v(2fr)

#text(13pt, smallcaps[Contents])
#v(0.6em)
#for p in papers [
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.8em,
    [#p.title \ #text(9.5pt, style: "italic", p.author)],
    align(bottom, str(p.page)),
  )
  #v(0.5em)
]
#v(1fr)

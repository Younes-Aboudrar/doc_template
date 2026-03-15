// ============================================================
//  Academic Report Template — Typst 0.12 compatible
//  ENSEM — Génie Électrique · Filière GE-DPI
// ============================================================

// ================================================================
//  CHAPTER-AWARE FIGURE / TABLE COUNTERS
// ================================================================
#let fig-counter   = counter("fig-local")
#let table-counter = counter("table-local")

#let chapter-figure-numbering(it) = context {
  let chap = counter(heading.where(level: 1)).get().first()
  if it.kind == image {
    fig-counter.step()
    let n = fig-counter.get().first()
    set figure(numbering: _ => [#chap.#n])
    it
  } else if it.kind == table {
    table-counter.step()
    let n = table-counter.get().first()
    set figure(numbering: _ => [#chap.#n])
    it
  } else {
    it
  }
}

// ================================================================
//  UTIL: state for current chapter heading
// ================================================================
#let current-chapter = state("chapter", "")

// ──────────────────────────────────────────────────────────────
  //  Table Styling Globale
  // ──────────────────────────────────────────────────────────────
  set table(
    stroke: 0.5pt + luma(200), // Bordures subtiles
    align: center + horizon,
    fill: (col, row) => {
      if row == 0 { rgb("#003366") } // Bleu ENSEM pour l'en-tête
      else if calc.odd(row) { rgb("#f4f7fc") } // Lignes impaires gris/bleu clair
      else { none }
    }
  )
  
  // Appliquer automatiquement le texte blanc en gras sur la première ligne (y: 0)
  show table.cell.where(y: 0): set text(fill: white, weight: "bold")
  
// ================================================================
//  MAIN PROJECT FUNCTION
// ================================================================
#let project(
  title:       "",
  subtitle:    "",
  authors:     (),
  teacher:     "",
  department:  "Génie Électrique",
  major:       "Digitalisation des Processus Industriels (GE-DPI)",
  year:        "2025-2026",
  
  // Nouveaux paramètres pour l'en-tête et l'arrière-plan
  logo-left:   none,
  logo-right:  none,
  header-text: none,
  bg-image:    none,
  
  body,
) = {

  set document(title: title, author: authors.join(", "))

  // ──────────────────────────────────────────────────────────────
  //  Page geometry & running header / footer
  // ──────────────────────────────────────────────────────────────
  set page(
    paper:  "a4",
    margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
    header: context {
      if counter(page).get().first() > 1 {
        box(width: 100%)[
          #align(right)[
            #text(size: 8pt, style: "italic")[
              #smallcaps(current-chapter.get())
            ]
          ]
          #line(length: 100%, stroke: 0.4pt + luma(160))
        ]
      }
    },
    footer: context {
      if counter(page).get().first() > 1 {
        align(center)[
          #text(size: 9pt)[#counter(page).display("1")]
        ]
      }
    },
  )

  // ──────────────────────────────────────────────────────────────
  //  Typography & Headings
  // ──────────────────────────────────────────────────────────────
  set text(font: "New Computer Modern", size: 11pt, lang: "fr")
  set par(justify: true, leading: 0.75em, spacing: 1.2em)
  set heading(numbering: "1.1.1")

  show heading.where(level: 1): it => {
    current-chapter.update(it.body)
    fig-counter.update(0)
    table-counter.update(0)
    context {
      if counter(page).get().first() > 1 { pagebreak(weak: true) }
    }
    v(2.5cm)
    block(width: 100%)[
      #text(size: 22pt, weight: "bold", font: "New Computer Modern")[
        #counter(heading).display("1.") #h(0.4em) #it.body
      ]
      #v(0.4em)
      #line(length: 100%, stroke: 1.5pt + rgb("#003366"))
    ]
    v(1.2em)
  }

  show heading.where(level: 2): it => {
    v(1.2em)
    text(size: 15pt, weight: "bold")[#counter(heading).display("1.1") #h(0.4em) #it.body]
    v(0.6em)
  }

  show heading.where(level: 3): it => {
    v(0.8em)
    text(size: 12.5pt, weight: "semibold")[#counter(heading).display("1.1.1") #h(0.4em) #it.body]
    v(0.4em)
  }

  show figure: chapter-figure-numbering

  set math.equation(numbering: "(1.1)")
  show heading.where(level: 1): it => {
    counter(math.equation).update(0)
    it
  }

  // Native Typst 0.12 Code Blocks
  show raw.where(block: true): it => {
    show raw.line: l => {
      box(width: 1.5em, align(right, text(fill: luma(150), size: 0.85em)[#l.number]))
      h(0.8em)
      l.body
    }
    block(
      fill: rgb("#f5f5f5"), radius: 4pt, inset: (x: 1em, y: 0.8em),
      stroke: 0.5pt + luma(200), width: 100%, it
    )
  }

  // ──────────────────────────────────────────────────────────────
  //  ❶  COVER PAGE (With Background & Logos)
  // ──────────────────────────────────────────────────────────────
  page(
    margin: (top: 1.7cm, bottom: 1.7cm, left: 2cm, right: 2cm),
    header: none,
    footer: none,
    background: [
      // 1. Photo Background
      #if bg-image != none {
        place(image(bg-image, width: 100%, height: 100%, fit: "cover"))
      }
      
      // 2. White opacity overlay (Paper effect)
      #place(rect(width: 100%, height: 100%, fill: rgb(255, 255, 255, 85%)))
      
      // 3. Native Typst Circuit Graphic (Bottom Right)
      #place(bottom + right, dx: -2cm, dy: -3cm)[
        #let trace-color = rgb("#003366").lighten(70%)
        #let pcb-trace(s, m, e) = {
          place(path(stroke: 1.5pt + trace-color, s, m, e))
          place(dx: e.at(0) - 2.5pt, dy: e.at(1) - 2.5pt, circle(radius: 2.5pt, fill: trace-color))
        }
        #pcb-trace((0pt, 0pt), (-40pt, -40pt), (-120pt, -40pt))
        #pcb-trace((20pt, -20pt), (-30pt, -70pt), (-100pt, -70pt))
        #pcb-trace((-20pt, 30pt), (-80pt, 30pt), (-110pt, 0pt))
        #pcb-trace((-50pt, 10pt), (-70pt, -10pt), (-140pt, -10pt))
      ]
      
      // Native Typst Circuit Graphic (Top Left)
      #place(top + left, dx: 2cm, dy: 4cm)[
        #let trace-color = rgb("#003366").lighten(70%)
        #let pcb-trace(s, m, e) = {
          place(path(stroke: 1.5pt + trace-color, s, m, e))
          place(dx: e.at(0) - 2.5pt, dy: e.at(1) - 2.5pt, circle(radius: 2.5pt, fill: trace-color))
        }
        #pcb-trace((0pt, 0pt), (40pt, 40pt), (120pt, 40pt))
        #pcb-trace((-20pt, 20pt), (30pt, 70pt), (100pt, 70pt))
      ]
    ]
  )[

    // — 3-Column Logos & Header Text Row
    #grid(
      columns: (auto, 1fr, auto),
      align:   (left, center + horizon, right),
      
      if logo-left != none { image(logo-left, height: 2.2cm) } else { none },
      
      if header-text != none {
        text(size: 11pt, font: "New Computer Modern", weight: "regular")[#header-text]
      } else { none },
      
      if logo-right != none { image(logo-right, height: 2.2cm) } else { none }
    )

    #v(3cm)

    // — Document Type Label
    #align(center)[
      #text(
        size:     20pt,
        weight:   "bold",
        font:     "New Computer Modern",
        fill:     rgb("#003366"), // ENSEM Blue
        tracking: 4pt,
      )[Compte Rendu]
      
      #v(0.1em)
      #line(length: 60%, stroke: 1.5pt + rgb("#003366"))
    ]

    #v(1.5cm)

    // — Main Title
    #align(center)[
      #text(size: 26pt, weight: "bold", fill: black)[#title]
    ]

    #v(1cm)

    // — Subtitle
    #if subtitle != "" {
      align(center)[
        #text(size: 16pt, style: "italic", fill: luma(80))[#subtitle]
      ]
    }

    #v(2cm)

    // — Authors & Teacher
    #align(center)[
      #text(size: 14pt, weight: "bold")[Réalisé par :] \
      #v(0.5em)
      #text(size: 14pt)[#authors.join("\n")] \
      
      #v(1.5cm)
      
      #text(size: 14pt, weight: "bold")[Enseignant :] \
      #v(0.5em)
      #text(size: 14pt)[#teacher]
    ]

    #v(1fr) // Push to bottom

    // — Bottom Academic Metadata
    #align(center)[
      #line(length: 100%, stroke: 1pt + rgb("#003366"))
      #v(0.8em)
      #text(size: 12pt)[
        *Département :* #department \
        #v(0.4em)
        *Filière :* #major \
        #v(0.4em)
        *Année Universitaire* #year
      ]
    ]
  ]

  // ──────────────────────────────────────────────────────────────
  //  ❷  TABLE OF CONTENTS
  // ──────────────────────────────────────────────────────────────
  {
    set page(header: none, footer: none)
    counter(page).update(1)

    v(1.5cm)
    align(center)[
      #text(size: 18pt, weight: "bold")[Table des matières]
    ]
    v(1em)

    set outline.entry(fill: repeat[. ])
    outline(title: none, indent: auto, depth: 3)
    pagebreak()
  }

  // ──────────────────────────────────────────────────────────────
  //  ❸  BODY
  // ──────────────────────────────────────────────────────────────
  counter(page).update(1)
  body
}
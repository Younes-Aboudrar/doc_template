// ============================================================
//  Academic Presentation Template — Touying (Beamer-style)
//  ENSEM — Génie Électrique · Filière GE-DPI
// ============================================================

#import "@preview/touying:0.6.1": *
#import "@preview/codelst:2.0.2": sourcecode

// ================================================================
//  COLOR PALETTE
// ================================================================
#let primary   = rgb("#003366")   // deep navy
#let secondary = rgb("#0066cc")   // bright blue
#let accent    = rgb("#e6710a")   // orange accent
#let bg-light  = rgb("#f4f7fc")   // slide background
#let success   = rgb("#1a7a4a")   // green for Bilan
#let warning   = rgb("#c0392b")   // red for Chiffre Clé
#let neutral   = rgb("#2c3e50")   // dark slate for Note

// ================================================================
//  CALLOUT BLOCK HELPERS
// ================================================================

/// Generic callout (colored top border + tinted background)
#let callout(color: primary, icon: none, title: none, body) = {
  block(
    width:   100%,
    radius:  5pt,
    stroke:  (top: 3pt + color),
    fill:    color.lighten(92%),
    inset:   (x: 1em, y: 0.85em),
  )[
    #if title != none {
      text(weight: "bold", size: 10pt, fill: color)[
        #if icon != none [#icon #h(0.3em)]
        #title
      ]
      v(0.35em)
    }
    #text(size: 9.5pt)[#body]
  ]
}

/// Chiffre Clé — highlighted key figure block
#let chiffre-cle(title: "Chiffre Clé", body) = {
  callout(color: warning, icon: "📌", title: title, body)
}

/// Note — informational note block
#let note(title: "Note", body) = {
  callout(color: secondary, icon: "ℹ", title: title, body)
}

/// Bilan — summary / conclusion block
#let bilan(title: "Bilan", body) = {
  callout(color: success, icon: "✔", title: title, body)
}

// ================================================================
//  TWO-COLUMN HELPER: text left, image right
// ================================================================
#let two-col(text-content, image-content) = {
  grid(
    columns:       (1fr, 1fr),
    column-gutter: 1.5em,
    align:         (left + top, center + top),
    block(text-content),
    block(image-content),
  )
}

// ================================================================
//  SLIDE-LEVEL CODE BLOCK (thin wrapper for codelst inside slides)
// ================================================================
#let slide-code(lang: "python", body) = {
  sourcecode(
    lang:  lang,
    gutter: true,
    frame: box.with(
      fill:   luma(30),
      radius: 5pt,
      inset:  (x: 0.9em, y: 0.7em),
      width:  100%,
    ),
  )[#text(fill: luma(230), size: 8pt)[#body]]
}

// ================================================================
//  THEME — custom Beamer-style theme built on Touying
// ================================================================
#let ensem-theme(
  aspect-ratio: "16-9",
  // configurable metadata injected by `setup`
  doc-title:    "Titre de la présentation",
  doc-short:    "GE-DPI",
  body,
) = {
  set text(font: "New Computer Modern", size: 20pt, lang: "fr")
  set page(paper: "presentation-" + aspect-ratio)

  // ── Touying initialisation ──────────────────────────────────
  show: touying-slides.with(
    slide-fn: slide,
    new-section-slide-fn: section => {
      // Automatic divider slide when a new section begins
      touying-slide(
        repeat:  1,
        setting: body => {
          set page(fill: primary)
          body
        },
        {
          align(center + horizon)[
            #text(fill: white, size: 28pt, weight: "bold")[#section]
          ]
        },
      )
    },
  )

  // ── Slide page rule ─────────────────────────────────────────
  set page(
    fill: bg-light,
    margin: (top: 2.6cm, bottom: 1.6cm, left: 0.9cm, right: 0.9cm),

    // HEADER — section title
    header: context {
      let sections = query(selector(<touying:new-section>).before(here()))
      let sec = if sections.len() > 0 { sections.last().value } else { "" }
      box(
        width:  100%,
        fill:   primary,
        inset:  (x: 0.9cm, y: 0.45cm),
      )[
        #text(fill: white, size: 11pt, weight: "bold")[
          #smallcaps(sec)
        ]
      ]
    },

    // FOOTER — three-column
    footer: context {
      let pp = counter(page).at(here()).first()
      let tp = counter(page).final(here()).first()
      set text(size: 8pt, fill: white)
      box(
        width:  100%,
        fill:   primary,
        inset:  (x: 0.9cm, y: 0.4cm),
      )[
        #grid(
          columns: (1fr, auto, 1fr),
          align:   (left, center, right),
          text[#doc-short],
          text[#doc-title],
          text[#pp / #tp],
        )
      ]
    },
  )

  body
}

// ================================================================
//  SETUP — main entry point (mirrors Beamer \usetheme + metadata)
// ================================================================
#let setup(
  title:       "Titre de la Présentation",
  short-title: "GE-DPI",
  authors:     (),
  institution: "ENSEM — Génie Électrique\nFilière Digitalisation des Processus Industriels",
  date:        datetime.today().display("[day] [month repr:long] [year]"),
  body,
) = {
  show: ensem-theme.with(
    doc-title: title,
    doc-short: short-title,
  )

  // ── TITLE SLIDE ──────────────────────────────────────────────
  touying-slide(
    repeat:  1,
    setting: body => {
      set page(
        fill:   none,
        margin: (x: 0pt, y: 0pt),
        header: none,
        footer: none,
      )
      body
    },
    {
      // Full-bleed background
      place(dx: 0pt, dy: 0pt)[
        #block(width: 100%, height: 100%, fill: primary)
      ]
      // Decorative accent bar
      place(dx: 0pt, dy: 62%)[
        #block(width: 100%, height: 3pt, fill: accent)
      ]

      align(center + horizon)[
        #v(0.5cm)
        // Title
        #text(size: 30pt, weight: "bold", fill: white)[#title]
        #v(0.5em)
        // Subtitle line (accent)
        #block(width: 12cm, height: 2pt, fill: accent)
        #v(1em)
        // Authors
        #text(size: 15pt, fill: luma(210))[
          #authors.join(" · ")
        ]
        #v(0.6em)
        // Institution
        #text(size: 11pt, fill: luma(180))[
          #institution.split("\n").join(linebreak())
        ]
        #v(0.6em)
        // Date
        #text(size: 10pt, fill: luma(160))[#date]
      ]
    },
  )

  body
}

// ================================================================
//  SLIDE WRAPPER — thin alias for cleaner usage
// ================================================================
#let slide = slide   // re-export touying's slide


// ================================================================
//  USAGE EXAMPLE — remove or comment out in production
// ================================================================
#show: setup.with(
  title:       "Titre de la Présentation Académique",
  short-title: "Mon Projet",
  authors:     ("Étudiant A", "Étudiant B"),
  institution: "ENSEM — Génie Électrique\nFilière Digitalisation des Processus Industriels",
  date:        "Mars 2026",
)

// ── Section 1 ──────────────────────────────────────────────────
#new-section-slide("Introduction")

#slide(title: "Contexte & Motivation")[
  - Premier point important avec *mise en valeur*
  - Deuxième point structurant
    - Sous-point avec indentation
    - Second sous-point
  - Troisième élément de la liste

  #v(0.5em)
  #note(title: "Note")[
    Cette présentation utilise le moteur Touying (v0.6) avec thème personnalisé ENSEM.
  ]
]

#slide(title: "Chiffres Clés")[
  #chiffre-cle(title: "Taux d'efficacité")[
    *94,7 %* d'efficacité mesurée sur le banc de test en conditions réelles.
  ]
  #v(0.5em)
  #bilan(title: "Bilan intermédiaire")[
    Les objectifs de performance fixés sont atteints à l'issue de la phase 1.
  ]
]

// ── Section 2 ──────────────────────────────────────────────────
#new-section-slide("Méthodologie")

#slide(title: "Architecture du Système")[
  #two-col(
    [
      === Composants principaux
      - Capteur de température PT100
      - Module DAQ NI-6009
      - Contrôleur PID numérique
      - Interface superviseur (Python)
    ],
    rect(
      width:  100%,
      height: 8cm,
      fill:   luma(220),
      radius: 6pt,
      stroke: 0.6pt + luma(160),
    )[
      #align(center + horizon)[
        #text(size: 9pt, fill: luma(100))[Schéma du système]
      ]
    ],
  )
]

#slide(title: "Implémentation — Extrait de Code")[
  #slide-code(lang: "python")[
```python
class PIDController:
    def __init__(self, Kp: float, Ki: float, Kd: float):
        self.Kp, self.Ki, self.Kd = Kp, Ki, Kd
        self._integral = 0.0
        self._prev_error = 0.0

    def compute(self, setpoint: float, measured: float, dt: float) -> float:
        error = setpoint - measured
        self._integral += error * dt
        derivative = (error - self._prev_error) / dt
        self._prev_error = error
        return self.Kp*error + self.Ki*self._integral + self.Kd*derivative
```
  ]
]

// ── Section 3 ──────────────────────────────────────────────────
#new-section-slide("Résultats & Conclusion")

#slide(title: "Résultats Expérimentaux")[
  - Erreur quadratique moyenne : *0,32 °C*
  - Temps de réponse à 95 % : *4,1 s*
  - Dépassement maximal : *2,8 %*

  #v(0.5em)
  #bilan[
    Les performances du contrôleur PID numérique satisfont aux spécifications initiales et surpassent la référence analogique de *14 %*.
  ]
]

#slide(title: "Conclusion & Perspectives")[
  === Contributions
  - Conception d'un régulateur numérique adaptatif
  - Protocole de validation expérimental reproductible

  === Perspectives
  - Extension au contrôle multi-variable (MIMO)
  - Intégration dans une architecture IoT industrielle

  #v(0.8em)
  #align(center)[
    #text(size: 14pt, fill: primary, weight: "bold")[
      Merci pour votre attention.
    ]
    #linebreak()
    #text(size: 10pt, fill: luma(80))[Questions & Discussions]
  ]
]

#import "@local/kthesis-custom:0.1.0": kth-thesis, setup-appendices
#set text(lang: "gbr")

#show heading: set text(font: "Arial")

#import "@preview/wordometer:0.1.5": word-count, total-words
#show: word-count

// The template is extensible and plays well with other dependencies;
// For example, a table of acronyms can be generated using glossarium
#import "@preview/glossarium:0.5.10": (
  make-glossary, print-glossary, register-glossary,
)
#import "./acronyms.typ": acronyms
#show: make-glossary
#register-glossary(acronyms)

// Configure formatting options before invoking the template;
// For example, uncomment below to set another font (except for covers)
// #set text(font: "New Computer Modern")

//#image("omslag1.svg")
//#image("omslag2.svg")
//#image("omslag3.svg")

// --------------------------------------------------------------------- //
// ---------- MAIN THESIS TEMPLATE ENTRYPOINT & CONFIGURATION ---------- //
// --------------------------------------------------------------------- //
#show: kth-thesis.with(
  // Primary document language; either "en" or "sv"
  primary-lang: "en",
  // Language-specific title, subtitle, abstract, and keywords.
  // Grouped by language, with only values for "en" and "sv" being mandatory.
  // Localized abstract/keywords headings may be omitted only for "en" and "sv".
  // Field "alpha-3" is the language's ISO 639-3 code, for non-"en"/"sv" langs.
  // If desired, any "subtitle" field may be set to none (to omit it entirely).
  localized-info: (
    en: (
      title: "Combining Q-learning and Genetic Algorithms",
      subtitle: "An analysis of the efficiency of hybrid approaches in grid-maze solving",
      abstract: include "./content/abstract-1-en.typ",
      keywords: ("AI", "Machine Learning", "Reinforcement learning", "Genetic Algorithms"),
    ),
    sv: (
      title: "Att kombinera Q-inlärning och Genetiska Algoritmer",
      subtitle: "En analys av effektiviteten av att använda kombinerade metoder för att lösa rutnätslabyrinter",
      abstract: include "./content/abstract-2-sv.typ",
      keywords: ("AI", "Maskininlärning", "Förstärkningsinlärning", "Genetiska Algoritmer"),
    ),
  ),
  // Ordered author information; only first and last names fields are mandatory
  authors: (
    (
      first-name: "Casimir",
      last-names: "Bähr",
      email: "casimirb@kth.se",
      user-id: "casimirb",
      school: "School of Electrical Engineering and Computer Science",
    ),
    (
      first-name: "Alexander",
      last-names: "Lorentzson",
      email: "alexan@kth.se",
      user-id: "alexan",
      school: "School of Electrical Engineering and Computer Science",
    ),
  ),
  // Ordered supervisor information; "external-org" replaces userid/school/dept
  supervisors: (
    (
      first-name: "Johan",
      last-names: "Jansson",
      email: "johan.jansson.kth@gmail.com",
      department: "Digimat",
    ),
  ),
  // Thesis examiner; must be internal to the school so all fields are mandatory
  examiner: (
    first-name: "Pawel",
    last-names: "Herman",
    email: "paherman@kth.se",
    user-id: "paherman",
    school: "School of Electrical Engineering and Computer Science",
    department: "Department of Computer Science",
  ),
  // Degree project course within which the thesis is being conducted.
  // All fields are mandatory; credits are the course's ECTS credits (hp).
  course: (
    code: "DA150X",
    credits: 15,
  ),
  // Degree as part of which the thesis is conducted; all fields are mandatory.
  // Subject area is main field of study as listed in the second dropdown here:
  // https://www.kth.se/en/student/studier/examen/examensregler-1.5685
  // Kind is the degree title conferred as listed in the third dropdown above.
  // Cycle is either 1 (Bachelor's) or 2 (Master's), per Bologna.
  degree: (
    code: "CDATE",
    name: "Bachelor's",
    subject-area: "Computer Science and Engineering",
    kind: "Bachelor's",
    cycle: 1,
  ),
  // National subject category codes; mandatory for DiVA classification.
  // One or more 3-to-5 digit codes, with preference for 5-digit codes, from:
  // https://www.scb.se/dokumentation/klassifikationer-och-standarder/standard-for-svensk-indelning-av-forskningsamnen/
  // ^ (select from that page the most recent PDF)
  national-subject-categories: ("10210",),
  // School that the thesis is part of (abbreviation)
  school: "EECS",
  // TRITA number assigned to thesis after final examiner approval
  trita-number: "2026:0000",
  // Host company collaborating for this thesis; may be none
  host-company: none,
  // Host organization collaborating for this thesis; may be none
  host-org: none,
  // Names of opponents for this thesis; may be none until they're assigned
  opponents:  
    ("Mary Ignatia",),
  // Thesis presentation details; may be none until it's scheduled and set.
  // Either "online" or "location" fields may be none, but not both.
  presentation: (
    language: "en",
    slot: datetime(
      year: 2026,
      month: 5,
      day: 18,
      hour: 11,
      minute: 30,
      second: 0,
    ),
    location: (
      room: "D4448",
      address: "Lindstedtsvägen",
      city: "Stockholm",
    ),
  ),
  // Acknowledgements body
  acknowledgements: include "content/acknowledgements.typ",
  // Additional front-matter sections, each with keys "heading" and "body"
  extra-preambles: (
    (
      heading: "Acronyms and Abbreviations", 
      body: print-glossary(
        acronyms,
        shorthands: ("plural", "capitalize", "capitalize-plural", "short", "long"),
        disable-back-references: true,
      )
    ),
  ),
  // Document date; hardcode for determinism/reproducibility
  doc-date: datetime.today(),
  // Document city (where it's being signed/authored/submitted)
  doc-city: "Stockholm",
  // Extra keywords, embedded in document metadata but not listed in text
  doc-extra-keywords: ("bachelor thesis",),
  // Whether to include trailing "For DiVA" metadata structure section
  with-for-diva: false,
  // Miscellaneous settings affecting the document's appearance
  style: (
    // Whether the proprietary Arial font should be used in Sans-Serif contexts.
    // While this is the font prescribed by the official KTH covers, it is often
    // preferable to use an open, metric-compatible alternative. If this is set
    // to `false`, Liberation Sans will be used instead of Arial. Otherwise, if
    // this is set to `true`, Typst will issue a warning if Arial is not found
    // on the system at compile-time.
    // Graceful font fallback is not possible until issue typst#6010 is fixed.
    use-arial: false,
    // Whether front matter, headings, and headings should use a Sans-Serif font
    more-sans-serif: false,
  ),
)

// Tip: when tagging elements, scope labels like <intro:goals:example>

#outline()

#include "./content/ch01-introduction.typ"
#include "./content/ch02-background.typ"
#include "./content/ch03-method.typ"
//#include "./content/ch04-implementation.typ"
#include "./content/ch05-results.typ"
#include "./content/ch06-discussion.typ"
#include "./content/ch07-conclusion.typ"

#bibliography("references.yaml", title: "References", full: true, style: "ieee-with-doi.csl")

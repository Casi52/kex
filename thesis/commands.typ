#set text(lang: "gbr")
#import "acronyms.typ": acronyms
#import "@preview/glossarium:0.5.10": gls-long, gls-longplural, gls-short, gls-plural

#let long(key) = [
  #gls-long(key) (#gls-short(key))
]

#let longp(key) = [
  #gls-longplural(key) (#gls-plural(key))
]
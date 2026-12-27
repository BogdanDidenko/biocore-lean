# Submission files (Royal Society Open Science)

- `manuscript.tex`, `manuscript.pdf`: the manuscript in the journal's class `rsos.cls`. Generated from
  `../manuscript_biocore.md` by `../build_tex.py`; edit the markdown file and run the script again.
- `figures/`: the five figures as vector PDF (used by the manuscript; their text can be selected) and as PNG (400 dpi).
- `rsos.cls`, `RS.bst` and the logo files: the journal's LaTeX class, copied from the public repository
  rstudio/rticles (commit b4aafcd).
- `soul.sty`: a small stand-in for the package `soul`, which the class loads; it is here only because the
  package was not installed where the PDF was compiled. Delete it where `soul` is installed.

Before submission: resolve the markers `[TO DO: ...]` (they are printed in bold in the PDF).

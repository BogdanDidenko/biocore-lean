"""Write a plain preprint version (standard article class, no journal branding) of the manuscript.

Reads submission/manuscript.tex, written by build_tex.py, and writes preprint/preprint.tex beside a copy of the figures.
"""
import pathlib
import re
import shutil

HERE = pathlib.Path(__file__).resolve().parent
src = (HERE / "submission" / "manuscript.tex").read_text(encoding="utf-8")
out = HERE / "preprint"
(out / "figures").mkdir(parents=True, exist_ok=True)
for f in (HERE / "figures").glob("*.pdf"):
    shutil.copy(f, out / "figures" / f.name)


def grab(name):
    m = re.search(r"\\" + name + r"\{((?:[^{}]|\{[^{}]*\})*)\}", src)
    return m.group(1) if m else ""


title, author, address, keywords = grab("title"), grab("author"), grab("address"), grab("keywords")
email = re.search(r"e-mail: ([^}\s]+)", grab("corres")).group(1)
abstract = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", src, re.S).group(1).strip()
body = src[src.index("\\maketitle") + len("\\maketitle"):]

# the journal's statement macros become plain paragraphs
for macro, head in [("ethics", "Ethics"), ("dataccess", "Data accessibility"), ("aucontribute", "Author's contributions"),
                    ("competing", "Competing interests"), ("funding", "Funding"), ("ack", "Acknowledgements")]:
    body = re.sub(r"\\" + macro + r"\{", lambda m, h=head: "\\paragraph{" + h + ".} {", body, count=1)
body = re.sub(r"\{\\vskip5\.5pt\\noindent \\textcolor\{jobcolor\}\{\\fontsize\{9\}\{11\}\\selectfont Declaration of AI use\.\}\\fontsize\{8\}\{11\}\\selectfont",
              lambda m: "\\\\paragraph{Declaration of AI use.} {".replace("\\\\", "\\"), body, count=1)
assert "jobcolor" not in body, "the AI-use paragraph was not converted"

pre = r"""\documentclass[11pt,letterpaper]{article}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage[margin=2.5cm]{geometry}
\usepackage{graphicx}
\usepackage{longtable,booktabs,array}
\usepackage{calc}
\usepackage{alltt}
\usepackage{amssymb}
\usepackage{caption}
\usepackage{etoolbox}
\usepackage{xcolor}
\usepackage[colorlinks=true,allcolors=blue]{hyperref}
\AtBeginEnvironment{longtable}{\footnotesize\setlength{\tabcolsep}{3pt}}
\providecommand{\tightlist}{\setlength{\itemsep}{0pt}\setlength{\parskip}{0pt}}
\providecommand{\passthrough}[1]{#1}
\providecommand{\pandocbounded}[1]{#1}
\setlength{\LTleft}{0pt}
\setlength{\LTright}{0pt}
\setlength{\LTcapwidth}{\linewidth}
\setlength{\parskip}{0.4em}
\begin{document}
\title{TITLE}
\author{AUTHOR\\[4pt] {\normalsize ADDRESS}\\ {\normalsize \texttt{EMAIL}}}
\date{{\normalsize Preprint. This version has not been peer reviewed.}}
\maketitle
\begin{abstract}
ABSTRACT
\end{abstract}
\noindent\textbf{Keywords:} KEYWORDS
"""
pre = pre.replace("TITLE", title).replace("AUTHOR", author).replace("ADDRESS", address).replace("EMAIL", email)
pre = pre.replace("ABSTRACT", abstract).replace("KEYWORDS", keywords)
(out / "preprint.tex").write_text(pre + body, encoding="utf-8")
print("written", out / "preprint.tex")

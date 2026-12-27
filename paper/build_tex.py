#!/usr/bin/env python3
"""Convert paper/manuscript_biocore.md to LaTeX in the Royal Society Open Science class (rsos.cls).

Usage: python3 build_tex.py   (run inside the folder paper/; writes submission/manuscript.tex)
The markdown file stays the source of the text; this script only changes its form.
"""
import pathlib
import re
import shutil
import subprocess

HERE = pathlib.Path(__file__).resolve().parent
SRC = HERE / "manuscript_biocore.md"
OUT = HERE / "submission"

UNI = {
    "−": r"$-$", "Δ": r"$\Delta$", "μ": r"$\mu$", "→": r"$\rightarrow$", "±": r"$\pm$", "≤": r"$\leq$", "≥": r"$\geq$",
    "×": r"$\times$", "′": r"$'$", "°": r"$^{\circ}$", "₂": r"$_{2}$", "₃": r"$_{3}$", "₄": r"$_{4}$", "⁺": r"$^{+}$",
    "⁻": r"$^{-}$", "⁴": r"$^{4}$", "⁷": r"$^{7}$", "⁸": r"$^{8}$", "²": r"$^{2}$", "³": r"$^{3}$", "¬": r"$\neg$",
    "∧": r"$\wedge$", "∀": r"$\forall$", "ℤ": r"$\mathbb{Z}$", "ℝ": r"$\mathbb{R}$", "ᵥ": r"$_{v}$", "⬝": r"$\cdot$",
    "ᵀ": r"$^{T}$", "∑": r"$\sum$", "≠": r"$\neq$", "∃": r"$\exists$", "↔": r"$\leftrightarrow$", "·": r"$\cdot$",
    "≈": r"$\approx$", "∞": r"$\infty$", "ℕ": r"$\mathbb{N}$", "⟨": r"$\langle$", "⟩": r"$\rangle$", "⁶": r"$^{6}$",
    "₁": r"$_{1}$", "₀": r"$_{0}$", "⁵": r"$^{5}$", "⁹": r"$^{9}$", "¹": r"$^{1}$", "⁰": r"$^{0}$", "₅": r"$_{5}$", "₆": r"$_{6}$",
}


SUP = {"⁺": "+", "⁻": "-", "⁰": "0", "¹": "1", "²": "2", "³": "3", "⁴": "4", "⁵": "5", "⁶": "6", "⁷": "7", "⁸": "8", "⁹": "9"}
SUB = {"₀": "0", "₁": "1", "₂": "2", "₃": "3", "₄": "4", "₅": "5", "₆": "6"}


def uni(s):
    s = re.sub("[" + "".join(SUP) + "]+", lambda m: "$^{" + "".join(SUP[c] for c in m.group(0)) + "}$", s)
    s = re.sub("[" + "".join(SUB) + "]+", lambda m: "$_{" + "".join(SUB[c] for c in m.group(0)) + "}$", s)
    for k, v in UNI.items():
        s = s.replace(k, v)
    return re.sub(r"\$\$", "", s)  # merge neighbouring maths


def esc(s):
    """Escape plain text for LaTeX (used for the title block and statements)."""
    s = s.replace("\\", r"\textbackslash{}")
    for a, b in (("&", r"\&"), ("%", r"\%"), ("#", r"\#"), ("_", r"\_"), ("{", r"\{"), ("}", r"\}")):
        s = s.replace(a, b)
    return s


def pandoc(md):
    r = subprocess.run(["pandoc", "-f", "markdown+pipe_tables+tex_math_dollars-auto_identifiers", "-t", "latex", "--wrap=none"],
                       input=md, capture_output=True, text=True, check=True)
    return r.stdout


def inline(md):
    """One paragraph of markdown to LaTeX."""
    return pandoc(md).strip()


def widen_tables(md):
    """Give pipe tables column widths in proportion to their content (pandoc reads them from the dashes)."""
    lines = md.split("\n")
    out = []
    i = 0
    while i < len(lines):
        if lines[i].startswith("|") and i + 1 < len(lines) and re.match(r"^\|[\s:\-|]+\|\s*$", lines[i + 1]):
            j = i
            block = []
            while j < len(lines) and lines[j].startswith("|"):
                block.append(lines[j])
                j += 1
            rows = [[c.strip() for c in b.strip().strip("|").split("|")] for k, b in enumerate(block) if k != 1]
            ncol = len(rows[0])
            width = [min(max(len(r[c]) if c < len(r) else 0 for r in rows), 70) for c in range(ncol)]
            width = [max(w, 8) for w in width]

            # no column may be narrower than its longest unbreakable word (about 88 characters fit across the page)
            def longest(cell):
                plain = re.sub(r"</?su[bp]>|\*", "", cell)
                parts = []
                for tok in plain.split():
                    if tok.startswith("`") or tok.endswith("`") or "`" in tok:
                        parts += re.split(r"[_.]", tok.replace("`", ""))  # code breaks at _ and .
                    else:
                        parts += re.split(r"(?<=[-/–])", tok)
                return max((len(x) for x in parts), default=0)

            need = [max(longest(r[c]) if c < len(r) else 0 for r in rows) for c in range(ncol)]
            for _ in range(4):
                total = sum(width)
                width = [max(w, int(n * total / 70) + 2) for w, n in zip(width, need)]
            block[1] = "|" + "|".join("-" * w for w in width) + "|"
            out += block
            i = j
        else:
            out.append(lines[i])
            i += 1
    return "\n".join(out)


def main():
    text = SRC.read_text(encoding="utf-8")
    text = re.sub(r"<sub>(.*?)</sub>", r"~\1~", text)
    text = re.sub(r"<sup>(.*?)</sup>", r"^\1^", text)
    title = re.search(r"^# (.+)$", text, re.M).group(1).strip()
    author = re.search(r"^\*\*Author\.\*\*\s*(.+)$", text, re.M).group(1).strip()
    affil = re.search(r"^\*\*Affiliation\.\*\*\s*(.+)$", text, re.M).group(1).strip()
    corr = re.search(r"^\*\*Corresponding author\.\*\*\s*(.+)$", text, re.M).group(1).strip()
    abstract = re.search(r"^## Abstract\s*\n(.*?)\n\*\*Keywords", text, re.S | re.M).group(1).strip()
    keywords = re.search(r"^\*\*Keywords:\*\*\s*(.+)$", text, re.M).group(1).strip()
    body = text[text.index("\n## 1."):]
    refs_md = body[body.index("\n## References"):]
    body = body[:body.index("\n## References")]
    stm = ""
    m = re.search(r"\n## \d+\. Statements\s*\n", body)
    if m:
        stm = body[m.end():]
        body = body[:m.start()]

    # headings: remove typed numbers, keep labels for cross-references
    labels = {}

    def head(mm):
        hashes, num, name = mm.group(1), mm.group(2).rstrip("."), mm.group(3)
        labels[num] = True
        level = {2: "section", 3: "subsection", 4: "subsubsection"}[len(hashes)]
        return f"\n\\{level}{{{name}}}\\label{{sec:{num}}}\n"

    body = re.sub(r"\n(#{2,4}) (\d+(?:\.\d+)*\.?) (.+)", head, body)

    # appendices: "## Appendix A. Name"; the first one switches LaTeX to appendix numbering
    seen = []

    def app(mm):
        first = "" if seen else "\n\\appendix\n"
        seen.append(mm.group(1))
        return f"\n{first}\\section{{{mm.group(2)}}}\\label{{app:{mm.group(1)}}}\n"

    body = re.sub(r"\n## Appendix ([A-Z])\. (.+)", app, body)

    # figures: image line followed by a caption paragraph
    def fig(mm):
        path, cap = mm.group(1), mm.group(2).strip()
        if (HERE / path).with_suffix(".pdf").exists():  # vector copy: text in the figure can be selected
            path = path[: path.rfind(".")] + ".pdf"
        cap = re.sub(r"^\*\*Figure \d+\.\*\*\s*", "", cap)
        return f"\n\nFIGUREBLOCK{{{path}}}{{{cap}}}\n\n"

    body = re.sub(r"\n!\[[^\]]*\]\(([^)]+)\)\s*\n\s*\n(\*\*Figure \d+\.\*\*[^\n]+)\n", fig, body)

    # tables: caption paragraph before a pipe table becomes a pandoc caption after it
    def tab(mm):
        cap = re.sub(r"^\*\*Table \d+\.\*\*\s*", "", mm.group(1).strip())
        return "\n\n" + mm.group(2).rstrip() + "\n\n: " + cap + "\n\n"

    body = re.sub(r"\n(\*\*Table \d+\.\*\*[^\n]+)\n\s*\n((?:\|[^\n]*\n)+)", tab, body)
    body = widen_tables(body)

    # listing: caption paragraph before a fenced block
    listings = []

    def lst(mm):
        cap = re.sub(r"^\*\*Listing \d+\.\*\*\s*", "", mm.group(1).strip())
        listings.append((cap, mm.group(2)))
        return f"\n\nLISTINGBLOCK{len(listings) - 1}\n\n"

    body = re.sub(r"\n(\*\*Listing \d+\.\*\*[^\n]+)\n\s*\n```[a-z]*\n(.*?)\n```\n", lst, body, flags=re.S)

    tex = pandoc(body)
    tex = uni(tex)

    def figtex(mm):
        cap = uni(inline(mm.group(2)))
        return ("\\begin{figure}[!ht]\n\\centering\n\\includegraphics[width=\\textwidth]{" + mm.group(1) + "}\n\\caption{" + cap + "}\n\\end{figure}")

    tex = re.sub(r"FIGUREBLOCK\\\{(.*?)\\\}\\\{(.*?)\\\}(?=\n|$)", lambda mm: figtex(re.match(r"(.*)", mm.group(0)) and mm), tex, flags=re.S) if False else tex
    # pandoc escapes the braces of the placeholders; undo and build the figure environments
    for mm in list(re.finditer(r"FIGUREBLOCK\\\{([^}]*?)\\\}\\\{(.*?)\\\}\n", tex, flags=re.S)):
        pass
    figs = re.findall(r"\n\nFIGUREBLOCK\{([^}]*)\}\{([^\n]*)\}\n\n", "\n\n" + body + "\n\n")
    for path, cap in figs:
        captex = uni(inline(cap))
        block = ("\\begin{figure}[!ht]\n\\centering\n\\includegraphics[width=\\textwidth]{" + path + "}\n\\caption{" + captex + "}\n\\end{figure}")
        # locate the placeholder paragraph in the pandoc output by its path
        pat = re.compile(r"FIGUREBLOCK\\\{" + re.escape(path.replace("_", r"\_")) + r"\\\}.*?(?=\n\n|\Z)", re.S)
        tex, n = pat.subn(lambda _m, b=block: b, tex, count=1)
        assert n == 1, ("figure placeholder not found", path)
    for k, (cap, code) in enumerate(listings):
        wrapped = []
        for ln in code.split("\n"):
            ind = len(ln) - len(ln.lstrip())
            while len(ln) > 84:
                cut = max(ln.rfind(", ", 0, 84), ln.rfind("; ", 0, 84), ln.rfind(" ", 40, 84))
                if cut <= 0:
                    break
                wrapped.append(ln[:cut + 1].rstrip())
                ln = " " * (ind + 4) + ln[cut + 1:].lstrip()
            wrapped.append(ln)
        code = "\n".join(wrapped)
        code = code.replace("\\", "\\textbackslash{}").replace("{", "\\{").replace("}", "\\}")
        code = re.sub(r"\$([^$]+)\$", r"\\(\1\\)", uni(code))
        block = ("\\begin{figure}[!ht]\n{\\scriptsize\\begin{alltt}\n" + code + "\n\\end{alltt}}\n\\caption*{\\textbf{Listing " + str(k + 1) + ".} " + uni(inline(cap)) + "}\n\\end{figure}")
        assert f"LISTINGBLOCK{k}" in tex
        tex = tex.replace(f"LISTINGBLOCK{k}", block)

    # cross-references to sections
    def secref(mm):
        num = mm.group(2)
        return f"{mm.group(1)}~\\ref{{sec:{num}}}" if num in labels else mm.group(0)

    tex = re.sub(r"\b([Ss]ections?)\s+(\d+(?:\.\d+)+|\d+)(?![\d.]*\d)", secref, tex)
    tex = re.sub(r"\\texttt\{((?:[^{}]|\\[{}_])*)\}", lambda mm: "\\texttt{" + mm.group(1).replace("\\_", "\\_\\allowbreak{}").replace(".", ".\\allowbreak{}") + "}", tex)
    tex = re.sub(r"\[TO DO:", r"\\textbf{[TO DO:", tex)
    tex = re.sub(r"(\\textbf\{\[TO DO:[^\]]*\])", r"\1}", tex)

    # statements
    parts = dict((h.strip(), b.strip()) for h, b in re.findall(r"### ([^\n]+)\n(.*?)(?=\n### |\Z)", stm, flags=re.S))

    def st(name):
        v = parts.get(name, "")
        t = uni(inline(v)) if v else ""
        t = re.sub(r"\[TO DO:", r"\\textbf{[TO DO:", t)
        return re.sub(r"(\\textbf\{\[TO DO:[^\]]*\])", r"\1}", t)

    # references
    items = re.findall(r"^\d+\.\s+(.+)$", refs_md, flags=re.M)
    bib = "\n".join("\\bibitem{r%d} %s" % (i + 1, re.sub(r"(\\textbf\{\[TO DO:[^\]]*\])", r"\1}", re.sub(r"\[TO DO:", r"\\textbf{[TO DO:", uni(inline(it))))) for i, it in enumerate(items))

    corr_name = corr.split(",")[0].strip()
    email = re.search(r"e-mail:\s*([^;]+)", corr)
    email = email.group(1).strip() if email else ""
    head_tex = r"""\documentclass[]{rsos}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage{graphicx}
\usepackage{longtable,booktabs,array}
\usepackage{calc}
\usepackage{alltt}
\usepackage{amssymb}
\usepackage{caption}
\usepackage{etoolbox}
\AtBeginEnvironment{longtable}{\footnotesize\setlength{\tabcolsep}{3pt}}
\providecommand{\tightlist}{\setlength{\itemsep}{0pt}\setlength{\parskip}{0pt}}
\providecommand{\passthrough}[1]{#1}
\providecommand{\pandocbounded}[1]{#1}
\setlength{\LTleft}{0pt}
\setlength{\LTright}{0pt}
\setlength{\LTcapwidth}{\linewidth}
\begin{document}
\title{%s}
\author{%s}
\address{%s}
\subject{biochemistry, computational chemistry, bioinformatics}
\keywords{%s}
\corres{%s\\ e-mail: %s}
\begin{abstract}
%s
\end{abstract}
\maketitle
""" % (uni(esc(title)), esc(author), esc(affil), esc(keywords.replace(";", ",")), esc(corr_name), "\\textbf{[TO DO: author]}" if "TO DO" in email else esc(email), uni(inline(abstract)))
    tail = "\n".join([
        "\\ethics{%s}" % st("Ethics"),
        "\\dataccess{%s}" % st("Data accessibility"),
        "{\\vskip5.5pt\\noindent \\textcolor{jobcolor}{\\fontsize{9}{11}\\selectfont Declaration of AI use.}\\fontsize{8}{11}\\selectfont\\enskip %s}" % st("Declaration of AI use"),
        "\\aucontribute{%s}" % st("Authors' contributions"),
        "\\competing{%s}" % st("Conflict of interest declaration"),
        "\\funding{%s}" % st("Funding"),
        "\\ack{%s}" % st("Acknowledgements"),
        "",
        "\\begin{thebibliography}{99}",
        bib,
        "\\end{thebibliography}",
        "\\end{document}",
        "",
    ])
    OUT.mkdir(exist_ok=True)
    (OUT / "figures").mkdir(exist_ok=True)
    for f in list((HERE / "figures").glob("*.png")) + list((HERE / "figures").glob("*.pdf")):
        shutil.copy(f, OUT / "figures" / f.name)
    for f in ("rsos.cls", "RS.bst", "OPENSCIENCE.pdf", "OpenAccesslogo_bw.pdf", "RSOS_Pubs_Logo_Line_CMYK.pdf", "RS_crossmark_logo.pdf"):
        shutil.copy(HERE / "template" / f, OUT / f)
    shutil.copy(HERE / "template" / "soul_stub.sty", OUT / "soul.sty")  # stand-in; see the file
    (OUT / "manuscript.tex").write_text(head_tex + tex + "\n" + tail, encoding="utf-8")
    print("written", OUT / "manuscript.tex", "| figures", len(figs), "| listings", len(listings), "| references", len(items))


if __name__ == "__main__":
    main()

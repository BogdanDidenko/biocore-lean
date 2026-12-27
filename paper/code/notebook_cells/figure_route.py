# Cell 203 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

import os, matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
try:  # load Claude Science's figure helpers
    exec(open(os.environ["CS_PLUGINS"] + "/claude-science/skills/sci-core-figure-style/kernel.py", "rb").read())
except (KeyError, OSError):
    print("figure helpers not loaded")
    apply_figure_style = set_frame = panel_letter = goodness_arrow = check_figure = render_check = panel_crops = lambda *a, **k: {}
apply_figure_style(sizes=(9, 8, 7)); GREY = "#6B6B6B"; BLUE = "#2F5D8A"
fig, ax = plt.subplots(figsize=(7.1, 2.7), layout="constrained"); ax.set_xlim(0, 10); ax.set_ylim(0.6, 3.7); ax.axis("off")
steps = [(1.0, "Published\nobject", "model file, table of\nconstants, table row", "#F3F0E8", "black"), (3.0, "Reader", "exact numbers and\nthe hash of the file", "white", BLUE), (5.0, "Certificate\nsearch", "ordinary software,\nrational arithmetic", "white", GREY), (7.0, "Lean\nstatement", "data, declared premise,\nproof from the library", "white", BLUE), (9.0, "Lean kernel", "accepts the proof\nor rejects it", "white", BLUE)]
for xc, head, body, fc, ec in steps:
    ax.add_patch(FancyBboxPatch((xc - 0.88, 1.95), 1.76, 1.6, boxstyle="round,pad=0.02,rounding_size=0.1", fc=fc, ec=ec, lw=1.2, linestyle=("--" if ec == GREY else "-")))
    ax.text(xc, 3.18, head, fontsize=9, ha="center", va="center", fontweight="bold"); ax.text(xc, 2.38, body, fontsize=7, ha="center", va="center")
for xa in (1.92, 3.92, 5.92, 7.92): ax.add_patch(FancyArrowPatch((xa, 2.75), (xa + 0.17, 2.75), arrowstyle="-|>", mutation_scale=9, lw=1.2, color="black"))
notes = [(1.0, "what the statement\nis about", "black"), (3.0, "trusted; compared with an\nindependent reader,\nreaction by reaction", BLUE), (5.0, "not trusted: a wrong\ncertificate fails\nin the kernel", GREY), (7.0, "trusted: the premise is\nwritten in the statement\nfor the reader to judge", BLUE), (9.0, "trusted; standard\naxioms only", BLUE)]
for xc, s, col in notes:
    ax.plot([xc, xc], [1.9, 1.52], color=col, lw=0.8, ls=("--" if col == GREY else "-")); ax.text(xc, 1.45, s, fontsize=7, ha="center", va="top", color=col)
# Shows: Route from a published object to a kernel-checked statement: five boxes left to right (published object, reader, certificate search, Lean statement, Lean kernel) with a note under each saying whether it must be trusted.
# Changed: headings set on two lines so that each fits its box.
# Methods:
# 1. Schematic drawn by hand from the procedure of section 3; it contains no data.
# 2. Solid outlines mark parts whose correctness the result depends on; the dashed outline marks the certificate search, whose errors the kernel catches.
fig.savefig("fig1_route.png"); check_figure(fig, "fig1_route.png", final_width_in=7.2, min_pt=7); plt.close(fig)
import shutil; shutil.copy("fig1_route.png", "/tmp/claude-0/s/317906217492/scratchpad/bc/biocore-lean/paper/figures/fig1_route.png")


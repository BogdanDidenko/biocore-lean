# Cell 193 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

import os, json, pathlib, numpy as np, matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Rectangle
try:  # load Claude Science's figure helpers
    exec(open(os.environ["CS_PLUGINS"] + "/claude-science/skills/sci-core-figure-style/kernel.py", "rb").read())
except (KeyError, OSError):
    print("figure helpers not loaded")
    apply_figure_style = set_frame = panel_letter = goodness_arrow = check_figure = render_check = panel_crops = lambda *a, **k: {}
C = pathlib.Path(os.environ["CS_WORKDIR"])/".cache"/"gem"; d = json.load(open(C/"recon1_cycle.json")); S = np.array(d["S"]); x = np.array(d["x"]); mets = d["mets"]; rids = [r[2:] for r in d["rids"]]
net = S @ x
rng = np.random.default_rng(20261227); N = 100000; MU = rng.uniform(-100, 100, size=(N, len(mets))); keep = MU @ net >= 0; MU = MU[keep]
T = (MU @ S) * x            # rate × Gibbs energy of reaction, per reaction; admissible needs every term < 0
n_up = (T >= 0).sum(axis=1); counts = np.bincount(n_up, minlength=6)
print("sampled assignments with ATP hydrolysis not uphill:", len(MU), "of", N, "| number of uphill reactions 0..5:", counts.tolist(), "| identity check max|sum - net·μ|:", float(np.abs(T.sum(axis=1) - MU @ net).max()))
k = int(np.argmin(np.where(n_up == 1, np.abs(MU @ net - 150), 1e9))); t = T[k]; print("example assignment", k, "terms:", np.round(t, 1), "sum", round(float(t.sum()), 1))
apply_figure_style(sizes=(9, 8, 7)); ALARM = "#C2410C"; GREY = "#6B6B6B"; BLUE = "#2F5D8A"
fig = plt.figure(figsize=(7.2, 5.6), layout="constrained"); gs = fig.add_gridspec(2, 2, height_ratios=[1.25, 1], width_ratios=[1.35, 1])
ax = fig.add_subplot(gs[0, :]); ax.set_xlim(0, 10); ax.set_ylim(0, 4.2); ax.axis("off")
ax.add_patch(Rectangle((0.2, 1.9), 9.6, 0.4, fc="#E8E4DA", ec="none")); ax.text(0.25, 3.95, "outside the cell", fontsize=8, color=GREY, va="top"); ax.text(0.25, 0.1, "cytosol", fontsize=8, color=GREY)
boxes = [(1.6, "two Na$^+$-coupled amino-acid\nexchangers (forward only)", "2 Na$^+$", "down"), (4.0, "Na$^+$ / 3 HCO$_3^-$ cotransporter\n(run backwards, ×2)", "2 Na$^+$ + 6 HCO$_3^-$", "up"), (6.4, "HCO$_3^-$ / bilirubin glucuronide\nantiporter (run backwards, ×6)", "6 HCO$_3^-$", "down"), (8.6, "ATP-driven exporter\n(run backwards, ×6)", "6 bilirubin\nglucuronide", "down")]
for xc, name, cargo, direc in boxes:
    ax.add_patch(FancyBboxPatch((xc - 0.42, 1.75), 0.84, 0.7, boxstyle="round,pad=0.02,rounding_size=0.12", fc="white", ec=BLUE, lw=1.2))
    y0, y1 = (3.25, 0.95) if direc == "down" else (0.95, 3.25)
    ax.add_patch(FancyArrowPatch((xc, y0), (xc, y1), arrowstyle="-|>", mutation_scale=11, lw=1.4, color=BLUE))
    ax.text(xc + 0.12, 2.95 if direc == "down" else 1.25, cargo, fontsize=8, color=BLUE, va="center", ha="left"); ax.text(xc, 3.42 if True else 0, name, fontsize=7, ha="center", va="bottom", color="black")
ax.add_patch(FancyArrowPatch((6.52, 1.25), (6.52, 3.2), arrowstyle="-|>", mutation_scale=9, lw=1.0, color=GREY, linestyle=(0, (3, 2)))); ax.text(6.62, 1.25, "6 bilirubin\nglucuronide", fontsize=7, color=GREY, va="center", ha="left")
ax.text(8.6, 0.55, "6 ADP + 6 P$_i$ + 6 H$^+$  →  6 ATP + 6 H$_2$O", fontsize=8, ha="center", va="center", color=ALARM, fontweight="bold")
ax.text(4.3, 0.38, "every carrier returns what another moved: nothing is consumed", fontsize=8, ha="center", color=GREY, style="italic")
ax.set_title("A cycle of five transport reactions of the Recon 1 file whose only net effect is ATP synthesis", loc="left"); panel_letter(ax, "a", dx=-0.02, dy=1.02)
b = fig.add_subplot(gs[1, 0]); names = ["bicarbonate\ncotransporter", "bicarbonate\nantiporter", "ATP-driven\nexporter", "exchanger 1", "exchanger 2"]; order = np.argsort(t); cum = 0.0
for i, j in enumerate(order):
    b.bar(i, t[j], bottom=cum, color=(ALARM if t[j] >= 0 else "#9AA3AD"), edgecolor="black", linewidth=0.5, hatch=("///" if t[j] >= 0 else None), width=0.7); cum += t[j]
b.bar(5.2, cum, color="white", edgecolor="black", linewidth=1.0, width=0.7); b.axhline(0, color="black", lw=0.6)
b.set_xticks(list(range(5)) + [5.2]); b.set_xticklabels([names[j] for j in order] + ["sum = Gibbs energy\nof 6 ATP made"], fontsize=7, rotation=30, ha="right"); b.set_ylabel("rate × Gibbs energy of reaction\n(kJ per turn of the cycle)"); b.margins(x=0.04)
b.set_title("One assignment of potentials: the terms must all be negative,\nbut they add up to a non-negative total", loc="left"); panel_letter(b, "b", dx=-0.2, dy=1.12)
c = fig.add_subplot(gs[1, 1]); cols = ["white"] + [ALARM]*5; c.bar(range(6), counts/1000, color=cols, edgecolor="black", linewidth=0.6, hatch="///", width=0.7); c.plot([0], [0], marker="o", color="black", ms=4)
c.annotate("0 of %s" % f"{len(MU):,}", (0, 0), xytext=(0.15, counts.max()/1000*0.45), fontsize=8, arrowprops=dict(arrowstyle="-", lw=0.6, color="black"))
c.set_xticks(range(6)); c.set_xlabel("reactions of the cycle that would run uphill"); c.set_ylabel("sampled assignments (thousands)"); c.set_title("No sampled assignment lets all five\nrun downhill", loc="left"); panel_letter(c, "c", dx=-0.24, dy=1.12)
# Shows: Recon 1 ATP cycle: (a) schematic of five transport reactions across the cell membrane with their rates; (b) bar ledger of rate × Gibbs energy per reaction for one potential assignment and their sum; (c) bars of sampled assignments by number of uphill reactions, 0 to 5. No assignment has zero uphill reactions.
# Methods:
# 1. The cycle is the exact one found in the BiGG 1.6 file of Recon 1 (five reactions, integer rates -2, -6, -6, 1, 1; net effect 6 ATP).
# 2. Chemical potentials of the 15 species were drawn uniformly between -100 and 100 kJ/mol (100,000 draws, fixed seed); draws with ATP hydrolysis uphill were dropped.
# 3. For each draw, rate × Gibbs energy was computed for each reaction; a reaction "runs uphill" when this term is not negative.
# 4. Panel b shows one draw with a single uphill reaction; bars are stacked so that the last bar is their sum.
# 5. Panel c counts draws by number of uphill reactions; sampling illustrates the theorem and does not replace it.
fig.savefig("fig2_recon1_cycle.png"); check_figure(fig, "fig2_recon1_cycle.png", final_width_in=7.2, min_pt=7); plt.close(fig)
json.dump(dict(n_kept=int(len(MU)), n_drawn=N, counts=counts.tolist(), example_terms=t.tolist(), example_sum=float(t.sum())), open(C/"fig2_numbers.json", "w"))


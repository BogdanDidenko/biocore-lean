# Cell 237 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

# Shows: fig4_cycle_factors.png: Required error factor of 18 cycles of equilibrium constants: lollipop chart, factor across (log scale), one row per cycle named by its enzymes. The factors run from 1.006 (fructose phosphates) to 5.47 (glutamate and homoserine dehydrogenases); 11 lie beyond the pH band that ends at 1.41.
# Changed: all 18 cycles with a closure gap are shown instead of 11; the two dashed threshold lines and the filled/open distinction are gone; the axis now gives the required error factor.
# Methods: fig4_cycle_factors.png, fig4_cycle_factors.pdf
# 1. The table written by the generator cell gives, for each cycle that fails to close, its closure gap and the n-th root of it, the required error factor.
# 2. Cycles are sorted by that factor; each line runs from 1 to the factor and ends in a circle.
# 3. The grey band runs from 1 to 10^0.15, the factor that the pH window of 0.15 allows a constant with one proton.
# 4. The horizontal axis is logarithmic.
import os, pathlib, shutil, pandas as pd, matplotlib.pyplot as plt
try:  # load Claude Science's figure helpers
    exec(open(os.environ["CS_PLUGINS"] + "/claude-science/skills/sci-core-figure-style/kernel.py", "rb").read())
except (KeyError, OSError):
    print("figure helpers not loaded")
    apply_figure_style = set_frame = panel_letter = goodness_arrow = check_figure = render_check = panel_crops = lambda *a, **k: {}
apply_figure_style(sizes=(9, 8, 7)); GREY = "#6B6B6B"; BLUE = "#2F5D8A"
TBN = pd.read_csv(pathlib.Path(os.environ["CS_WORKDIR"]) / "results" / "tecrdb_cycles_required_error.csv")
lab = {54: "glutamate and homoserine dehydrogenases, NAD and NADP", 26: "ATP hydrolysis, adenylate kinase, ADP-glucose reactions", 29: "ATP sulfurylase and pyrophosphatase",
       48: "glutamate dehydrogenases and glyoxylate reductases", 40: "alanine and glutamate dehydrogenases, transaminase", 77: "phosphoserine and pyrophosphate hydrolysis",
       154: "2-propanol and homoserine dehydrogenases", 122: "transhydrogenase and 4-hydroxybutanoate dehydrogenases", 153: "2-propanol and 4-hydroxybutanoate dehydrogenases",
       49: "glutamate dehydrogenases and glutathione reductases", 127: "malate dehydrogenase and aspartate transaminase", 158: "hypoxanthine phosphoribosyltransferase, two substrates",
       100: "D-alanine 2-hydroxymethyltransferase, two substrates", 51: "glutamate and methylenetetrahydrofolate dehydrogenases", 11: "purine and pyrimidine nucleoside phosphorylases",
       138: "2-propanol dehydrogenases and glyoxylate reductases", 53: "glutamate and 4-hydroxybutanoate dehydrogenases", 88: "hydrolysis of fructose phosphates"}
fac = dict(zip(TBN.cycle, TBN.required_error_factor)); ks = sorted(fac, key=lambda k: fac[k]); ph1 = 10 ** 0.15
assert set(fac) == set(lab) and len(ks) == 18
print("factors:", {k: round(fac[k], 3) for k in ks}); print("beyond the pH band:", sum(v > ph1 for v in fac.values()))
fig, ax = plt.subplots(figsize=(6.85, 4.6), layout="constrained")
ax.axvspan(1.0, ph1, color="#EFEFEF", zorder=0)
for i, k in enumerate(ks):
    ax.plot([1.0, fac[k]], [i, i], color=BLUE, lw=1.0, zorder=2); ax.scatter(fac[k], i, s=30, marker="o", facecolor=BLUE, edgecolor=BLUE, linewidth=1.0, zorder=3)
    ax.text(fac[k] * 1.035, i, f"{fac[k]:.2f}", fontsize=7, va="center", ha="left", color="black")
ax.set_xscale("log"); ax.set_xticks([1, 1.41, 2, 3, 4, 5, 6]); ax.set_xticklabels(["1", "1.41", "2", "3", "4", "5", "6"]); ax.minorticks_off(); ax.set_xlim(0.97, 6.9)
ax.set_yticks(range(len(ks))); ax.set_yticklabels([lab[k] for k in ks], fontsize=7); ax.set_ylim(-0.7, len(ks) + 1.4)
ax.set_xlabel("required error factor: some constant of the cycle lies at least this far outside its records")
ax.text((1.0 * ph1) ** 0.5, len(ks) + 0.05, "pH window\nalone could\nexplain", fontsize=7, ha="center", va="bottom", color=GREY)
fig.savefig("fig4_cycle_factors.png"); check_figure(fig, "fig4_cycle_factors.png", final_width_in=7.2, min_pt=7)
fig.savefig(pathlib.Path(os.environ["CS_WORKDIR"]) / ".cache" / "vec" / "fig4_cycle_factors.pdf"); plt.close(fig)
REPO = pathlib.Path("/tmp/claude-0/s/317906217492/scratchpad/bc/biocore-lean/paper")
shutil.copy("fig4_cycle_factors.png", REPO / "figures" / "fig4_cycle_factors.png"); shutil.copy(pathlib.Path(os.environ["CS_WORKDIR"]) / ".cache" / "vec" / "fig4_cycle_factors.pdf", REPO / "figures" / "fig4_cycle_factors.pdf")


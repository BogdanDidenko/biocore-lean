# Cell 239 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

# Shows: fig4_cycle_factors.png: Required error factor of 18 cycles of equilibrium constants: lollipop chart, factor across (log scale), one row per cycle named by its enzymes. The factors run from 1.006 (fructose phosphates) to 5.47 (glutamate and homoserine dehydrogenases); 11 lie beyond the pH band that ends at 1.41.
# Changed: a shorter axis label and a narrower canvas, so that the saved width is within the page width; nothing else.
# Methods: fig4_cycle_factors.png, fig4_cycle_factors.pdf
# 1. The table written by the generator cell gives, for each cycle that fails to close, its closure gap and the n-th root of it, the required error factor.
# 2. Cycles are sorted by that factor; each line runs from 1 to the factor and ends in a circle with the value beside it.
# 3. The grey band runs from 1 to 10^0.15, the factor that the pH window of 0.15 allows a constant with one proton.
# 4. The horizontal axis is logarithmic.
apply_figure_style(sizes=(9, 8, 7))
fig, ax = plt.subplots(figsize=(6.6, 4.5), layout="constrained")
ax.axvspan(1.0, ph1, color="#EFEFEF", zorder=0)
for i, k in enumerate(ks):
    ax.plot([1.0, fac[k]], [i, i], color=BLUE, lw=1.0, zorder=2); ax.scatter(fac[k], i, s=30, marker="o", facecolor=BLUE, edgecolor=BLUE, linewidth=1.0, zorder=3)
    ax.text(fac[k] * 1.035, i, f"{fac[k]:.2f}", fontsize=7, va="center", ha="left", color="black")
ax.set_xscale("log"); ax.set_xticks([1, 1.41, 2, 3, 4, 5, 6]); ax.set_xticklabels(["1", "1.41", "2", "3", "4", "5", "6"]); ax.minorticks_off(); ax.set_xlim(0.97, 6.9)
ax.set_yticks(range(len(ks))); ax.set_yticklabels([lab[k] for k in ks], fontsize=7); ax.set_ylim(-0.7, len(ks) + 1.4)
ax.set_xlabel("required error factor of the cycle")
ax.text((1.0 * ph1) ** 0.5, len(ks) + 0.05, "pH window\nalone could\nexplain", fontsize=7, ha="center", va="bottom", color=GREY)
fig.savefig("fig4_cycle_factors.png"); check_figure(fig, "fig4_cycle_factors.png", final_width_in=7.2, min_pt=7)
fig.savefig(pathlib.Path(os.environ["CS_WORKDIR"]) / ".cache" / "vec" / "fig4_cycle_factors.pdf"); plt.close(fig)
shutil.copy("fig4_cycle_factors.png", REPO / "figures" / "fig4_cycle_factors.png"); shutil.copy(pathlib.Path(os.environ["CS_WORKDIR"]) / ".cache" / "vec" / "fig4_cycle_factors.pdf", REPO / "figures" / "fig4_cycle_factors.pdf")
shutil.copy("tecrdb_cycles_required_error.csv", REPO / "data" / "tecrdb_cycles_required_error.csv"); shutil.copy("tecrdb_cycles_all_matched.csv", REPO / "data" / "tecrdb_cycles_all_matched.csv")


# Cell 219 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

apply_figure_style(sizes=(9, 8, 7))
fig = plt.figure(figsize=(7.1, 2.3)); ax = fig.add_axes([0, 0, 1, 1]); ax.set_xlim(0, 10); ax.set_ylim(0.3, 3.9); ax.axis("off")
ax.text(3.55, 3.5, "with NAD", fontsize=9, ha="center", va="center", fontweight="bold"); ax.text(5.55, 3.5, "with NADP", fontsize=9, ha="center", va="center", fontweight="bold"); ax.text(8.35, 3.5, "implied constant of\nNAD + NADPH ⇌ NADH + NADP", fontsize=8, ha="center", va="center", fontweight="bold")
for y, name, k1, k2, s1, s2 in [(2.5, "2-propanol\n→ acetone", 0.53, 0.551, "80COO/BLA", "03KIN"), (1.0, "homoserine → aspartate\n4-semialdehyde", 0.0088, 0.00063, "55BLA/WRI3", "55BLA/WRI3")]:
    ax.text(0.15, y, name, fontsize=8, va="center", ha="left")
    for xc, k, src in ((3.55, k1, s1), (5.55, k2, s2)):
        ax.add_patch(FancyBboxPatch((xc - 0.78, y - 0.42), 1.56, 0.84, boxstyle="round,pad=0.02,rounding_size=0.08", fc="white", ec=BLUE, lw=1.0)); ax.text(xc, y + 0.14, f"K′ = {k:g}", fontsize=8, ha="center", va="center"); ax.text(xc, y - 0.2, src, fontsize=7, ha="center", va="center", color=GREY)
    ax.text(4.55, y, "÷", fontsize=10, ha="center", va="center"); ax.add_patch(FancyArrowPatch((6.5, y), (7.2, y), arrowstyle="-|>", mutation_scale=10, lw=1.0, color="black"))
    ax.text(7.75, y, f"{k1/k2:.3g}", fontsize=11, ha="center", va="center", color=ALARM, fontweight="bold")
ax.add_patch(FancyArrowPatch((7.75, 2.2), (7.75, 1.3), arrowstyle="<|-|>", mutation_scale=9, lw=1.0, color=ALARM)); ax.text(7.95, 1.75, "one constant, two values:\na factor 14.5 apart", fontsize=7, ha="left", va="center", color=ALARM)
# Shows: Worked cycle of four published constants: 2-propanol and homoserine dehydrogenase reactions, each with NAD and with NADP. The ratio of the two constants of each substrate gives the constant of NAD + NADPH = NADH + NADP: 0.962 from 2-propanol and 14.0 from homoserine, a factor 14.5 apart.
# Changed: fixed layout; the note on tolerance factors moved to the caption.
# Methods:
# 1. The four constants are the matched records of the cycle in the re-curated TECRDB table (298.15 K; pH 7.9 to 8.02), with their source codes.
# 2. For each substrate the constant with NAD is divided by the constant with NADP; both quotients estimate the same transhydrogenation constant.
# 3. The factor between the two quotients is the closure gap of the cycle.
plt.rcParams["savefig.bbox"] = "standard"; fig.savefig("fig5_worked_cycle.png"); check_figure(fig, "fig5_worked_cycle.png", final_width_in=7.1, min_pt=7); plt.close(fig); shutil.copy("fig5_worked_cycle.png", PF/"fig5_worked_cycle.png")


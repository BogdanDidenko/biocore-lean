# Cell 217 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

apply_figure_style(sizes=(9, 8, 7))
fig, ax = plt.subplots(figsize=(7.1, 2.6), layout="constrained"); ax.set_xlim(0, 10); ax.set_ylim(0, 3.6); ax.axis("off")
rowsq = [(2.6, "2-propanol → acetone", 0.53, 0.551, "80COO/BLA", "03KIN"), (1.0, "homoserine → aspartate\n4-semialdehyde", 0.0088, 0.00063, "55BLA/WRI3", "55BLA/WRI3")]
ax.text(3.3, 3.45, "with NAD", fontsize=8, ha="center", va="center", fontweight="bold"); ax.text(5.3, 3.45, "with NADP", fontsize=8, ha="center", va="center", fontweight="bold"); ax.text(8.1, 3.45, "implied constant of\nNAD + NADPH ⇌ NADH + NADP", fontsize=8, ha="center", va="center", fontweight="bold")
for y, name, k1, k2, s1, s2 in rowsq:
    ax.text(0.1, y, name, fontsize=8, va="center", ha="left")
    for xc, k, src in ((3.3, k1, s1), (5.3, k2, s2)):
        ax.add_patch(FancyBboxPatch((xc - 0.8, y - 0.36), 1.6, 0.72, boxstyle="round,pad=0.02,rounding_size=0.08", fc="white", ec=BLUE, lw=1.0)); ax.text(xc, y + 0.1, f"K′ = {k:g}", fontsize=8, ha="center", va="center"); ax.text(xc, y - 0.2, src, fontsize=7, ha="center", va="center", color=GREY)
    ax.text(4.3, y, "÷", fontsize=10, ha="center", va="center"); ax.add_patch(FancyArrowPatch((6.2, y), (7.0, y), arrowstyle="-|>", mutation_scale=10, lw=1.0, color="black"))
    ax.text(8.1, y, f"{k1/k2:.3g}", fontsize=11, ha="center", va="center", color=ALARM, fontweight="bold")
ax.add_patch(FancyArrowPatch((8.1, 2.3), (8.1, 1.3), arrowstyle="<|-|>", mutation_scale=9, lw=1.0, color=ALARM)); ax.text(8.25, 1.8, "one constant, two values:\na factor 14.5 apart", fontsize=7, ha="left", va="center", color=ALARM)
ax.text(0.1, 0.2, "All four records at 298.15 K and pH 7.9 to 8.02. With each constant allowed an error factor of 1.5 the two values cannot meet (1.5⁴ ≈ 5.1); with a factor 4 they can.", fontsize=7, ha="left", va="center", color=GREY)
# Shows: Worked cycle of four published constants: 2-propanol and homoserine dehydrogenase reactions, each with NAD and with NADP. The ratio of the two constants of each substrate gives the constant of NAD + NADPH = NADH + NADP: 0.962 from 2-propanol and 14.0 from homoserine, a factor 14.5 apart.
# Methods:
# 1. The four constants are the matched records of the cycle in the re-curated TECRDB table (298.15 K; pH 7.9 to 8.02), with their source codes.
# 2. For each substrate the constant with NAD is divided by the constant with NADP; both quotients estimate the same transhydrogenation constant.
# 3. The factor between the two quotients is the closure gap of the cycle.
fig.savefig("fig5_worked_cycle.png"); check_figure(fig, "fig5_worked_cycle.png", final_width_in=7.2, min_pt=7); plt.close(fig); shutil.copy("fig5_worked_cycle.png", PF/"fig5_worked_cycle.png")
# ---- theorem map: add the hand-written cycle proof
rows = [("Reachability by conserving steps", "C", ""), ("Certificate for an impossible net change", "C", ""), ("Balances known within intervals", "C", ""), ("Loop characterisation", "S", ""), ("Certificates with bounds on potentials", "S", ""), ("Net conversion runs downhill", "SE", "M"), ("Yield ceiling of a coupled process", "SE", ""), ("Existence of some conserving network", "CS", ""), ("Cycle criterion for reaction values", "E", ""), ("Cycle criterion with bounds", "E", "K"), ("Spontaneous loop against bounded energies", "CSE", "K"), ("Closed system: Gibbs energy never rises", "SE", ""), ("Gibbs energy against its constant", "E", "B")]
fig, ax = plt.subplots(figsize=(7.1, 4.0), layout="constrained"); n = len(rows); cols = ["conservation", "direction", "state\nfunctions", "model\nfiles", "cycles of\nconstants", "binding-\ntable rows"]; xs = [0, 1.1, 2.2, 3.9, 5.1, 6.3]
for i, (name, laws, ex) in enumerate(rows):
    y = n - 1 - i; ax.axhline(y, color="#E5E5E5", lw=0.6, zorder=0)
    for k, Lw in enumerate("CSE"): ax.scatter(xs[k], y, s=70, marker="o", facecolor=(BLUE if Lw in laws else "white"), edgecolor=(BLUE if Lw in laws else "#BDBDBD"), linewidth=0.9, zorder=3)
    for k, E in enumerate("MKB"):
        if E in ex: ax.scatter(xs[3 + k], y, s=80, marker="s", facecolor=ALARM, edgecolor="black", linewidth=0.6, zorder=3)
ax.set_yticks(range(n)); ax.set_yticklabels([r[0] for r in rows][::-1], fontsize=8); ax.set_xticks(xs); ax.set_xticklabels(cols, fontsize=8); ax.xaxis.tick_top(); ax.tick_params(length=0); ax.set_xlim(-0.6, 6.9); ax.set_ylim(-0.7, n + 1.2)
for sp in ax.spines.values(): sp.set_visible(False)
ax.plot([3.05, 3.05], [-0.6, n - 0.4], color="#BDBDBD", lw=0.6); ax.text(1.1, n + 0.35, "law that the statement uses", fontsize=8, ha="center", va="bottom", color=BLUE, fontweight="bold"); ax.text(5.1, n + 0.35, "example that applies it", fontsize=8, ha="center", va="bottom", color=ALARM, fontweight="bold")
# Shows: Map of thirteen statements of the library (rows) against the three laws they use (filled circles, left) and the three groups of examples (squares, right). Model files apply the net-conversion statement; cycles of constants the spontaneous-loop statement and, in the hand-written example, the cycle criterion with bounds; binding-table rows the statement on Gibbs energy against its constant.
# Changed: a second square marks the cycle criterion with bounds, which the hand-written cycle example uses.
# Methods:
# 1. Rows and the laws of each row are those of table 1 of the manuscript, with statements that differ only in form merged.
# 2. A square marks a statement that a Lean file of that example invokes.
fig.savefig("fig3_theorem_map.png"); check_figure(fig, "fig3_theorem_map.png", final_width_in=7.2, min_pt=7); plt.close(fig); shutil.copy("fig3_theorem_map.png", PF/"fig3_theorem_map.png")


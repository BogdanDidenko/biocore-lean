# Cell 197 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

apply_figure_style(sizes=(9, 8, 7))
fig = plt.figure(figsize=(7.1, 5.2), layout="constrained"); gs = fig.add_gridspec(2, 2, height_ratios=[1.2, 1], width_ratios=[1.3, 1])
ax = fig.add_subplot(gs[0, :]); ax.set_xlim(0, 10); ax.set_ylim(0, 4.3); ax.axis("off")
ax.add_patch(Rectangle((0.2, 1.9), 9.6, 0.4, fc="#E8E4DA", ec="none")); ax.text(0.22, 2.42, "outside", fontsize=7, color=GREY, va="bottom", ha="left"); ax.text(0.22, 1.78, "cytosol", fontsize=7, color=GREY, va="top", ha="left")
boxes = [(1.5, "two Na$^+$-coupled\namino-acid exchangers\n(forward only)", "2 Na$^+$", "down", "left"), (3.9, "Na$^+$ / 3 HCO$_3^-$\ncotransporter\n(backwards, 2 turns)", "2 Na$^+$ + 6 HCO$_3^-$", "up", "right"), (6.2, "HCO$_3^-$ / bilirubin\nglucuronide antiporter\n(backwards, 6 turns)", "6 HCO$_3^-$", "down", "left"), (8.5, "ATP-driven exporter\n(backwards, 6 turns)", "6 bilirubin\nglucuronide", "down", "left")]
for xc, name, cargo, direc, side in boxes:
    ax.add_patch(FancyBboxPatch((xc - 0.42, 1.75), 0.84, 0.7, boxstyle="round,pad=0.02,rounding_size=0.12", fc="white", ec=BLUE, lw=1.2))
    y0, y1 = (3.1, 1.0) if direc == "down" else (1.0, 3.1)
    ax.add_patch(FancyArrowPatch((xc, y0), (xc, y1), arrowstyle="-|>", mutation_scale=11, lw=1.4, color=BLUE))
    ax.text(xc + (0.14 if side == "left" else -0.14), 2.85 if direc == "down" else 1.3, cargo, fontsize=8, color=BLUE, va="center", ha=("left" if side == "left" else "right")); ax.text(xc, 3.3, name, fontsize=7, ha="center", va="bottom", color="black")
ax.add_patch(FancyArrowPatch((6.02, 1.05), (6.02, 3.05), arrowstyle="-|>", mutation_scale=9, lw=1.0, color=GREY, linestyle=(0, (3, 2)))); ax.text(5.92, 1.25, "6 bilirubin\nglucuronide", fontsize=7, color=GREY, va="center", ha="right")
ax.text(8.5, 0.55, "6 ADP + 6 P$_i$ + 6 H$^+$ → 6 ATP + 6 H$_2$O", fontsize=8, ha="center", va="center", color=ALARM, fontweight="bold")
ax.text(0.25, 0.45, "Sodium, bicarbonate and bilirubin glucuronide each return\nto where they started; the amino acids are swapped back.", fontsize=7, ha="left", va="center", color=GREY)
panel_letter(ax, "a", dx=0.0, dy=1.0)
b = fig.add_subplot(gs[1, 0])
for i, j in enumerate(order): b.bar(i, t[j], color=(ALARM if t[j] >= 0 else "#8B95A1"), edgecolor="black", linewidth=0.5, hatch=("///" if t[j] >= 0 else None), width=0.7)
b.bar(5.4, t.sum(), color="white", edgecolor="black", linewidth=1.0, width=0.7); b.axhline(0, color="black", lw=0.6); b.axvline(4.7, color=GREY, lw=0.5, ls=":")
b.set_xticks(list(range(5)) + [5.4]); b.set_xticklabels([names[j] for j in order] + ["sum"], fontsize=7, rotation=35, ha="right"); b.set_ylabel("rate × Gibbs energy of reaction\n(kJ per turn of the cycle)"); b.margins(x=0.04); b.set_ylim(-420, 820)
b.text(4, t.max() + 20, "runs uphill", fontsize=7, color=ALARM, ha="center", va="bottom"); b.text(5.4, t.sum() + 25, "Gibbs energy\nof 6 ATP made", fontsize=7, ha="center", va="bottom"); panel_letter(b, "b", dx=-0.3, dy=1.03)
c = fig.add_subplot(gs[1, 1]); c.bar(range(1, 6), counts[1:]/1000, color=ALARM, edgecolor="black", linewidth=0.6, hatch="///", width=0.7); c.plot([0], [0], marker="o", color="black", ms=4, clip_on=False)
c.annotate("none of %s" % f"{len(MU):,}", (0, 0.3), xytext=(-0.5, 21), fontsize=7, ha="left", arrowprops=dict(arrowstyle="-", lw=0.6, color="black", shrinkB=2))
c.set_xticks(range(6)); c.set_xlim(-0.7, 5.6); c.set_xlabel("reactions of the cycle that run uphill"); c.set_ylabel("sampled assignments\nof potentials (thousands)"); panel_letter(c, "c", dx=-0.3, dy=1.03)
# Shows: Recon 1 ATP cycle: (a) schematic of the transport reactions across the membrane with their turns per cycle; (b) bars of rate × Gibbs energy per reaction for one sampled assignment of potentials, and their sum; (c) bars of 50,310 sampled assignments by number of uphill reactions; none has zero.
# Changed: compartment labels and cargo labels moved, annotations placed clear of the bars.
# Methods:
# 1. The cycle is the exact one found in the BiGG 1.6 file of Recon 1 (five reactions, integer rates -2, -6, -6, 1, 1; net effect 6 ATP).
# 2. Chemical potentials of the 15 species were drawn uniformly between -100 and 100 kJ/mol (100,000 draws, fixed seed); draws with ATP hydrolysis uphill were dropped.
# 3. For each draw, rate × Gibbs energy was computed for each reaction; a reaction runs uphill when this term is not negative.
# 4. Panel b shows one draw with a single uphill reaction; the last bar is the sum of the five.
# 5. Panel c counts draws by number of uphill reactions; sampling illustrates the theorem and does not replace it.
fig.savefig("fig2_recon1_cycle.png"); check_figure(fig, "fig2_recon1_cycle.png", final_width_in=7.2, min_pt=7); plt.close(fig)


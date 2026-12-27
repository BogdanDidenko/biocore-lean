# Cell 199 of the analysis notebook, as it was run. It is not a standalone program: it uses variables
# of earlier cells (see README.md) and paths of the machine on which it ran.

apply_figure_style(sizes=(9, 8, 7)); GREEN = "#3B7A57"
# ---------- Figure 1: route and trust
fig, ax = plt.subplots(figsize=(7.1, 2.9), layout="constrained"); ax.set_xlim(0, 10); ax.set_ylim(0, 4.1); ax.axis("off")
steps = [(1.0, "Published object", "model file, table of\nconstants, table row", "#F3F0E8", "black"), (3.0, "Reader", "exact numbers and the\nhash of the file", "white", BLUE), (5.0, "Certificate search", "ordinary software,\nrational arithmetic", "white", GREY), (7.0, "Lean statement", "data, declared premise,\nproof from the library", "white", BLUE), (9.0, "Lean kernel", "accepts the proof\nor rejects it", "white", BLUE)]
for xc, head, body, fc, ec in steps:
    ax.add_patch(FancyBboxPatch((xc - 0.85, 2.05), 1.7, 1.45, boxstyle="round,pad=0.02,rounding_size=0.1", fc=fc, ec=ec, lw=1.2, linestyle=("--" if ec == GREY else "-")))
    ax.text(xc, 3.2, head, fontsize=9, ha="center", va="center", fontweight="bold"); ax.text(xc, 2.55, body, fontsize=7, ha="center", va="center")
for xa in (1.9, 3.9, 5.9, 7.9): ax.add_patch(FancyArrowPatch((xa, 2.78), (xa + 0.2, 2.78), arrowstyle="-|>", mutation_scale=10, lw=1.2, color="black"))
notes = [(3.0, "trusted; compared with an\nindependent reader,\nreaction by reaction", BLUE), (5.0, "not trusted: a wrong\ncertificate fails\nin the kernel", GREY), (7.0, "trusted: the premise is\nwritten in the statement\nfor the reader to judge", BLUE), (9.0, "trusted; standard\naxioms only", BLUE)]
for xc, s, col in notes:
    ax.plot([xc, xc], [2.0, 1.55], color=col, lw=0.8, ls=("--" if col == GREY else "-")); ax.text(xc, 1.48, s, fontsize=7, ha="center", va="top", color=col)
ax.text(1.0, 1.48, "what the statement\nis about", fontsize=7, ha="center", va="top", color="black"); ax.plot([1.0, 1.0], [2.0, 1.55], color="black", lw=0.8)
# Shows: Route from a published object to a kernel-checked statement: five boxes left to right (published object, reader, certificate search, Lean statement, Lean kernel) with a note under each saying whether it must be trusted.
# Methods:
# 1. Schematic drawn by hand from the procedure of section 3; it contains no data.
# 2. Solid outlines mark parts whose correctness the result depends on; the dashed outline marks the certificate search, whose errors the kernel catches.
fig.savefig("fig1_route.png"); check_figure(fig, "fig1_route.png", final_width_in=7.2, min_pt=7); plt.close(fig)
# ---------- Figure 3: theorems against laws and examples
rows = [("Reachability by conserving steps", "C", ""), ("Certificate for an impossible net change", "C", ""), ("Balances known within intervals", "C", ""), ("Loop characterisation", "S", ""), ("Certificates with bounds on potentials", "S", ""), ("Net conversion runs downhill", "SE", "M"), ("Yield ceiling of a coupled process", "SE", ""), ("Existence of some conserving network", "CS", ""), ("Cycle criterion for reaction values", "E", ""), ("Cycle criterion with bounds", "E", ""), ("Spontaneous loop against bounded energies", "CSE", "K"), ("Closed system: Gibbs energy never rises", "SE", ""), ("Gibbs energy against its constant", "E", "B")]
fig, ax = plt.subplots(figsize=(7.1, 3.9), layout="constrained"); n = len(rows); cols = ["conservation", "direction", "state\nfunctions", "model files\n(§4.1)", "cycles of\nconstants (§4.2)", "binding-table\nrows (§4.3)"]; xs = [0, 1, 2, 3.6, 4.6, 5.6]
for i, (name, laws, ex) in enumerate(rows):
    y = n - 1 - i; ax.axhline(y, color="#E5E5E5", lw=0.6, zorder=0)
    for k, L in enumerate("CSE"):
        ax.scatter(xs[k], y, s=70, marker="o", facecolor=(BLUE if L in laws else "white"), edgecolor=(BLUE if L in laws else "#BDBDBD"), linewidth=0.9, zorder=3)
    for k, E in enumerate("MKB"):
        if E in ex: ax.scatter(xs[3 + k], y, s=80, marker="s", facecolor=ALARM, edgecolor="black", linewidth=0.6, zorder=3)
    if "M" in ex: ax.scatter(xs[0], y, s=150, marker="o", facecolor="none", edgecolor=ALARM, linewidth=1.0, zorder=2)
ax.scatter(xs[3], n - 1, s=80, marker="s", facecolor="white", edgecolor=ALARM, linewidth=1.0, zorder=3)
ax.set_yticks(range(n)); ax.set_yticklabels([r[0] for r in rows][::-1], fontsize=8); ax.set_xticks(xs); ax.set_xticklabels(cols, fontsize=8); ax.xaxis.tick_top(); ax.tick_params(length=0); ax.set_xlim(-0.6, 6.2); ax.set_ylim(-0.7, n - 0.3)
for sp in ax.spines.values(): sp.set_visible(False)
ax.axvline(2.8, color="#BDBDBD", lw=0.6); ax.text(1.0, n + 0.75, "law used by the statement", fontsize=8, ha="center", color=BLUE, fontweight="bold"); ax.text(4.6, n + 0.75, "example that applies it", fontsize=8, ha="center", color=ALARM, fontweight="bold")
ax.text(3.75, n - 1, "by direct\ncomputation", fontsize=7, va="center", ha="left", color=GREY)
# Shows: Map of thirteen statements of the library (rows) against the three laws they use (filled circles, left) and the three groups of examples that apply them (squares, right). The model-file example uses conservation by direct computation and the net-conversion statement; the cycles of constants use the spontaneous-loop statement; the binding rows use the Gibbs-energy-against-constant statement.
# Methods:
# 1. Rows and the laws of each row are those of table 1 of the manuscript, with statements that differ only in form merged.
# 2. A square marks the statement that the generated Lean file of that example invokes; the open square marks conservation checked by evaluation.
fig.savefig("fig3_theorem_map.png"); check_figure(fig, "fig3_theorem_map.png", final_width_in=7.2, min_pt=7); plt.close(fig)
# ---------- Figure 4: refused factors
fac = {119: 6.45, 12: 5.9, 113: 4.0, 16: 3.0, 26: 2.35, 114: 2.15, 199: 1.95, 198: 1.9, 64: 1.85, 54: 1.8, 66: 1.55}
lab = {119: "glutamate / homoserine dehydrogenases, NAD and NADP", 12: "ATP sulfurylase and pyrophosphatase", 113: "glutamate / glycolate dehydrogenases, NAD and NADP", 16: "alanine and glutamate dehydrogenases, transaminase", 26: "phosphoserine and pyrophosphate hydrolysis", 114: "glutamate dehydrogenase / glutathione reductase", 199: "2-propanol / homoserine dehydrogenases", 198: "2-propanol / 4-hydroxybutanoate dehydrogenases", 64: "lactate and malate dehydrogenases", 54: "transhydrogenase / 4-hydroxybutanoate dehydrogenase", 66: "malate dehydrogenase and aspartate transaminase"}
fig, ax = plt.subplots(figsize=(7.1, 3.3), layout="constrained"); ks = sorted(fac, key=lambda k: fac[k])
ax.axvspan(1.5, 2.0, color="#EFEFEF", zorder=0); ax.axvline(1.5, color=GREY, lw=0.8, ls="--"); ax.axvline(3.0, color=GREY, lw=0.8, ls="--")
for i, k in enumerate(ks):
    strong = fac[k] >= 3.0; ax.plot([1.0, fac[k]], [i, i], color=("#9AA3AD" if not strong else BLUE), lw=1.0, zorder=2); ax.scatter(fac[k], i, s=36, marker=("o" if strong else "D"), facecolor=(BLUE if strong else "white"), edgecolor=(BLUE if strong else GREY), linewidth=1.0, zorder=3)
ax.set_xscale("log"); ax.set_xticks([1, 1.5, 2, 3, 4, 5, 7]); ax.set_xticklabels(["1", "1.5", "2", "3", "4", "5", "7"]); ax.minorticks_off(); ax.set_xlim(0.97, 7.6); ax.set_yticks(range(len(ks))); ax.set_yticklabels([f"{lab[k]} ({k})" for k in ks], fontsize=7); ax.set_ylim(-0.7, len(ks) + 0.6)
ax.set_xlabel("largest factor of error per constant at which the cycle is still refused"); ax.text(1.53, len(ks) + 0.05, "tolerance of\nthe theorems", fontsize=7, va="bottom", ha="left", color=GREY); ax.text(3.06, len(ks) + 0.05, "refused even\nat a factor 3", fontsize=7, va="bottom", ha="left", color=BLUE)
ax.text(1.74, -0.45, "pH window", fontsize=7, ha="center", va="center", color=GREY)
# Shows: Eleven cycles of published equilibrium constants (rows, with the number of the cycle) against the largest error factor per constant at which each is still refused (log axis, 1 to 7). Four cycles (filled circles) are refused at a factor 3 or more: 3.0, 4.0, 5.9 and 6.45; seven (open diamonds) lie between 1.55 and 2.35.
# Methods:
# 1. Values are the largest refused factors of the eleven cycles, on a grid of 0.05, from the tables of the manuscript.
# 2. Dashed lines mark the tolerance used in the theorems (1.5) and the factor 3; the shaded band up to 2 is what the pH matching window alone can explain for a reaction that releases a proton.
# 3. Filled circles: refused at 3 or more; open diamonds: refused only below 3.
fig.savefig("fig4_cycle_factors.png"); check_figure(fig, "fig4_cycle_factors.png", final_width_in=7.2, min_pt=7); plt.close(fig)


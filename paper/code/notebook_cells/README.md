# Notebook cells behind the generated Lean files and the figures

These files are cells of the analysis notebook, saved as they were run. They document how the generated files
and the figures were made. They are not standalone programs: each uses variables left by earlier cells and
paths of the machine on which it ran. The two programs one folder up (`gemcheck.py`, `tecrdb_cycles.py`) are
standalone and reproduce the numbers.

- The statements on the four model files were written by a short script from the output of `gemcheck.py`
  (stoichiometry, formulas, charges, bounds and the exact cycle). That script was run in a shell and was not
  kept; `gemcheck.py` prints everything it used, and the Lean file states the data in full.
- `prepare_cycles_table.py`, then `generate_cycles_lean.py`: the cycles of equilibrium constants; the second
  writes the Lean file with, for every cycle that fails to close, a refusal just below its required error
  factor and a witness just above it.
- `figure_route.py`: the figure of the route from a published object to a theorem.
- `figure_recon1_cycle_part1_data.py`, then `figure_recon1_cycle_part2_final.py`: the Recon 1 figure
  (the first cell also draws the random assignments, with a fixed seed).
- `figure_theorem_map_setup.py`, then `figure_theorem_map_and_worked_cycle.py`: the theorem map.
- `figure_worked_cycle_final.py`: the cycle of four constants (after the two cells above).
- `figure_cycle_factors_part1.py`, then `figure_cycle_factors_part2_final.py`: the required error factors.

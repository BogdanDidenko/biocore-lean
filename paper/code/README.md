# Code for the examples

- `gemcheck.py`: reader for SBML (level 3 with the flux-balance package, and older files with kinetic-law
  bounds) and for BiGG JSON; test for an ATP-generating cycle with every boundary reaction closed and forced
  minimum fluxes set to zero; exact rational cycle. Usage from Python:
  `import gemcheck; m = gemcheck.read_sbml(path); print(gemcheck.energy_cycle(m))`.
- `tecrdb_cycles.py`: enumeration of cycles of equilibrium constants, matching of records and the largest
  refused factor (prints the counts given in the manuscript).
- `../build_tex.py`: converts the manuscript to the journal's LaTeX class.

Not yet here [to do]: the generators that write `BioCoreTest/ModelEnergyCycles.lean` and
`BioCoreTest/TecrdbLoops.lean` from the outputs of these programs, and the scripts that draw the figures.

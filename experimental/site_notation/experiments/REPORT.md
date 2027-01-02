# Stress tests of the geometry matrix: report

2 January 2027. Predictions were committed before the first run (`PREDICTIONS.md`, commit `0201969`). Every failure with its smallest example is in `GAPS.md`.

## Are the bounds enough?

**Never wrong; strong only after something is measured in space.** No bound proved from rules that a structure obeys ever excluded the true place, in any experiment. Knowledge of bonds alone says almost nothing about the shape of a site. A few distances in space (every fourth alpha carbon within 1 angstrom) already rule out 65 to 76 % of the atom pairs that are not in contact; one for every residue, 88 to 94 %. Small errors of a model are not seen at a safe margin. Two facts cannot be written at all: "linked" or "knotted", and a site made of two molecules.

These are results on a few dozen known protein structures, without hydrogens, and not on biology as a whole.

**Read with the author's answers at the top of `GAPS.md`:** two of the gaps are withdrawn, and "impossible" will not be declared from ranges of lengths. Where this report says so, read "impossible if the lengths lie in the range used".

## The four stop conditions

| | condition | what happened |
|---|---|---|
| S1 | a real structure called impossible by rules that it obeys | **Not met, with a warning.** Bounds: 0 wrong. But ranges of lengths taken from other structures reject 5 of 20 fresh real structures even when widened by 0.2 angstrom. Those structures do break the rule; the rule is not a law. |
| S2 | two solvers disagree | **Not met.** 300 problems, three solvers, 0 contradictions. |
| S3 | chain of 20 atoms, turning within 5 degrees: bounds over five times the truth in every method | **Met for one shape of five**, the stretched chain: 6.0. The others 2.2 to 3.3. |
| S4 | an ordinary fact that no cell can hold | **Met**: linked rings and knots; a site of two molecules. |

## Verdict by experiment

| | question | verdict | against the prediction |
|---|---|---|---|
| E0 | do real structures obey ranges from others | No. 0.1 to 12.3 % of local distances lie outside as measured; none at 0.2 in the tested set; 5 of 20 fresh structures at 0.2 | worse than predicted (0.1 to 2 %) |
| E1 | is the solver right | 300 random problems: 253 possible, 41 impossible, 6 not decided, no contradiction. 34 of the 41 "impossible" confirmed by z3 or codac, the other 7 undecided there | as predicted |
| E2 | degenerate cases | 19 of 21 right. Two called possible within the tolerance. 48 changes of order: no change of any answer | better on five equidistant points, worse on tolerance |
| E3 | how bounds widen along a chain | The main weakness; see the first figure | mixed: shared letters win only up to 20 atoms |
| E4 | rings, turning, handedness | All 2927 L residues recognised; planted D always seen by the sign and never by distances; cis and trans come out as two separate islands; flat cyclohexane excluded only when angles are written through directions | as predicted, but for the flat ring |
| E5 | real sites interrupted by R | 0 wrong; see the second figure | order along the chain says more than predicted (8 to 16 times the truth, not over 20) |
| E6 | a group looks as a whole | Correct. 45 times better than one atom looking, 670 times worse than all atoms apart | as predicted |
| E7 | weak contacts | 0 of 565 real contacts excluded. Pairs beyond 6 angstrom excluded: 0 % from bonds, 65 to 76 %, 88 to 94 % | as predicted |
| E8 | planted errors | At margin 0.2: atom moved by 0.5 angstrom caught in 87 %, by 0.2 in 1 %; bond longer by 0.3 in 93 %, by 0.1 never. Partial records of five atoms, one distance wrong by 2: 73 % caught when the rest is known within 0.1, 30 % within 0.3, 10 % within 0.5. Right records rejected: 0 of 225 | weaker than predicted at a safe margin |
| E9 | one atom, as in da Rocha et al. | Never lost the true place; at most 3 arcs, so a finite list of intervals is enough. Circle left: 17 to 20 % with exact neighbours, 20 to 24 % within 0.1, 36 to 43 % within 0.5 | as predicted; better at 0.5 |
| E10 | both matrices in one record | Order, turning, mirror, one letter `n` in three places, opposite cells: all behave. Renumbering 40 records four ways: no contradiction, one record decided in one order and undecided in another. Merging never excluded a true record and lost 8 of 10 impossibilities | as predicted |

![Bounds along a chain](figures/chain_bounds.png)

**Bounds along a chain.** Left: how far the ends can really move apart or together. Right: how much wider the proved bounds are. Small marks are single chains, lines join medians of five shapes. Lengths are uncertain by 0.02 angstrom or so and angles as well. The true range was found by searching from inside, so it may be a little wider and the ratios a little smaller.

![Knowledge and width](figures/site_knowledge.png)

**Upper bounds in real sites against what the record knows.** *In HIV protease 3016 of 5819 pairs join two chains and have no bound at all in the first three stages; they are left out of its first three medians.

## How far to trust these results

- **Impossible** was attacked from two sides. The flat ring: codac agrees in three ways of writing it, and 400 searches from random starts came no closer than 0.04 to 0.20. For real sites every true structure was tested against every bound. Seven "impossible" of E1 rest on our solver alone.
- **Possible** always comes with coordinates, checked by substitution within 0.0000001.
- **Twice from a clean start:** all nine files of results agree value for value, times of running apart; the solver was built again and the calibration ranges computed again. A first comparison failed for E8b and part of E10 (shared random numbers, my slip); both were repaired and run twice more.
- **Weak tests, by their own construction.** The mirror image has the same distances by definition, so "distances do not see the hand" had to come out. The test that splitting a group never widens follows from addition alone. The planted D residue was made by reflection, so its sign had to change; what was learnt there is that all 2927 real residues stay on one side with room to spare (signed volume 1.7 to 3.0).
- **The margin 0.2 was chosen after seeing the tested structures**; the 20 fresh ones were the check, and it failed on 5.
- **Not tested:** hydrogens; energy; nitrogen and carbon exchanged as seen by the matrix of pairs (needs hydrogens); nucleic acids; membranes.
- The second engine of E5 (semidefinite programming) works in floating point; its bounds are evidence, not proof.

## Deviations from the plan

- dReal cannot be built here; z3 took its place. z3 left 207 of 300 problems undecided and codac never says "possible", so the independent check is thinner for "possible".
- Added during the work: the second engine, a second way of writing angles, 20 fresh structures.
- Cis and trans, the knot, turning, merging and exchanged atoms were written last, after the other results were known.

## To run again

`./run_all.sh folder`, about an hour on two processors, then `python3 compare_runs.py raw folder`. Structures come from RCSB; codes are in `PREDICTIONS.md` and `e8_e10.py`. Raw results: `raw/`. Calibration ranges: `data/ranges.json`.

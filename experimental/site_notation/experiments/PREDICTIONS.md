# Stress tests of the geometry matrix: predictions, written before any run

2 January 2027. Plan approved by the author. Nothing here is changed after the first run; results go to `REPORT.md`, failures to `GAPS.md`.

Three questions are kept apart in every experiment: **correct** (a real structure is never called impossible), **strong** (width of the bounds beside the truth; false records caught), **feasible** (time; share of "not decided").

**What would overturn the design**

- S1. A real structure called impossible by rules that it obeys: the method is wrong, not weak.
- S2. Two independent solvers disagree and the fault is not a slip in code.
- S3. With everything about a chain of 20 atoms known to ordinary precision (lengths, angles, turning angles within 5 degrees), the bounds on its ends are more than five times as wide as the truth in every variant of the method tried.
- S4. A fact of ordinary structural chemistry that no cell can hold.

**Methods tried.** T: distances only, tightened by the triangle inequality. C: coordinates, interval propagation with splitting. F: vectors seen from each atom's own axes, added along the path. All three use only what a cell may hold.

**Ranges** of bond lengths and of distances across one angle come from a calibration set of high-resolution structures, none of them tested: 1EJG, 3NIR, 1US0, 1GCI, 1IXH, 1IUA, 1MC2, 1R6J, 1UCS, 2DSX, 1N55, 1NWZ, 1YK4, 2PVE, 1X6Z, 1W0N, 1VB0. **Tested**: trypsin 3PTB, lysozyme 2VB1, HIV protease 3NU3, streptavidin with biotin 3RY2; from da Rocha et al. 1LFC, 1D1H, 1BA4, 1C56, 1MMC. An entry that cannot be fetched is named in the report, not replaced in silence.

## E0. Do real structures obey ranges taken from other real structures?

Expected: no, not all. Between 0.1 and 2 % of the distances of the tested structures lie outside the least-to-greatest range of the calibration set, because of errors and disorder in the deposited models. Widening by 0.05 angstrom brings it under 0.1 %, not to zero. Consequence: "impossible" can mean "the deposited model has a bad spot".

## E1. Solver against codac and z3

300 random problems with 4 to 6 points, half built to be possible. Expected: no contradiction. z3 leaves more than half undecided within its time.

## E2. Degenerate cases

Expected: right or "not decided" on all, never wrong. Not decided for: five equidistant points with exact distances, tangent shells, exactly flat figures. Order of rules changes time and not answers.

## E3. Chains of 5, 10, 20, 50, 100 atoms

- Turning free: the upper bound of T for the ends is within 10 % of the true maximum at every length. The lower bound is useless (close to the least distance of two atoms).
- Turning angles known within 5 degrees: T is much too wide, by more than five times from 20 atoms on, because it forgets direction. C is undecided or useless from about 10 atoms. F is the best and still grows faster than the truth, because errors of direction add up as if all went one way. I expect S3 to be a near thing; my guess is that F passes at 20 and fails at 50.

## E4. Rings, turning, handedness

- Cyclohexane: the flat ring is ruled out; chair and boat both possible; the two chairs are not separate islands (the ring flips through other shapes).
- Every L residue of the tested proteins has the sign of L; every planted D residue is rejected when the sign is written, none when only distances are written.
- Left against right helix: told apart with the sign of turning, not without.
- **Gap expected**: interlocked rings against separate rings, and a knotted against an unknotted chain, get the same record. Being linked is not a fact about pairs, triples or any fixed number of atoms.

## E5. Real sites interrupted by R

Stages: K0 number of atoms only; K1 order along the chain; K2 and the disulfide bridges; K3 and distances from three known atoms within 1 angstrom; K4 all distances in the site within 0.5 except one pair, which is to be predicted. Expected: always correct. Upper bound over the true distance, median: K0 over 100, K1 over 20, K2 over 5, K3 about 1.5 to 2, K4 1.1 to 1.3. So nothing useful is said of a real site until something is measured in space.

## E6. A group looks as a whole

Biotin in streptavidin. Expected: the region allowed for a ligand atom by one cell for the whole protein (one interval) is over 50 times the volume of the region allowed by all protein atoms at once when their places are known. A single cell for a group does not show the pocket. Limits from the count are correct and very weak.

## E7. Weak contacts

Nitrogen-oxygen pairs within 3.5 angstrom (contacts) and beyond 6 (not). Expected: no real contact ever excluded. Share of the far pairs excluded: under 5 % from the chain alone; over 70 % when the fold is known through distances of the alpha carbons within 1 angstrom; between these when only every fourth is known.

## E8. Planted errors

Expected to be caught: wrong hand always, if the sign is written; a wrong bond length from about 0.1 angstrom on; one atom moved by 0.5 angstrom in most cases, by 0.2 in a minority; nitrogen and carbon exchanged: rarely from geometry, mostly from the matrix of pairs. Right records rejected: none beyond E0.

## E9. One atom, as in da Rocha et al.

Expected: with the neighbours exact the region on the circle is at most 4 arcs in 95 % of cases and never more than 10, so a finite list of intervals is enough. With neighbours uncertain by 0.1 angstrom the region grows by less than a quarter of the circle; by 0.5 it is mostly lost.

## E10. Both matrices in one record

Expected to hold: renumbering, turning, order of rules; splitting a group never widens, merging never narrows; a smaller range for `n` never widens anything. Expected trouble: a cell of a group as written from R and the same as written from A can disagree without being noticed unless both are compared; an atom with one neighbour, or with its neighbours in one line, has no axes of its own, so F cannot start from it.

## Deviations from the approved plan, known now

- dReal cannot be built on this machine. z3 takes its place (its nonlinear solver is exact).

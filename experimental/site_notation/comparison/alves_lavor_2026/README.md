# Spheres and several spherical shells: three methods compared

Material for a future paper on the site notation, and an outside test for it. 2 January 2027.

**Question.** Two spheres with exact centres and radii meet in a circle. Several shells (exact centre, radius in an interval) are added. Is there a point that satisfies all, and between which bounds do the radii lie?

**Source of the method compared.** R. Alves, C. Lavor, "Computing sphere and spherical shell intersections with conformal geometric algebra", Phil. Trans. R. Soc. A 384, 20250101 (2026), [10.1098/rsta.2025.0101](https://doi.org/10.1098/rsta.2025.0101), open access, CC BY 4.0. Read in full.

| | Method |
|---|---|
| A | their Algorithm 1, written anew from the printed listing; and the same with its pairwise step repeated until nothing changes (our variant) |
| B | the answer itself, from the ends of arcs on the circle in closed form |
| C | ours: polynomial conditions narrow a box, what is left is split; "possible" only with a checked point |

Files: `compare.py` (all three; `python compare.py`), `results.json` (its output: 5000 random cases for each number of shells, seed 20270102), `ThreeShells.lean` (the example below, proved).

## Results

1. **Their example is reproduced** by A and by B: [4.2, 4.569], [6.023, 6.2], [7.722, 7.776], as printed.
2. **Meeting in pairs is not enough.** An example by hand: the circle of radius 1; three centres in its plane at distance 2 from its centre, a third of a turn apart; each shell from 1 to 1.84. Every two shells meet on the circle (at squared distance 3 from both centres). All three cannot: for a point of the circle the squares of the three distances add up to 15, and three times 1.84 squared is 10.16. Algorithm 1 returns [1.624, 1.84] three times, and repeating the pairwise step changes nothing. The absence of a common point and the meeting of each pair are proved in Lean.
3. Random cases:

| Shells | No common point | A gives intervals all the same | A repeated | C wrong | C not decided |
|---|---|---|---|---|---|
| 2 | 1599 | 0 | 0 | 0 | 1 |
| 3 | 3656 | 82 | 50 | 0 | 0 |
| 4 | 4495 | 11 | 0 | 0 | 0 |
| 5 | 4873 | 1 | 0 | 0 | 0 |

| Shells | There is a common point | A says "no intersection" | bounds of A exact | A repeated |
|---|---|---|---|---|
| 2 | 3401 | 0 | 3401 | 3401 |
| 3 | 1344 | 0 | 938 | 1262 |
| 4 | 505 | 0 | 309 | 500 |
| 5 | 127 | 0 | 80 | 126 |

("exact": within 0.00001 of B at every end.)

What follows: "no intersection" from A was right in every case here. Intervals returned by A do not show that a common point exists, and with three or more shells they may be wider than the exact ones, though the listing promises optimal values. With two shells A was exact throughout.

## What may and may not be said

- The comparison is on this one problem, with exact centres. A is faster in principle and works in any dimension; C was run in three dimensions only. Times are not compared: both are plain Python.
- A is our reading of the printed listing. Before this is published, compare with the authors' own notebooks (Dryad, [10.5061/dryad.rxwdbrvrh](https://doi.org/10.5061/dryad.rxwdbrvrh)) and write to them.
- The shares above depend on how the random cases were drawn and say nothing of molecules.
- A, B are floating point without rounding control; C rounds outwards. Only the example in point 2 is proved.

## A note on how this was checked

A first trial (3650 cases, 71 found) sampled points on the circle. The first version of `compare.py` then dropped every case with a common point by a faulty rule for ties, so that "never wrongly empty" was not tested in it; the rule was corrected and everything run again. The tables are from the corrected run.

# Gaps found by the stress tests

2 January 2027. Each gap has its smallest example and its cause: **format** (no cell can hold it), **solver** (a cell holds it, the method does not draw the conclusion), **data** (the numbers put into the cells), **code** (my slip). Gaps of the format are recorded and not repaired: the design is the author's. The lines "possible way out" are Claude's suggestions and nobody has agreed to them.

## The author's answers (2 January 2027, after reading the results)

- **F2 withdrawn.** Not a gap: a site belongs to one molecule (the specification already said so). Two molecules are two sites and two data points; their interaction is described separately.
- **F5 withdrawn.** Atoms are not merged; known ones are taken out of a group.
- **D1 is a fault of these experiments and not of the format.** "Impossible" will not be declared from margins or gathered ranges. Every "impossible" below that rests on such a range (E0, E0b, E7, E8, and the lengths in E3 to E5) holds only under the condition that the lengths lie in that range.
- **Impossibility is to be sought in both matrices and the columns together.** First example: `e12_both.py`. Ends of a group 15 angstrom apart, one atom of it within 3.5 of a point 12 to the side, 10 pairs inside the group. Pairs alone: possible. Geometry alone: possible. Together: impossible unless the mean bond is at least 22.67 / 12 = 1.889 angstrom. The length is a letter; no threshold is used. It assumes that n atoms in one piece need n - 1 pairs, which a pair shared by three atoms breaks (boranes): allowing that, the condition falls to 1.031.

## Format

**F1. Linked and knotted.** Smallest example: two rings of 30 atoms, once interlocked (linking number 1) and once side by side (0). The same record holds both: distances inside each ring, and "between rings 3 to 96 angstrom". The same for a trefoil knot and a plain ring of 60 equal steps. Being linked is a fact about the whole curve and not about any fixed number of atoms. When every distance is written narrowly the other shape is excluded, but the fact "linked" itself cannot be written. In proteins it matters for knots, for lassos, and for a chain threaded through a polymerase clamp.

**F2. Two molecules in one site.** HIV protease: aspartates 25 and 25' stand 2.82 angstrom apart and belong to two chains. A record is one molecule, so this active site, the best known of its kind, is not one record. 3016 of its 5819 pairs have no upper bound until something is measured in space, because no bonded path joins them. The same for every ligand in its site. It was agreed earlier that weak contacts are not written in the cells of pairs; what is missing is whether columns may come from two molecules.

**F3. One cell for a group hides the pocket.** Biotin in streptavidin: region allowed for a ligand atom, as seen by

| how R is written | cells | region, cubic angstrom |
|---|---|---|
| one atom of R looks | 1 | 340 583 |
| all of R as one group looks | 1 | 7 509 |
| two pieces of chain | 2 | 881 |
| pieces of ten residues | 25 | 52 |
| single residues | 243 | 20 |
| single atoms | 1 814 | 11 |

Looking from the whole of R at once (rule 9) gains a factor of 45 over one atom. It is still 670 times too wide. Here the places of R were known; the loss comes only from saying one thing for many atoms. *Possible way out inside the format:* split R into pieces, which the format already allows. Ten residues a piece are nearly enough.

**F4. Atoms with no axes of their own.** An atom with one neighbour (a carbonyl oxygen, a methyl carbon) cannot tell left from right by its own bonds: 29 to 31 % of the heavy atoms of the four proteins. Its row can hold distances, and directions only with letters borrowed from its neighbours' rows. Letters are shared across the whole record, so this is allowed; the specification does not say it.

**F5. Merging loses.** Of 10 records of five atoms that were impossible with two atoms written apart, 8 became possible when the two were written as one group. Never the other way round in 80. This is the price of a group and not a fault, but a reader has to know it: "possible" for a group is weak.

## Data

**D1. No margin is both safe and sharp.** Lengths from 17 very precise structures, used as they are, call 20 of 20 other real structures impossible. Widened by 0.2 angstrom they still reject 5 of 20 (5PTI, 2LZM, 4HHB, 1BRS, 2ACE), by 0.3 two of 20 (4HHB, 1BRS). The worst is in haemoglobin 4HHB: proline 58 of chain D has a bond 1.22 angstrom outside the range. These are old or local faults of the deposited models. So *"impossible" is a statement about the record, not about nature*: it may mean that the model has a bad spot.

At the margin that is nearly safe (0.2) small errors pass unseen:

| planted error | margin 0 | 0.05 | 0.1 | 0.2 |
|---|---|---|---|---|
| atom moved by 0.2 | 93 % | 80 % | 54 % | 1 % |
| atom moved by 0.5 | 99 % | 99 % | 96 % | 87 % |
| bond longer by 0.1 | 89 % | 58 % | 3 % | 0 % |
| bond longer by 0.3 | 97 % | 100 % | 100 % | 93 % |
| O and N of Asn, Gln exchanged (79) | 76 | 8 | 1 | 0 |
| ring of histidine turned over (15) | 14 | 7 | 1 | 0 |

*Possible way out:* intervals by kind of bond with a source for each, instead of one margin for all; and the quality of the structure named beside the record.

**D2. Length does not tell a double bond from a single one.** C=O 0.996 to 1.306, C-O 1.337 to 1.493: a gap of 0.03 angstrom, gone with any margin from 0.05. The lower end 0.996 is itself an outlier of a deposited model. So the two matrices hardly check each other through lengths.

## Solver

**S1. Local knowledge does not fix the far end of a chain.** The widest gap found, and mostly not a fault of the method: with every length, angle and turning angle of 20 atoms known, the turning within 5 degrees, the ends may really be anywhere within 4 to 10 angstrom; within 20 degrees, 13 to 19. On top of that the proved bounds are wider than the truth: median 3.0 times at 20 atoms, 6.0 times for the stretched chain (over the limit of 5 set in advance), up to 9.4 times at 50 atoms with turning known within 1 degree. No single method is best: shared letters for short chains, distances for long loose ones, a ball for long stiff ones.

**S2. Cutting boxes stops at about six uncertain atoms.** Smallest example: six atoms of a real site, all distances but one within 0.5. Proved width 7 to 9 angstrom; found possible 2.7 to 6. The same record under another engine (semidefinite programming, which looks at all atoms at once): 5.4 to 7.0 with 6 atoms, 3.5 to 4.0 with 12, 3.0 to 3.2 with 24. The format held the answer and the first engine did not find it. The second engine works in floating point and gives no certificate yet; for a proof its dual answer would have to be checked exactly.

**S3. An angle written through distances forgets.** Cyclohexane, angles within 4 degrees, lengths within 0.02: the flat ring comes out possible. Written as a product of directions, `r·s = cos(a)·|r|·|s|`, it is proved impossible (also by codac). At 8 degrees: not decided. Two ways of writing one fact are not equally strong, so the specification has to say which one to use.

**S4. "Possible" is up to a tolerance.** Two spheres of radius 1 with centres 2.000000001 apart were called touching; five points at mutual distance 0.000001 were called possible. An example is accepted when every rule holds within 0.0000001. "Impossible" has no such weakness. Far below anything in chemistry, but in Lean a "possible" needs an exact example.

**S5. A count alone says almost nothing.** 1814 atoms: the protein is 57 angstrom wide, the limits from the count are 6 and 4079. Upper bounds on distances in the site are 173 to 483 times the truth.

## Code: my slips, found and repaired

- Bounds of turning chains used the wrong angle and too large a least distance; E3 was rerun whole.
- The reader of structures mixed alternative places of one atom; disulfide bridges were not bonds.
- A square root of a tiny negative number stopped E1 after 23 minutes.
- Chain B of HIV protease is numbered from 101.
- The bound "across one atom" of the knot test was 0.01 angstrom too strict.
- Two scripts started together compiled the solver into one file and one of them stopped; the build is now put in place in one step.
- E8b and one part of E10 drew new random records at each run, so two runs disagreed by up to 20 points. Each record now has its own seed.
- Cis and trans, the knot, turning, merging and exchanged atoms were promised and at first not written; they are in `e11_rest.py`.

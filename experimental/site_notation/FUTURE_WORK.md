# Future work on the site notation

Ideas that are not to be lost. Nothing here is part of the format; the format is in `SPEC.md`. Each entry says whose idea it is and what state it is in. Started on 2 January 2027.

## 1. Decided in discussion, not yet in the specification

- **Three levels, not to be confused** (author). A *value* is a polynomial in the formal symbols. The *domain* of a cell is a list of intervals of values. The *rules* of chemistry and physics tie the domains of different cells together and cut away what is impossible. The rules need not be linear; "polyhedron" is the right word only where they are. Working name for the whole: a constraint network.
- **A second matrix for geometry** (author). It is allowed, with the same size and the same column identifiers as the matrix of electron pairs. This relaxes the earlier rule "column identifiers and one matrix, nothing else". The condition he set: it must pay for itself, by letting weak interactions follow from geometry and the kinds of atoms.
- **Weak interactions are not written in the cells of shared pairs** (author).

## 2. What a cell of the geometry matrix holds (settled: see SPEC section 12; kept for the reasons)

The author objects to distances alone and wants direction to be part of what is written. The objection has a hard reason: distances do not tell a molecule from its mirror image, so direction can be computed from them only up to that choice.

Candidates (analysis by Claude, not decided):

| A cell holds | For | Against |
|---|---|---|
| a distance | does not depend on how the molecule is turned | blind to mirror images; no direction |
| a vector from one column to the other, in one common frame | direction and mirror form included; going round is a linear rule, (i to k) = (i to j) + (j to k) | the numbers depend on how the molecule is turned, so a rule for fixing the frame is needed; for a flexible molecule no common frame is natural |
| a vector as seen from the column's own frame | direction and mirror form included; does not depend on how the molecule is turned; turning about a bond is local | the cells (i, j) and (j, i) differ; the rule for going round needs rotations; an atom with fewer than two neighbours not in one line with it has no frame of its own |

A vector would be one value of the existing kind: a point of a space with three coordinates, as the kind of an atom is already a point (protons, neutrons).

To settle: groups of unknown atoms (the cell would be a region that holds every atom of the group); what fixes a frame; how a record is compared with another (equal up to turning and moving, but not up to reflection).

### 2.1 The cell as a region of space (author, 2 January 2027)

The author's idea: for a group of atoms of which only the number is bounded (say more than 10 and fewer than 100), do not write one distance, nor as many distances as there are atoms, but the region of space in which its atoms may be. It starts as "a ball turned inside out": all of space except the small ball that our atom takes up. It shrinks from outside, first to the greatest length the molecule can have, and then to ellipsoids as more is known. The atom may be on one side of the group, on the other, or in the middle of it.

Notes by Claude, not decided:

- As a rule: for every atom x of the group, x lies in D. The number of atoms is not needed to write it. A single known atom is the case in which D is small.
- The inside-out ball is |x|^2 >= r^2, the outer limit |x|^2 <= R^2: polynomial rules of degree two. R follows from the count: for a connected group bonded to the atom, R = (longest bond) x (number of atoms).
- Ellipsoids do arise by themselves. If an atom lies on a chain of total length L between two known atoms P and Q, then |x - P| + |x - Q| <= L, which is an ellipsoid with foci P and Q. For an atom on a side branch the branch must be added to L.
- Two kinds of statement are needed: "every atom of the group is in D" and "at least one atom of the group is in E". The second comes from the first matrix: a pair shared with the group means that one of its atoms is within a bond length.
- The count limits the region from below: many atoms do not fit into a small one (the number grows as the cube of the size).
- "On one side" needs a reference. With one known atom it can be said that all atoms of the group lie in some half-space, the direction being an unknown; relative to R it can be said that the group and R lie on opposite sides.
- Level II fits: a distribution over D is a density of the group in space.
- To be checked before any claim of novelty: domains of single, known atoms with excluded regions in constraint programming for proteins (PSICO), and shape envelopes from scattering experiments. Not checked: whether a region was used for a group of unknown number inside such a matrix.

## 3. Levels II and III: distributions over shapes

Brought in by the author on 2 January 2027 from a text he collected; the formulas are from that text.

- **Level I**, the set of admissible geometries: `Omega = { q | C_1(q), ..., C_m(q) }`, where `q` is a geometry and the `C_i` are constraints. This is what section 2 is about.
- **Level II**, a distribution on it: a probability measure `mu` in `P(Omega)`. It says how likely each region of shapes is.
- **Level III**, the set of admissible distributions: `M`, a subset of `P(Omega)`. The exact distribution may itself be unknown, so what is kept is the set of those still possible. The mathematics exists: imprecise probability; the set is called a credal set (the text points to the Stanford Encyclopedia of Philosophy, plato.stanford.edu; not opened yet).

| What is known | How it is represented |
|---|---|
| an exact value | a set of one element |
| only an admissible interval | a set of values |
| an exact distribution | one probability measure |
| something about the distribution | a set of probability measures |

Guaranteed bounds on the probability of an event A: the lower is the infimum of `mu(A)` over `mu` in `M`, the upper the supremum. They extend the present question `bounds()`.

Why it fits: level III repeats the idea of the whole notation, a set of what is still possible, one level up.

Requirement it puts on level I now: a cell must be able to carry a distribution later. For a part that turns about a bond, the natural thing to distribute is a direction or an angle and not only a distance.

Cautions (Claude): a distribution depends on temperature, solvent and the like, so these conditions must be written with it; it is a property of the molecule in its surroundings and not of the molecule alone. Without such data the bounds are often 0 and 1.

## 4. Weak interactions from geometry

- The region of geometries in which a hydrogen bond is possible, `Omega_HB`: conditions on distances and angles. Questions: is it empty; does it hold all admissible shapes; with level II, `mu(Omega_HB)`; with level III, its bounds. Whether the bond does form, and how stable it is, needs energy as well.
- The four components of SAPT (electrostatics, exchange, induction, dispersion) as a checklist of what a record must supply.

## 5. Methods

- Interval constraint propagation with splitting of boxes; refutations checked by the Lean kernel. See `RELATED_WORK.md`.
- Limits between two groups of unknown size (`3nm`) and inside one (`n` squared) are not imposed by the prototype: it answers "no upper limit".
- Every bound used for a statement of impossibility must err on the wide side and carry its source.

## 6. Small items

- A guard test: ethylene glycol in two positions is one record.
- Energy: whether the format needs it.
- The name of the format.

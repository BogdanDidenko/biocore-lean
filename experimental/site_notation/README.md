# Site notation: a draft data type (experimental)

**Status: a temporary structure on a branch.** A Python prototype of a notation discussed by the author of the library on 29 and 30 December 2026. It is not part of the library, is not imported by any Lean file, proves nothing, and may be deleted or rewritten. Nothing in `BioCore/` or `BioCoreMaterial/` depends on it. Some of its tests fail on purpose of honesty: see "Tests".

**`SPEC.md` is the specification**: what can be written in every combination, what each record means, what can be asked, and what cannot be said at all. Read it to learn the limits of the notation; this file is the overview.

## In one paragraph

**This is a format for describing a site: a part of one molecule by which the molecule can interact with others.** A record of the format has columns, each a group of atoms (a known atom is a group of one; R is the atoms of the molecule outside the site; other groups are atoms of the site not known one by one), a matrix of electron pairs over the columns (off the diagonal the pairs two columns share, which are the bonds; on the diagonal the pairs a column keeps to itself), and one type of value throughout: a number where something is known exactly, an expression in parameters with constraints where it is not. Charge is not written; it follows from the matrix. The interaction of two sites, a reaction or a binding, is **not** in the format; it is the next level above it.

A record stands for one molecule: several separate molecules are several records.

Not in the format yet: shape in space, weak contacts, energy.

## Terms, to avoid confusion

| Term | Whose it is | In this draft |
|---|---|---|
| **site** | one molecule | the unit the format describes |
| binding site (IUPAC Gold Book, [doi:10.1351/goldbook.B00649](https://doi.org/10.1351/goldbook.B00649)): a region of a molecular entity capable of a stabilising interaction with another; the typical interactions named there are hydrogen bonding, coordination and ion-pair formation | one molecule | a site that interacts by weak bonds |
| functional group (IUPAC Gold Book, [doi:10.1351/goldbook.F02555](https://doi.org/10.1351/goldbook.F02555)): an atom or group of atoms with similar chemical properties in every compound where it occurs, on a relatively unreactive backbone | one molecule | a site that interacts covalently; the backbone is the group R |
| active site of an enzyme | one molecule | a site that does both |
| reaction centre, as in reaction databases and atom-mapping software (Chen, Chen and Taylor, WIREs Comput Mol Sci 2013: the part of a reaction that undergoes changes) | **one reaction**, across all the molecules taking part | not the unit of the format; its part lying in one molecule is a site of that molecule |

The word "site" is used, and not "binding site", because in chemistry "binding site" is read as weak interactions only and "functional group" as covalent ones only; the format is meant for both under one name. Earlier notes of this work, and some names of tests, say "reaction centre" where "site" is meant.

## What it is for

The library states laws over a matrix whose columns are whole species. Questions about where an atom goes (a labelled oxygen, a functional group, a binding site) need a description below the level of a species, and such a description is almost never fully known. This draft is one notation that holds what is known exactly and what is not known in the same form.

## The form

A **site** is a part of one molecule by which the molecule can interact (a functional group, a binding site), taken by itself, before any interaction. It is not the per-reaction "reaction centre" of reaction databases. An interaction is a meeting of two sites and is not part of the type.

A site has two parts.

**1. Columns and the matrix of bonds.**

A column is one record:

```
{ "types": [ {"protons": ..., "neutrons": ...}, ... ],  "count": ... }
```

read as: `count` atoms, each of one of the listed types.

- A type is the pair (protons, neutrons). The element follows from the protons, the isotope from the neutrons. Each may be a number or an interval. No atom has a name given by hand; a labelled atom is an atom whose type is a heavy nuclide.
- **An atom is a group of one**: one type, count 1. It is not a different kind of column.
- An unknown part is one or several columns with a count that is not 1, or not known, and with as many types as cannot be excluded; the whole set `NUCLIDES` (all atoms that exist) when nothing is known.
- The position of a column is its only identity and means nothing: two sites that differ by a renumbering of columns are the same site.
- There is no nesting: a column never contains columns.

The matrix is square over the columns and counts electron pairs. **The cell (X, Y) is the number of pairs shared between the atoms of X and the atoms of Y; the cell (X, X) is the number of pairs that stay inside X**: for one atom, the pairs it keeps to itself. The matrix is written out in full, zeros included. Electrons are written only here; the charge of an atom, a group or the whole follows from the outer electrons the atoms bring and the pairs in the matrix.

**2. One shared list of parameters and constraints.**

Every count and every cell is a number, or a number plus coefficients on letters. Letters are of two kinds, and the difference is the point:

| | Parameter | Formal symbol |
|---|---|---|
| stands for | something not known that could be found out | a share between 0 and 1 that is not a quantity of the notation (a pair smeared unequally over three atoms) |
| can be narrowed | yes, by bounds and constraints | no |
| a value that contains it is | a set of possible numbers | one exact value |

Parameters have bounds and may be required to be whole; constraints are linear equations and inequalities between them. The admissible values are the whole-number points of a convex polyhedron (a "constrained zonotope" when bounded). There is one type of value, for cells, counts and column headers alike: a subset of what is possible in a declared set. It is one entity: a set of points in a space over the polynomials with rational coefficients in the formal symbols (the rational numbers are a special case of these), described by linear constraints with some unknowns whole; a discrete set (the atoms, as points of the plane of protons and neutrons) is such a set that consists of separate points. Every kind of value has a declared set and a value is a subset of it: whole numbers from 0 for a count, numbers from 0 for a cell, and for the type of an atom the constant `NUCLIDES`, the finite set of pairs (protons, neutrons) that exist. There is no special word for "anything". A constraint may mention what the table says of the atoms of a column (their outer electrons, the places in their shells), so knowledge written while the element is still uncertain tightens by itself when the element is learned. **Parameters and groups are for ignorance only.** Where nature does not tell atoms apart (the two oxygens of formate) the values are exact and equal; where a pair is smeared unequally the values are expressions in a formal symbol, which cancels in everything that is counted.

## The two operations when something is learned

1. **Narrow**: add a constraint, or shorten a list of types. The shape of the record does not change.
2. **Split**: a column D gives a new column X and what remains of D, with
   - count(D) = count(rest) + count(X),
   - cell(D, Y) = cell(rest, Y) + cell(X, Y) for every other column Y,
   - cell(D, D) = cell(rest, rest) + cell(X, X) + cell(rest, X).

The reverse of a split is a **merge**: forgetting the difference between two columns. Merging the columns of one type gives one column per type: its counts are the formula, which is a column of the library's matrix, and its cells are the totals of bonds between kinds of atoms. Merging columns of different types goes further and forgets how many atoms of each type there are, because a column has one count. The finest record has every column a single known atom.

Both operations only shrink the set of possibilities, so a statement true of a coarse record is true of every refinement of it.

## What limits an unknown value

Something known completely needs no rule: an ion, a radical and a neutral molecule are written in the same way and differ in the numbers on the diagonal. Rules matter only where a value is a parameter, and then they are **constraints of the record**, each with its reason. No rule is switched on with a question; every question is asked of the record alone.

`site.knowing(...)` writes such constraints for four common statements:

- `PLACES`: an atom has no more pairs around it than its shell has places (one for H, four for C, N, O, F). The one statement that is a law.
- `OCTET`: every shell is full. Knowledge about a site; false of radicals.
- `NEUTRAL_ATOMS`: no atom carries a charge. Knowledge about a site; false of ions. With `OCTET` it gives the textbook number of bonds per element.
- `BOND_AT_MOST_3`: two atoms share at most three pairs and an atom keeps at most four.

## What the type does not hold

Decided as limits or not decided at all, as of this draft:

- mirror forms and cis/trans forms: two such molecules have the same matrix;
- weak contacts (hydrogen bonds, binding), which belong to the meeting of two sites;
- energy.

The atoms of the molecule outside the site are the group R; a bond that leaves the site is a cell between an atom and R. When R is empty it is not written (SPEC.md, 3.4).

## Tests

The design has gone through six rounds. In each, the tests were written and committed **before** the implementation, together with predictions in `tests/PREDICTIONS.md` of which tests would pass. They come from two sources:

- **Textbook facts** (`tests/test_textbook.py`, `tests/test_beyond.py`): statements of general chemistry written down first, then asked of the type. `test_beyond.py` holds facts the type is known not to express; they are ordinary tests, not marked as expected failures, so that a red line stays red.
- **Real compounds** (`tests/test_chebi.py`): a random sample of ChEBI entries (fixed seed, list frozen in `tests/chebi_sample.json`), where the reference values are computed by RDKit, an independent program, and not by the author of the tests.
- `tests/test_operations.py` checks the algebra of split and merge.

A failing test is a finding about the notation and is left as it is. `tests/RESULTS.md` records what happened in each round. A test is changed only when the author of the library changes the design, and then before the implementation.

Run with `python -m pytest experimental/site_notation/tests` (needs `numpy`, `scipy`, `rdkit`, `pytest`).

ChEBI data are licensed CC BY 4.0 (https://www.ebi.ac.uk/chebi/).

# Site notation: specification of the draft

This file says exactly what the notation is at this commit: what can be written, in every combination, what each record means, what can be asked of it, and what cannot be written at all. It describes the draft as it is, not as it is hoped to become. Where the Python prototype does less than the notation allows, section 11 says so.

Reading order for someone who wants the limits: section 3 (what a record means), section 4 (the three kinds of "no answer"), section 5 (every combination), section 9 (the meeting of sites), section 10 (what cannot be said).

## 1. Words

- **Atom**: one nucleus with its electrons. Its **type** is the pair (protons, neutrons).
- **Outer electrons**: the electrons of an atom that take part in chemistry. A neutral atom brings a fixed number of them, given by its element (H 1, C 4, N 5, O 6, ...). Inner electrons are never written.
- **Pair**: two outer electrons. Two atoms that share a pair are bonded once; an atom may also keep pairs to itself.
- **Picture**: a complete, exact description of **one molecule**: a finite set of atoms, the type of each, for every two atoms the pairs they share, and for every atom the pairs it keeps. Every atom can be reached from every other along shared pairs. A picture has no unknowns.
- **Site**: a part of one molecule by which the molecule can interact with others, and the record of the notation that describes it. A record stands for a set of pictures (section 3). A binding site and a functional group, in the senses of the IUPAC Gold Book, are sites; the per-reaction "reaction centre" of reaction databases is not (the README has the table of terms with references).
- **Interaction**: a reaction or a binding: a meeting of sites. It is the level above a site record and is written as the sites that meet and one more table of pairs (section 9).
- **Column**: one entry of a site: some atoms described together.
- **Value**: there is one type of value, for every cell, every count and every column header: **a subset of what is possible in a declared set**. A known value is a subset with one element; learning something means that fewer elements remain. It is one entity throughout: a set of points in a space over the polynomials with rational coefficients in the formal symbols (section 2.3); a discrete set is such a set that happens to consist of separate points. Numbers are written as expressions, a constant plus coefficients on letters; a value with parameters is the set of numbers it takes as the parameters range over their sets.
- **Letter**: either a **parameter** or a **formal symbol** (section 4). Never both.

## 2. What is written

### 2.1 Grammar

```
site        = columns, pairs, parameters, constraints, symbols
columns     = list of column                      (any length, including 0)
column      = { types, count }
types       = NUCLIDES  |  list of type  |  list of pairs [protons, neutrons]     (a subset of NUCLIDES)
type        = { protons: range, neutrons: range }
range       = whole number  |  [lo, hi] with whole lo <= hi
count       = value                               (no formal symbol)
pairs       = square matrix of value over the columns, written in full, symmetric
value       = { const: number, terms: { letter: number, ... } }     (one type; with no terms it may be abbreviated to the bare number)
parameters  = { name: set }
set         = list of [lo, hi] with lo <= hi        (finitely many intervals; an interval may be one point)
            |  NATURALS  |  NONNEGATIVE            (named constants, where no finite list can do)
constraints = list of { terms: { parameter or mention: number }, rel: "==" | "<=" | ">=", value: number, because: text }
symbols     = set of names
mention     = outer@i | room@i | floor@i        (what the table says of the atoms of column i, in total; section 7)
```

In the prototype these are the Python objects `Site`, `Column`, `Type`, `NUCLIDES`, `NATURALS`, `NONNEGATIVE`, `interval(lo, hi)`, `points(...)`, `steps(lo, hi)`, `aff(const, letter=coefficient, ...)`, `Param`, `Constraint`; the matrix is the argument `bonds`. There is no reader or writer of files yet (section 11).

### 2.2 Rules a record must satisfy (checked by `problems()`)

1. The matrix is square over the columns.
2. Cell (i, j) equals cell (j, i).
3. A count written as a number is a whole number from 0 up. A count contains no formal symbol.
4. A cell without parameters is not negative, for any value of its formal symbols.
5. If the count of a column is the number 0, every cell of its row, the diagonal included, is the number 0.
6. Every letter that appears is declared, as a parameter or as a formal symbol and not as both.
7. The columns not written as empty do not fall into separate pieces, two columns counting as joined when their cell is not the number 0. (A site belongs to one molecule. A group column is taken to hold together inside; whether it does is not known.)

### 2.3 The sets of values

Every kind of value has a declared set, and a value in a record is a subset of it: one element when the thing is known, the whole set when nothing is known, anything between as knowledge allows. Narrowing is always the same step: passing to a subset. Some of the sets are mathematical, some are constants of the library.

| Value | Its set | Kind |
|---|---|---|
| the count of a column | `NATURALS`: whole numbers from 0 | mathematical |
| a cell | `NONNEGATIVE`: numbers from 0; and expressions in formal symbols | mathematical |
| a formal symbol | the interval from 0 to 1 | mathematical |
| the number of protons | `ELEMENTS`: whole numbers from 1 to 118 | constant of the library |
| the type of an atom | `NUCLIDES`: the pairs (protons, neutrons) that exist | constant of the library |

`NUCLIDES` is a finite table with a named source (`site_notation/nuclides.json`: 2939 pairs, exported from the Python package periodictable 2.1.0, which follows the AME 2020 mass evaluation). It is a fact about what is known today, not a law, and so is 118. `NATURAL` is its subset of 286 atoms found in nature; "only natural isotopes" is knowledge and is written by narrowing to it.

The type of a column is a subset of `NUCLIDES`. It may be written as a list of pairs, as the constant, or as a box `{protons: range, neutrons: range}`, which is shorthand for the atoms of `NUCLIDES` inside the box. However it is written, it is the same set: `{8, [8, 10]}` and the list of oxygen-16, -17, -18 are equal. A set with no element (an oxygen without neutrons) is rejected.

There is no word for "anything": "nothing is known" is the constant `NUCLIDES`, and because it is a finite set, every bound can still be computed (five atoms of which nothing is known have between 5 and 590 protons).

**There is one entity, not two.** The numbers of the notation are the polynomials with rational coefficients in the formal symbols. The rational numbers are a special case of them (the polynomials without letters), not a second kind of number: `3`, `5/2` and `2 - t` are elements of one set, and nothing in the notation treats them differently. Every value is a set of points in a space over these: one coordinate for a count or a cell, a pair (protons, neutrons) for the type of an atom. Such a set is described by linear constraints with rational coefficients, with some unknowns required to be whole. A polynomial is not negative when it is not negative for every value of its symbols between 0 and 1, and it is whole when it has no letters and is a whole number; for the polynomials of degree one that occur, both are again linear conditions on their coefficients. A discrete set is not another kind of thing: it is a set that consists of separate points, obtained from the continuum by keeping only those points. `NUCLIDES` is a finite set of points of the plane of protons and neutrons; "nitrogen or oxygen" is two of them; "carbon or oxygen, not nitrogen" is two others, and that they are not neighbours changes nothing. Nothing about "discrete" or "continuous" is declared anywhere; the only condition of that sort is "whole", which the parameters already have.

**The set of a parameter is a finite list of intervals.** An interval may be one point, so discrete values are intervals that hug them from both sides, and no separate notion of "whole" is needed:

| Meant | Written |
|---|---|
| 0 or 1 | [0, 0], [1, 1] |
| a whole number from 0 to 4 | [0, 0], [1, 1], [2, 2], [3, 3], [4, 4] |
| anything from 0 to 4 | [0, 4] |
| one pair, one and a half, or two | [1, 1], [1.5, 1.5], [2, 2] |
| a single bond or less, or a triple bond or nearly | [0, 1], [2.5, 3] |

The type of an atom is the same thing in the plane of protons and neutrons: `NUCLIDES` is a finite list of points; "carbon or oxygen, not nitrogen" is two of them. The set a record stands for is then a finite union of polyhedra, which is closed under what is needed: adding knowledge (intersection), alternatives (union), looking at one value (projection).

Two sets cannot be listed as finitely many intervals because they have no end: the whole numbers from 0 (the number of atoms of a group of which nothing is known) and the numbers from 0. They are the named constants `NATURALS` and `NONNEGATIVE`, fixed once, like `NUCLIDES`. A bound, when one is known, is written as a constraint, or the constant is replaced by a list.

Every property of an element (its outer electrons, the places in its shell) is a number attached to its point, so a constraint on cells may mention it (section 7), whatever the set is, and it tightens by itself when the set shrinks.

A column of several atoms has the same kind of value: a subset of `NUCLIDES`, each atom being one of its elements. What the table says of the column is then a sum over its atoms, which is fixed by how many atoms of each element it holds. Those numbers are not written in the record; they are unknowns like any other and can be asked for (`element_count_bounds`). An atom is the case of one: exactly one of them is 1.

### 2.4 When a group is written

A column with a count other than 1 exists only where something about its atoms one by one is not known: their number, their kinds, or which of them holds which pair. Three hydrogens each known to share one pair with a carbon are three columns, not one column with count 3; merged, the record would no longer say that each has one bond. A column of an exact type and exact count is the record of a formula: the atoms are known, their bonds one by one are not.

### 2.5 What is not written anywhere

Names of atoms; an order of atoms; which atoms are neighbours in space; charges; energies; time. The position of a column in the list is an address and nothing else.

## 3. What a record means

### 3.1 The matrix

**The cell (X, Y), for two different columns, is the number of pairs shared between the atoms of X and the atoms of Y. The cell (X, X) is the number of pairs that stay inside X**: the pairs its atoms keep to themselves and the pairs they share with each other.

For a column that is one atom the diagonal cell is the number of pairs the atom keeps (its lone pairs). An unpaired electron is half a pair.

Electrons are written only here. They are a matter of connections, so they are in the matrix and not in the record of a column.

### 3.2 The admissible parameter values

An assignment of numbers to the parameters is **admissible** when:

- every parameter is in its set: in one of its intervals, or in its named constant;
- every constraint holds;
- every count is in `NATURALS`;
- every cell is not negative;
- every cell in the row of a column whose count is written as the number 0 is 0;

and a condition that contains formal symbols holds **for every value of the symbols between 0 and 1**: an equality only if the symbols cancel in it.

The admissible assignments form a finite union of polyhedra (one for each choice of an interval for each parameter), cut by the two named constants where they are used. Nothing outside the record takes part: there is no rule that is switched on with a question. What limits an unknown value is a constraint of the record (section 7). If no assignment is admissible the site stands for nothing. A site with no parameters has exactly one assignment, the empty one.

### 3.3 The pictures a site stands for

A site **admits** a picture when there are an admissible assignment and a way to distribute the atoms of the picture over the columns such that, for every column X:

- X receives exactly count(X) atoms;
- every atom in X is an element of the set of atoms of X (section 2.3);

and for every two columns X, Y:

- the pairs shared between the atoms in X and the atoms in Y sum to cell (X, Y);
- the pairs kept by the atoms in X, plus the pairs shared between atoms both in X, sum to cell (X, X).

Three things follow at once:

- **A column says how many atoms and of which kinds; it does not say how many of each kind** when it lists several types or a range of protons.
- **A cell that involves a column of more than one atom is a total.** It does not say which atom of the column holds the pair, nor, on the diagonal of a group, whether a pair is kept by one atom or shared by two.
- **A record stands for one molecule only.** Several separate molecules (the two ions of a salt, a compound and its water of crystallisation, a dimer) are several sites, never one record.

### 3.4 A site belongs to one molecule: single atoms, the group R, other groups

**A site is a part of one molecule by which that molecule can interact**: a functional group, a binding site. It exists whether or not anything interacts with it, and the same site serves every interaction the molecule can enter with it. An interaction is a meeting of two sites, that is, of two records; it is not part of the type. (The part of a reaction centre that lies in one molecule is a site of that molecule.)

The columns of a site have three roles. They are written in the same way; the role is what the column is used for.

- **Single atoms**: the atoms of the site that are known.
- **The group R**: the atoms of the same molecule outside the site. A pair shared between an atom of the site and an atom outside it is a cell between that atom and R. What is inside R, and how many atoms it holds, may be entirely unknown: its type is then the whole set `NUCLIDES` and its count and its diagonal cell are parameters. **When R is empty it is not written.**
- **Other groups**: atoms that belong to the site but are not known one by one. They are written with whatever is known of them.

| Case | Single atoms | R | Other groups |
|---|---|---|---|
| the whole molecule is the site | all its atoms | empty, not written | none |
| the site is known completely, the molecule is larger | all atoms of the site | present; the bonds that leave the site go into it | none |
| the site is not known completely | the known atoms of the site | as the case requires | present, with the detail available |

Two parts of a site that are not bonded to each other are one site when the molecule joins them outside the site, which is written as bonds from both into R; with no R they are two separate pieces and the record is rejected. Whether R connects two atoms of the site, and whether it is one piece or several, is not said. Nothing in a record marks which group column is R.

### 3.5 Charge

Charge is not written. It follows:

- **of a column**: the outer electrons its atoms bring, less two for every pair on its diagonal and one for every pair it shares with another column. For one atom this is the formal charge of the textbooks. It is bookkeeping: a shared pair is counted half to each side.
- **of everything written**: the sum over the columns. When the record is a whole molecule (R empty) this is the charge of the molecule, which is a physical quantity and a whole number. When R is present and unknown, it is not known, and that is all that can be said.

A column whose element is not known has no computable charge.

### 3.6 Sameness

Two sites written without parameters are the same site when one becomes the other under a renumbering of columns (columns with count 0 ignored) together with a reading of the formal symbols of one as those of the other, each taken as it is or as its complement (`t` or `1 - t`). For sites with parameters no notion of sameness is defined.

## 4. Three kinds of "no answer", and what each is written with

| | Example | Written with |
|---|---|---|
| **We do not know, and it could be found out** | the isotope of an atom; the size of R; which of two bonds broke | a **parameter** with bounds and constraints, or a **group**. The record stands for a set of pictures; knowledge narrows it. |
| **Nature does not tell them apart** | the two oxygens of the formate ion; the six ring bonds of benzene | **exact numbers**, equal for the atoms concerned (1.5 pairs shared, 2.5 kept). The record is one picture; that the atoms are interchangeable is read from its symmetry. |
| **The unit of the notation is coarser than the world** | a pair smeared unequally over O, C and N in an amide | an **expression in a formal symbol**: C-O `2 - t`, C-N `1 + t`, kept by O `2 + t`, kept by N `1 - t`. The record is one picture. |

The rule: **parameters and groups are for ignorance only.** They are the tool for narrowing, and are not used for what cannot and need not be narrowed.

A **formal symbol** is a letter that stands for a share between 0 and 1. It has no bounds to tighten and no constraints. A value that contains one is exact knowledge in a richer set of values (numbers are the expressions without letters). Because everything the notation counts is a sum, the symbol cancels: around each atom, in the total of pairs, in the charge of the whole. A condition in which it does not cancel fails. Equal shares are written as numbers where symmetry requires them; a symbol is used only where the shares are unequal.

Fused rings show why equal shares are written only where symmetry requires them. Naphthalene with one and a half pairs on every ring bond would put four and a half pairs around each of the two carbons the rings share, and the record is rejected (no room in the shell). With one formal symbol it is right for every value of the symbol: ring bonds `2 - t/2` and `1 + t/2`, the shared bond `2 - t`; four pairs around every carbon and 24 pairs in all. The numbers that the three Kekule drawings average to (5/3 and 4/3) are the record at `t = 2/3`, one model among those the symbol spans (`test_fused_rings`).

Two drawings of one molecule (the two Kekule drawings of benzene) are not two possibilities and are not written as a parameter. The first round of this draft did so; that was removed.

## 5. Every combination

### 5.1 The type of a column

| `types` | Meaning | Example |
|---|---|---|
| one type, both numbers | every atom is this nuclide | `{protons: 8, neutrons: 10}`: oxygen-18 |
| one type, neutrons a range | this element, isotope within the range | `{8, [8, 10]}`: an oxygen, isotope unknown |
| one type, protons a range | one of several neighbouring elements | `{[7, 8], [7, 8]}`: nitrogen or oxygen |
| several types | any of the listed kinds, in any proportion | `{6, 6}, {8, 8}`: carbon or oxygen, not nitrogen |
| `NUCLIDES` | nothing is known: any atom that exists | |

A range of protons with a range of neutrons stands for the atoms of `NUCLIDES` inside that box, so it never holds a nuclide that does not occur. A range of protons is meaningful where a measurement gives the nuclear charge only roughly (nitrogen and oxygen look alike in X-ray structures); a range of neutrons is "some isotope of this element".

### 5.2 The count of a column

| `count` | Meaning |
|---|---|
| the number 1 | one atom |
| the number 0 | an empty group; all its cells are 0 |
| a number k > 1 | exactly k atoms |
| an expression in parameters | a number of atoms that depends on parameters; admissible only where it is whole and not negative |

### 5.3 Type and count together

| | count 1 | count k > 1 | count an expression |
|---|---|---|---|
| **one exact type** | a known atom | k atoms of one nuclide | an unknown number of atoms of one nuclide |
| **one type with ranges, or several types** | one atom of uncertain kind | k atoms of uncertain kinds; how many of each kind is not said | the same with an unknown number |
| **`NUCLIDES`** | one atom, kind unknown | k atoms, kinds unknown | nothing known but what the parameters and cells say |

"An atom is a group of one" is the top left cell; it is not a separate kind of column.

### 5.4 Cells

| Columns X, Y | Cell (X, Y), X different from Y | Cell (X, X) |
|---|---|---|
| both one atom | the pairs the two atoms share | the pairs the atom keeps |
| one atom, one group | the pairs shared between the atom and the atoms of the group, in total | for the group: the pairs that stay inside it |
| two groups | the pairs shared between them, in total | as above |

A cell is a number (known), an expression in parameters (not known), or an expression in formal symbols (known, section 4). Fractions are allowed and meaningful.

### 5.5 How the usual states of knowledge are written

| Knowledge | Record |
|---|---|
| a molecule known completely | one column per atom, every cell a number |
| an ion | the same; the charge is not written and follows from the pairs |
| the same with a labelled atom | the same; one column has the heavy nuclide as its type |
| electrons smeared equally | equal fractions |
| electrons smeared unequally | expressions in a formal symbol |
| atoms known, pairs unknown | one column per atom; each cell a parameter; the total charge, if known, as a constraint |
| one bond undecided between two places | cells `t` and `1 - t` sharing one **parameter** |
| a site inside a larger molecule | one column per atom of the site, plus the group R with the bonds that leave the site |
| part known atom by atom, the rest known by kind | columns of one atom, plus one column per kind with a count |
| composition known, nothing else (a formula) | one column per kind with exact counts; cells are totals between kinds, as parameters |
| an atom that is one of two elements | one column, count 1, protons a range |
| nothing | one column `NUCLIDES`, count a parameter, one cell a parameter |

### 5.6 What a column with several types cannot say

"Exactly one oxygen and one hydrogen" is two columns. One column with both types and count 2 says less. Knowledge of composition is always written as separate columns, one per kind; a column with several kinds exists only where that knowledge is missing.

## 6. Operations

**Narrow.** Add a constraint, tighten a bound of a parameter, or shorten a list of types. The set of admitted pictures can only shrink.

**Split.** A column D gives a column X and what remains of D:

- count(D) = count(rest) + count(X);
- cell (D, Y) = cell (rest, Y) + cell (X, Y) for every other column Y;
- cell (D, D) = cell (rest, rest) + cell (X, X) + cell (rest, X).

The user states the part: its type, its count, its cells. The remainder is computed by subtraction.

**Merge.** The reverse relation: two columns become one with the counts and cells added. Merging keeps the total of pairs and the charge. It is a loss of knowledge: of which atom is which, and, when the two columns differ in type, of how many atoms of each kind there are. It is not a step anyone takes with a record they understand; it exists to state that one record is coarser than another. `by_type()` merges only columns of equal type: the result is the formula together with the totals of pairs between and inside kinds.

**Consequence.** Narrow and split only make records finer. Anything proved of all pictures of a coarse record holds for every refinement of it.

## 7. What limits an unknown value: constraints of the record

A record of something known completely needs no rule: an ion, a radical and a neutral molecule are written in the same way and differ in the numbers on the diagonal.

| Oxygen in | shares | keeps (diagonal) |
|---|---|---|
| water | 2 | 2 |
| hydroxide | 1 | 3 |
| hydronium | 3 | 1 |
| the hydroxyl radical | 1 | 2.5 |

Rules matter only where a value is a parameter. Then what limits it is written **into the record**, as linear constraints over the parameters, each with its reason; this is what parameters and constraints are for. Every question of section 8 is asked of the record alone.

For a column X write S(X) for the pairs it shares with all other columns, K(X) for its diagonal cell. Two readings of one row:

- **places taken** around the atoms of X: S(X) + K(X) (the diagonal counted once);
- **electrons assigned** to X: S(X) + 2 K(X) (the diagonal counted twice).

And three things the table says of the atoms of X, in total, which a constraint may mention:

- `outer(X)`: the outer electrons they bring;
- `room(X)`, `floor(X)`: the most and the fewest pairs their shells take.

For a column of one element these are a multiple of its count. For a column whose type has several elements they are sums over the numbers of atoms of each element, which are unknowns; so the constraint is the same sentence whatever is known of the type, and narrowing the type tightens it.

The prototype has four writers of constraints. `site.knowing(A, B, ...)` returns the record with their conditions added to its constraints. They are a convenience outside the type; the same constraints can be written by hand.

| Writer | Says | Condition on each column | Status |
|---|---|---|---|
| `PLACES` | an atom has no more pairs around it than its shell has places | S + K <= room | a law for H (1) and for C, N, O, F (4); for B, P, S, As, Se the upper end of a disputed range |
| `OCTET` | every shell is full | one atom: floor <= S + K <= room; a group: S + K <= room and S + 2K >= floor | knowledge about a site; false of radicals and single atoms |
| `NEUTRAL_ATOMS` | no column carries a charge | S + 2K = outer | knowledge about a site; false of ions |
| `BOND_AT_MOST_3` | two atoms share at most three pairs, an atom keeps at most four | cell <= 3 x c x (count of the other); diagonal <= 3c(c - 1)/2 + 4c, where a count c is a number | a textbook bound |

Table of places (protons: floor and room): 1: 1; 5: 3 to 4; 6, 7, 8, 9: 4; 14: 4; 15: 4 to 5; 16: 4 to 6; 17, 35, 53: 4; 33: 4 to 5; 34: 4 to 6. A column whose type holds an element outside the table gets no condition.

`OCTET` and `NEUTRAL_ATOMS` together say what the textbook number of bonds per element says (C 4, N 3, O 2, H 1).

For a record without parameters a written constraint is either true or false of it; if false, the record stands for nothing (hydroxide with "no atom carries a charge").

Examples from the tests. An atom that is nitrogen or oxygen, bonded to a carbon, uncharged: with two hydrogens it is nitrogen, with one it is oxygen, and the answer is the same whether "uncharged" is written before or after the element is asked. Oxygen or chlorine (different rows of the periodic table, nothing linear in the number of protons): with no hydrogen it is chlorine. Two atoms, each nitrogen or oxygen, with three hydrogens between them: exactly one of each.

When columns are merged, what was written of either of them alone is forgotten (merging is a loss of knowledge). When a column is split, what was written of it holds of the remainder and the part together.

## 8. What can be asked

| Question | Answer | Needs |
|---|---|---|
| `knowing(writers...)` | the record with those conditions written into its constraints | |
| `problems()` | the rules of 2.2 that the record breaks | |
| `is_possible()` | is any assignment admissible, and can the record be one molecule | |
| `bounds(expr)`, `count_bounds`, `cell_bounds`, `total_pairs_bounds`, `shared_pairs_bounds` | least and greatest value of an expression over the admissible assignments and over the formal symbols; infinity when unbounded | a site that is possible |
| `admits(name=value, ...)`, `at(name=value, ...)` | are these parameter values admissible; the site with them filled in | |
| `element_count_bounds(i, protons)` | how many atoms of that element column i holds: least and greatest | |
| `possible_elements(i)` | the proton numbers column i can have, tried one at a time | |
| `solutions()` | every one-molecule site without parameters that the record admits, one per renumbering class | every parameter ranges over separate points, finitely many |
| `elements()` | atoms by element | exact counts; one element per non-empty column |
| `mass_number_bounds()` | least and greatest total of protons plus neutrons | exact counts |
| `proton_number_bounds()` | least and greatest total of protons | exact counts |
| `column_charge(i)`, `charge()` | the charge of section 3.5, a number or an expression | the element of every column concerned |
| `classes()`, `renamings()` | kinds of column that nothing written tells apart; renumberings that leave the record unchanged | no parameters |
| `same_as(other)` | sameness of 3.6 | no parameters in either |

## 9. Interactions: the meeting of sites

A site record is one site of one molecule, by itself. What happens when sites meet is written one level above, and adds one thing only: one more table.

### 9.1 What is written

```
interaction = sites, after, parameters, constraints, symbols
sites       = list of site                    (ordinary records, as they are; not changed, not copied)
after       = square matrix of value over the columns of all the sites, in the order of the list,
              written in full, symmetric
parameters, constraints, symbols              (letters that appear only after the meeting; those of the
                                               sites remain theirs and are shared with the table)
```

In the prototype: `Interaction(sites, after, ...)` in `site_notation/interaction.py`; `side_by_side(sites)` gives the tables of the sites as the blocks of one table, to be edited into `after`.

### 9.2 What it means

- **Before the meeting** there are the sites, side by side: one table over all their columns whose blocks are the tables of the sites and in which nothing lies between the blocks.
- **After the meeting** the pairs lie as the table `after` says. Its cells mean what the cells of a site mean (section 3.1).
- **Every atom after the meeting is the atom at the same position before it.** The position of a column is its identity, as everywhere in the notation. So atoms, and with them isotopes and labels, are conserved by construction: a record in which an atom disappears, appears or changes its kind cannot be written. Where a labelled atom ends is not a separate statement; it is read from the table.
- **What exists after the meeting is read from the table**: its connected pieces, two columns being in one piece when their cell is not zero. One piece is a complex or one product molecule; several pieces are several molecules. Each piece, cut out, is an ordinary site record. The rule "a record is one molecule" holds for the sites and for the pieces; the two states of an interaction are lists of molecules.

Rules an interaction must satisfy (checked by `problems()`):

1. Every site is a valid record.
2. The table is square over the columns of all the sites, symmetric, and its cells are not negative.
3. A parameter has one set, whichever site names it.
4. **Pairs are conserved**: the total of all cells after the meeting equals the total before, identically in the formal symbols. Where the table has parameters this is a condition on them and is one of the constraints of the state. (Electrons are neither made nor lost among the sites listed.)

### 9.3 Every case

| What happened | The table after the meeting |
|---|---|
| nothing | equal to the sites side by side; the blocks between them are zero; as many pieces as sites |
| a reaction | whole pairs have moved; the pieces are the products (H2 and Cl2: two pieces, each HCl) |
| a bond made from a pair one atom kept (H3N and BH3) | that pair has moved from the diagonal of one atom to its cell with an atom of the other site; one piece; the charges +1 and -1 follow |
| a weak contact that involves electrons (a hydrogen bond) | the same, in part: the cells hold a formal symbol (9.4); one piece |
| a contact with no shared electrons (two methanes that touch) | equal to "nothing": it cannot be said (section 10.1) |

A contact inside one molecule (a hydrogen bond between two parts of a protein) needs no interaction: both parts are in one record, through the group R if need be, and the contact is a cell of that record.

### 9.4 A weak contact that involves electrons

It is a cell between two sites that holds a formal symbol: a pair that one atom keeps is shared in part with an atom of the other site. This is the device of section 4 for a pair smeared unequally, and nothing is added to the notation. Two waters, the first giving a hydrogen to the oxygen of the second:

| Cell | Before | After |
|---|---|---|
| oxygen 1 keeps | 2 | 2 + t |
| oxygen 1 with the hydrogen | 1 | 1 - t |
| the hydrogen with oxygen 2 | 0 | t |
| oxygen 2 keeps | 2 | 2 - t |

Whatever `t` is: one pair around the hydrogen, four around each oxygen, eight pairs before and after. The charges that follow are `-t` on the first water and `+t` on the second. The two ends of the symbol are two records without it: at `t = 0` two separate waters, at `t = 1` hydroxide and hydronium. A hydrogen bond is written as a point on the way to the transfer of a proton.

Two facts of chemistry follow from rules already in force, and are tests:

- **the accepting atom must keep a pair.** Its diagonal cell may not become negative, so the nitrogen of ammonium and the carbon of methane cannot accept; written with an unknown share, the share is bounded to zero;
- **the bond of the donor gives way.** A hydrogen has one place in its shell; what it takes from the acceptor it gives back to its own bond. A table in which it does not is rejected by `PLACES`.

The symbol says that a share exists and nothing about its size. That a hydrogen bond involves partial bond formation between the hydrogen and the acceptor is how the IUPAC definition of 2011 (doi:10.1351/PAC-REC-10-01-02) is usually summarised; the definition itself was not read for this file, and the sentence is unconfirmed.

### 9.5 What can be asked

| Question | Answer |
|---|---|
| `problems()` | the rules of 9.2 that are broken |
| `is_possible()` | no rule is broken and some assignment of the parameters is admissible |
| `before`, `state` | the two states as records over all the columns (several pieces allowed); every question of section 8 can be asked of them, charge included |
| `pieces()` | what exists after the meeting, each piece as a site record; for a table without parameters |
| `change()` | the table after less the table before |
| `knowing(writers...)` | the interaction with that knowledge of the state after the meeting written as constraints (section 7) |
| `at_symbols(t=0)` | the interaction with a formal symbol given a value: the ends of a contact |
| `bounds(expr)`, `cell_bounds(i, j)` | least and greatest value over the admissible assignments |
| `same_as(other)` | are the states after the meeting the same up to renumbering |

### 9.6 Where this comes from

The two states and their difference are the bond-electron matrices B and E and the reaction matrix R of Dugundji and Ugi (B + R = E, the entries of R summing to zero, the starting molecules as blocks of one matrix). What this notation adds is in the cells and the columns: values that are sets, formal symbols, the isotope in the type of a column, and partial sharing for weak contacts. `RELATED_WORK.md` has the references and says which of them were read.

### 9.7 Limits

- A contact with no shared electrons cannot be said (section 10.1).
- A free electron cannot take part: an electron is not a column, and pairs are conserved among the sites listed. One half of a redox reaction cannot be written.
- `pieces()` and `same_as` need a table without parameters; `same_as` compares the states after the meeting and not the sites.
- More than two sites may be listed; only two were tried.
- Energy, rates and the path between the two states are not written.

## 10. What cannot be said

Each line names a test that shows it, in `tests/`.

### 10.1 Not in the notation at all

| Cannot be said | Why | Test |
|---|---|---|
| which mirror form; cis or trans | these differ in arrangement in space, and every value of the notation is about one column or a pair | `test_beyond`: alanine, but-2-ene; `test_chebi`: 15 mirror images |
| a contact with no shared electrons: two methanes that touch, a hydrophobic contact | the table of pairs after the meeting is the table before; a second quantity beside pairs would be needed | `test_interactions`: two methanes |
| energy | no value | `test_beyond`: energy |
| anything about shape: rings that cannot close, atoms too far apart | no geometry | `test_textbook`: remainder of an ester group |
| several molecules in one record: a salt, a hydrate, a dimer, a mixture | a record is one molecule; several molecules are several records, and their meeting is an interaction (section 9) | `test_textbook`: two separate molecules |
| how R joins two parts of a site, and that a group holds together inside | R and every group are sets of atoms with totals of pairs; their inner shape is not written | none |
| to which atom outside the site a bond goes | a cell with R is a total | `test_after_first_run` |
| a free electron that enters or leaves (one half of a redox reaction) | an electron is not a column, and pairs are conserved among the sites that meet | none |
| rates, time, mechanism | outside the library by decision | none |

### 10.2 Expressible only in part

| Wanted | What the notation gives | Why |
|---|---|---|
| "all of these atoms are of kind A, or all of kind B", number unknown | not expressible | needs the product of a count and a 0-or-1 parameter |
| that an unknown part holds a given number of atoms of one kind | it can be asked (`element_count_bounds`); to write it, separate columns, one per kind | the numbers of atoms of each kind in a column are not letters of the record |
| which atom of a group holds a pair; whether a pair inside a group is kept or shared | not expressible without splitting the atom out | a cell with a group is a total |
| a set of elements that are not neighbours | a list of types | a range of protons is an interval |
| the limit on pairs between two groups both of unknown size | no condition is imposed | product of unknowns |
| sameness of two records with parameters | not defined | no canonical form is known for records that are sets |
| an alternative between two whole structures | two separate records, with "one of these" said outside the notation | the alternatives of one value are a list of intervals; an alternative between two whole records that differ in their columns is not a value |
| a pair smeared over several atoms in more than one independent way | one formal symbol per independent share | the shares must be found by the writer of the record |

### 10.3 Real things of which a piece of written knowledge is false

| Real thing | With `OCTET` written | Test |
|---|---|---|
| a radical (hydroxyl, methyl) | empty: half a pair leaves the shell not full. The record alone, and with `PLACES`, is fine | `test_beyond`: hydroxyl radical |
| a single atom | empty | `test_chebi`: CHEBI:37978, silicon-32 atom |
| phosphorus or sulfur outside the ranges of the table; elements not in the table | accepted without any check | none |

And one direction where the written knowledge is too weak: structures that satisfy every count and do not exist. With the octet rule and total neutrality alone, the atoms of CH2O are formaldehyde and also two drawings with charged atoms (`test_textbook`); `NEUTRAL_ATOMS` removes those two.

## 11. The prototype against the notation

- No file format is read or written. Records are built from Python objects.
- `same_as`, `classes`, `renamings` work only for sites without parameters. Without formal symbols `classes` is colour refinement, which can in principle put two inequivalent columns in one class; on the 40 ChEBI compounds it agreed with RDKit. With formal symbols `classes` is computed from the renumberings.
- Inside the solver a list of consecutive whole numbers is one whole unknown, and any other list of several intervals takes one unknown of 0 or 1 per interval; this is a way of computing and not part of the notation.
- `solutions` walks the parameters one by one with a small integer programme at each step. It is a check for small cases (eight atoms take about twenty seconds), not a method.
- "One molecule" is enforced exactly for records without parameters whose columns are single atoms, and in `solutions`. For a record with parameters `is_possible` applies a necessary check only (the cells that can be positive must join all columns), and **the bounds do not take it into account**: they are correct, and may be wider than the bounds over one-molecule pictures alone. A group column is never examined inside.
- A formal symbol may appear only with a numeric coefficient; products of a symbol and a parameter cannot be written.
- `mass_number_bounds` and `elements` refuse sites with counts that are expressions. The four writers of section 7 are the only ones; any other knowledge is written as constraints by hand.
- From a structure file (`convert.from_smiles`) the pairs an atom keeps are computed from its outer electrons, the formal charge given in the file and its bonds. With `kekulize=False` aromatic bonds are 1.5 and the kept pairs of ring atoms such as the nitrogen of pyrrole come out as fractions that are not meant chemically; that form is used only to compare symmetry.
- The numbers of atoms of each kind in a column are kept per element, not per isotope, and only the three table properties of section 7 can be mentioned. `solutions` lists the values of the parameters and does not list the kinds.
- A group is not examined inside: two atoms, each nitrogen or oxygen, with four hydrogens are admitted as two nitrogens and also as two oxygens, although no single molecule H4O2 exists.
- Numbers are floating point; equalities are tested with a tolerance of 1e-7.

## 12. Open, as of this commit

A second quantity beside electron pairs, for contacts with no shared electrons and for energy; whether mirror forms are ever written; the number of places for P, S and heavier elements; a notion of sameness for records with parameters; bounds that respect "one molecule"; how a site unfolds into the matrix of the library beyond the formula; a reader and writer of files.

# Site notation: specification of the draft

This file says exactly what the notation is at this commit: what can be written, in every combination, what each record means, what can be asked of it, and what cannot be written at all. It describes the draft as it is, not as it is hoped to become. Where the Python prototype does less than the notation allows, section 9 says so.

Reading order for someone who wants the limits: section 3 (what a record means), section 4 (every combination), section 8 (what cannot be said).

## 1. Words

- **Atom**: one nucleus with its electrons. Its **type** is the pair (protons, neutrons).
- **Picture**: a complete, exact description: a finite set of atoms, the type of each, and for every pair of atoms a number, the bond between them (0 when there is none; fractions such as 1.5 are allowed). A picture is **one molecule**: every atom can be reached from every other along bonds. A picture has no unknowns. Pictures are what records are about; they are not themselves written in the notation except as its finest records.
- **Site**: a part of one molecule by which the molecule can interact with others, and the record of the notation that describes it. A record stands for a set of pictures (section 3). A binding site and a functional group, in the senses of the IUPAC Gold Book, are sites; the per-reaction "reaction centre" of reaction databases is not (the README has the table of terms with references).
- **Interaction**: a reaction or a binding: a meeting of two sites. It is the level above the notation and is not written in it.
- **Column**: one entry of a site: some atoms described together.
- **Value**: a number, or an affine expression in parameters.

## 2. What is written

### 2.1 Grammar

```
site        = columns, bonds, parameters, constraints
columns     = list of column                      (any length, including 0)
column      = { types, count }
types       = ALL  |  list of type                (at least one type)
type        = { protons: range, neutrons: range }
range       = whole number  |  [lo, hi] with whole lo <= hi
count       = value
bonds       = square matrix of value over the columns, written in full, symmetric
value       = number  |  { const: number, terms: { parameter name: number, ... } }
parameters  = { name: { min: number or absent, max: number or absent, whole: true or false } }
constraints = list of { terms: { name: number }, rel: "==" | "<=" | ">=", value: number, because: text }
```

In the prototype these are the Python objects `Site`, `Column`, `Type`, `ALL`, `aff(const, name=coefficient, ...)`, `Param`, `Constraint`. There is no reader or writer of files yet (section 9).

### 2.2 Rules a record must satisfy (checked by `problems()`)

1. The matrix is square over the columns.
2. Cell (i, j) equals cell (j, i).
3. A count written as a number is a whole number from 0 up.
4. A cell written as a number is not negative.
5. If the count of a column is the number 0, every cell of its row is the number 0.
6. If the count of a column is the number 1, its diagonal cell is the number 0 (one atom has no bonds inside itself).
7. Every parameter that appears in a value or a constraint is declared.
8. The columns not written as empty do not fall into separate pieces, two columns counting as joined when their cell is not the number 0. (A site belongs to one molecule. A group column is taken to hold together inside; whether it does is not known.)

Rules 3 to 6 are checked only for values written as numbers. For values with parameters the same conditions are imposed on the parameters (section 3.2), not checked on the record.

### 2.3 What is not written anywhere

Names of atoms; an order of atoms; which atoms are neighbours in space; charges; electrons; energies; time. The position of a column in the list is an address and nothing else.

## 3. What a record means

### 3.1 The admissible parameter values

An assignment of numbers to the parameters is **admissible** when:

- every parameter is within its `min` and `max`, and is whole if declared `whole`;
- every constraint holds;
- every count is a whole number from 0 up;
- every cell is not negative;
- every cell in the row of a column whose count is written as the number 0 is 0;
- every condition of every hypothesis in force holds (section 6).

The admissible assignments are the whole-number points (in the whole parameters and in the counts) of a convex polyhedron. If no assignment is admissible the site stands for nothing.

A site with no parameters has exactly one assignment, the empty one; it is admissible when the conditions above hold for its numbers.

### 3.2 The pictures a site stands for

A site **admits** a picture when there are an admissible assignment and a way to distribute the atoms of the picture over the columns such that, for every column X:

- X receives exactly count(X) atoms;
- every atom in X has one of the types of X: its protons within the `protons` range and its neutrons within the `neutrons` range of one listed type (any type, when `types` is `ALL`);

and for every two columns X, Y:

- the sum of the bonds between the atoms in X and the atoms in Y equals cell (X, Y);
- the sum of the bonds between atoms both in X equals cell (X, X).

That is the whole meaning. Three things follow at once and are worth saying aloud:

- **A column says how many atoms and of which kinds; it does not say how many of each kind** when it lists several types or a range of protons. "Two atoms, each oxygen or hydrogen" admits two oxygens, two hydrogens, and one of each.
- **A cell that involves a column of more than one atom is a total.** It does not say which atom of the column carries the bond.
- **Nothing ties the atoms of one column to each other or to the same molecule.** A column is a set of atoms, not a fragment.

### 3.3 A site belongs to one molecule: single atoms, the group R, other groups

**A site is a part of one molecule by which that molecule can interact**: a functional group, a binding site. It exists whether or not anything interacts with it, and the same site serves every interaction the molecule can enter with it. It is not the "reaction centre" of reaction databases, which is defined per reaction and spans all the molecules taking part. An interaction is a meeting of two sites, that is, of two records; it is not part of the type. (The part of a reaction centre that lies in one molecule is a site of that molecule.)

The columns of a site have three roles. They are written in the same way; the role is what the column is used for.

- **Single atoms**: the atoms of the site that are known.
- **The group R**: the atoms of the same molecule outside the site. A bond from an atom of the site to an atom outside it is a cell between that atom and R. What is inside R, and how many atoms it holds, may be entirely unknown: its types are then unrestricted and its count and its diagonal cell are parameters. **When R is empty it is not written.**
- **Other groups**: atoms that belong to the site but are not known one by one. They are written with whatever is known of them: types, count and cells, exactly or as values with parameters.

Three cases:

| Case | Single atoms | R | Other groups |
|---|---|---|---|
| the whole molecule is the site | all its atoms | empty, not written | none |
| the site is known completely, the molecule is larger | all atoms of the site | present; the bonds that leave the site go into it | none |
| the site is not known completely | the known atoms of the site | as the case requires | present, with the detail available |

Remarks:

- With R present, the hypothesis of valences applies to the atoms of the site, some of whose bonds go into R; R itself is not constrained when its types are unrestricted, and questions have bounds as answers, because R can be anything.
- **A record stands for one molecule only.** Several separate molecules (formaldehyde beside a hydrogen molecule; the two ions of a salt; a compound and its water of crystallisation) are several sites, never one record. Two parts of a site that are not bonded to each other are one site when the molecule joins them outside the site, which is written as bonds from both into R; with no R they are two separate pieces and the record is rejected.
- Whether R connects two atoms of the site, and whether it is one piece or several, is not said.
- Nothing in a record marks which group column is R.

### 3.4 Sameness

Two sites written without parameters are the same site when one becomes the other under a renumbering of columns (columns with count 0 ignored). For sites with parameters no notion of sameness is defined (section 8).

## 4. Every combination

### 4.1 The type of a column

| `types` | Meaning | Example |
|---|---|---|
| one type, both numbers | every atom is this nuclide | `{protons: 8, neutrons: 10}`: oxygen-18 |
| one type, neutrons a range | this element, isotope within the range | `{8, [8, 10]}`: an oxygen, isotope unknown |
| one type, protons a range | one of several neighbouring elements | `{[7, 8], [7, 8]}`: nitrogen or oxygen |
| several types | any of the listed kinds, in any proportion | `{6, 6}, {8, 8}`: carbon or oxygen, not nitrogen |
| `ALL` | nothing is known | |

A range of protons with a range of neutrons is a box: every combination inside it is allowed, including nuclides that do not occur. To exclude some, list the types.

### 4.2 The count of a column

| `count` | Meaning |
|---|---|
| the number 1 | one atom |
| the number 0 | an empty group; all its cells are 0 |
| a number k > 1 | exactly k atoms |
| an expression | a number of atoms that depends on parameters; admissible only where it is whole and not negative |

### 4.3 Type and count together

| | count 1 | count k > 1 | count an expression |
|---|---|---|---|
| **one exact type** | a known atom | k atoms of one nuclide (for instance the three hydrogens of a methyl group not told apart) | an unknown number of atoms of one nuclide |
| **one type with ranges, or several types** | one atom of uncertain kind | k atoms of uncertain kinds; how many of each kind is not said | the same with an unknown number |
| **`ALL`** | one atom, kind unknown | k atoms, kinds unknown | nothing known but what the parameters and cells say |

"An atom is a group of one" is the top left cell; it is not a separate kind of column.

### 4.4 Cells

| Columns X, Y | Cell (X, Y), X different from Y | Cell (X, X) |
|---|---|---|
| both one atom | the bond between the two atoms | must be 0 |
| one atom, one group | the total of bonds from the atom into the group | for the group: the total of bonds among its atoms |
| two groups | the total of bonds between them | as above |

A cell is a number (known) or an expression (unknown, tied to other values through the parameters). Fractions are allowed in cells and are meaningful: 1.5 for a delocalised bond, 0.5 for a three-centre bridge.

### 4.5 How the usual states of knowledge are written

| Knowledge | Record |
|---|---|
| a molecule known completely | one column per atom, every cell a number |
| the same with a labelled atom | the same; one column has the heavy nuclide as its type |
| atoms known, bonds unknown | one column per atom; each cell a parameter |
| atoms known, one bond undecided between two places | cells `t` and `1 - t` sharing one parameter |
| a delocalised system | exact fractions, or one parameter spanning the alternative drawings |
| part known atom by atom, the rest known by kind | columns of one atom, plus one column per kind with a count |
| a site inside a larger molecule | one column per atom of the site, plus the group R with the bonds that leave the site (3.3) |
| composition known, nothing else (a formula) | one column per kind with exact counts; cells are totals between kinds, as parameters |
| an atom that is one of two elements | one column, count 1, protons a range |
| nothing | one column `ALL`, count a parameter, one cell a parameter |

### 4.6 What a column with several types cannot say

"Exactly one oxygen and one hydrogen" is two columns. One column with both types and count 2 says less (section 3.2). Knowledge of composition is always written as separate columns, one per kind; a column with several kinds exists only where that knowledge is missing.

## 5. Operations

**Narrow.** Add a constraint, tighten a bound of a parameter, or shorten a list of types. The set of admitted pictures can only shrink.

**Split.** A column D gives a column X and what remains of D:

- count(D) = count(rest) + count(X);
- cell (D, Y) = cell (rest, Y) + cell (X, Y) for every other column Y;
- cell (D, D) = cell (rest, rest) + cell (X, X) + cell (rest, X).

The user states the part: its type, its count, its cells. The remainder is computed by subtraction. Splitting is how knowledge about a group is recorded; with it the set of admitted pictures can only shrink.

**Merge.** The reverse relation: two columns become one with the counts and cells added. Merging is a loss when the two columns differ in type, because the merged column has one count (section 4.6). It is not a step anyone takes with a record they understand; it exists to state that one record is coarser than another. `by_type()` merges only columns of equal type and loses only the distinction between individual atoms of one kind: the result is the formula together with the totals of bonds between kinds.

**Consequence.** If every picture admitted by a fine record is admitted by a coarse one, anything proved of all pictures of the coarse record holds for the fine one. Narrow and split only make records finer.

## 6. Hypotheses

A hypothesis adds conditions to section 3.1. None is in force unless named in the question asked.

### 6.1 `STANDARD_VALENCES`

Table (protons: allowed numbers of bonds): 1: 1; 5: 3; 6: 4; 7: 3; 8: 2; 9: 1; 14: 4; 15: 3 or 5; 16: 2, 4 or 6; 17: 1; 35: 1; 53: 1.

For a column X let T(X) = the sum of its cells with all other columns plus twice its diagonal cell (every bond end at an atom of X).

- If `types` is `ALL`, or allows any element not in the table: no condition on X.
- If every allowed element has the same single valence v: T(X) = v x count(X).
- Otherwise, with v_min and v_max the least and greatest valence over the allowed elements: v_min x count(X) <= T(X) <= v_max x count(X).

This is a textbook rule, not a law. It rejects every ion and some stable neutral molecules (section 8). For an element with several valences it admits everything between the least and the greatest, including values that are not in the table (4 for phosphorus).

### 6.2 `BOND_AT_MOST_3`

- For two columns of which at least one has a count written as a number c: cell <= 3 x c x (count of the other).
- For a column with a count written as a number c: diagonal cell <= 3 x c x (c - 1) / 2.
- For two columns whose counts are both expressions, and for the diagonal of a column whose count is an expression: no condition (it would be a product of unknowns).

Its use is that no bond goes into an empty column and no pair of atoms is bonded more than three times.

## 7. What can be asked

| Question | Answer | Needs |
|---|---|---|
| `problems()` | the rules of 2.2 that the record breaks | |
| `is_possible(hyps)` | is any assignment admissible | |
| `bounds(expr, hyps)`, `count_bounds`, `cell_bounds`, `total_bonds_bounds` | least and greatest value of an expression over the admissible assignments; infinity when unbounded | a site that is possible |
| `admits(name=value, ...)` | are these parameter values admissible (without hypotheses) | |
| `at(name=value, ...)` | the site with these parameters replaced by numbers | admitted values |
| `possible_elements(i, hyps)` | the proton numbers column i can have, tried one at a time | |
| `solutions(hyps)` | every site without parameters that the record admits, one per renumbering class | all parameters whole and bounded |
| `elements()` | atoms by element | exact counts; one element per non-empty column |
| `mass_number_bounds()` | least and greatest total of protons plus neutrons | exact counts; no `ALL` column |
| `classes()` | number of kinds of column that nothing written tells apart | no parameters |
| `renamings()` | number of renumberings that leave the record unchanged | no parameters |
| `same_as(other)` | sameness of 3.4 | no parameters in either |

A bound is a statement about the record's parameters. It is a statement about pictures only through section 3.2.

## 8. What cannot be said

Each line names a test that shows it, in `tests/`.

### 8.1 Not in the notation at all

| Cannot be said | Why | Test |
|---|---|---|
| which mirror form; cis or trans | these differ in arrangement in space, and every value of the notation is about one column or a pair | `test_beyond`: alanine, but-2-ene; `test_chebi`: 15 mirror images |
| charge of an atom or of the whole | no value for electrons that are not in bonds | `test_beyond`: charge of formate; `test_chebi`: charge |
| a hydrogen bond, a contact, a binding | no value for attraction without shared electrons; a hydrogen bond also involves three atoms | `test_beyond`: water dimer |
| energy | no value | `test_beyond`: energy |
| anything about shape: rings that cannot close, atoms too far apart | no geometry | `test_textbook`: remainder of an ester group |
| several molecules in one record: a salt, a hydrate, a dimer, a mixture | a record is one molecule (3.3); several molecules are several records | `test_textbook`: two separate molecules |
| how R joins two parts of a site, and that a group holds together inside | R and every group are sets of atoms with totals of bonds; their inner shape is not written | none |
| to which atom outside the site a bond goes | a cell with R is a total: it can be said that a bond leaves the site (3.3), not where it lands | `test_after_first_run`: hydroxyl group |
| a reaction or a binding | the type is a site of one molecule by itself; an interaction is a meeting of two sites, two records, and nothing in the notation relates them | none |
| rates, time, mechanism | outside the library by decision | none |

### 8.2 Expressible only in part

| Wanted | What the notation gives | Why |
|---|---|---|
| "all of these atoms are of kind A, or all of kind B", number unknown | not expressible | needs the product of a count and a 0-or-1 parameter; with a known count it is expressible by two columns |
| how many atoms of each kind in an unknown part | separate columns, one per kind | a column has one count (4.6) |
| which atom of a group carries a bond | not expressible without splitting the atom out | a cell with a group is a total |
| a set of elements that are not neighbours | a list of types | a range of protons is an interval |
| the bond limit between two groups both of unknown size | no condition is imposed | product of unknowns (6.2) |
| sameness of two records with parameters | not defined | no canonical form is known for records that are sets |
| an alternative between two whole structures | two separate records, with "one of these" said outside the notation | linear constraints describe a convex set and its whole points, not a union |

### 8.3 Said wrongly under the hypotheses

These are not defects of the notation but of `STANDARD_VALENCES` used without charge:

| Real thing | Under the hypothesis | Test |
|---|---|---|
| ammonium, carboxylates, every ion | rejected | `test_beyond`; `test_chebi`: 8 charged species |
| carbon monoxide | rejected | `test_beyond` |
| a single atom | rejected | `test_chebi`: CHEBI:37978 |
| phosphorus with four bonds | accepted | none |

And one direction where the hypotheses are too weak: structures that satisfy every valence and do not exist (peroxides and strained rings among the whole-number solutions).

## 9. The prototype against the notation

- No file format is read or written. Records are built from Python objects.
- `same_as`, `classes`, `renamings` work only for sites without parameters. `classes` is colour refinement, which can in principle put two inequivalent columns in one class; on the 40 ChEBI compounds it agreed with RDKit.
- `solutions` walks the whole parameters one by one with a small integer programme at each step. It is a check for small cases (eight atoms take about twenty seconds), not a method.
- `mass_number_bounds` and `elements` refuse sites with counts that are expressions.
- `admits` and `at` do not take hypotheses.
- Whole counts are enforced; bonds are not required to be whole or half-whole.
- "One molecule" is enforced exactly for records without parameters whose columns are single atoms, and in `solutions`. For a record with parameters `is_possible` applies a necessary check only (the cells that can be positive must join all columns), and **the bounds do not take it into account**: they are correct, and may be wider than the bounds over one-molecule pictures alone. A group column is never examined inside.
- Numbers are floating point; equalities are tested with a tolerance of 1e-7.

## 10. Open, as of this commit

Where charge, weak contacts and energy are written; whether mirror forms are ever written; a notion of sameness for records with parameters; bounds that respect "one molecule"; how a site unfolds into the matrix of the library beyond the formula; whether a cell with a group should be able to say more than a total.

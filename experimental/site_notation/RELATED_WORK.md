# Related work, and what is new here

Written on 1 January 2027 for a future paper on this format. The format is a record of column identifiers and one matrix of pairs, and nothing beside it; how the meeting of two sites and weak contacts are written is not decided (an object built for it on 1 January was withdrawn the same day). For every source it says how much of it was read; a source not read in full is marked, and what is said of it comes from the place named. Links marked "record" were taken from a bibliographic record shown by a search and were not resolved separately.

Working name proposed for the format, not decided: **generic bond-electron matrix** ("bond-electron matrices with set-valued entries under linear constraints"). In the files it is still "site notation".

## 1. Our words and the established ones

| In this draft | Established term | Where from |
|---|---|---|
| the table of pairs | BE-matrix (bond-electron matrix) | Dugundji and Ugi |
| (not in this draft) the state before and after a reaction | the matrices B and E | Dugundji and Ugi |
| (not in this draft) the difference of the two | R-matrix (reaction matrix), B + R = E | Dugundji and Ugi |
| (not in this draft) several molecules in one matrix | ensemble of molecules (EM) | Dugundji and Ugi |
| the pairs an atom keeps | free (unshared) valence electrons; lone pairs | general |
| the position of a column as the identity of an atom | atom mapping (atom-to-atom mapping) | reaction informatics |
| a record that stands for a set of structures | generic structure, Markush structure | patent chemistry |
| a set of types in a column | atom list | Markush systems |
| a count that is a parameter | frequency variation, multiplier, repetition range | Markush systems |
| a bond that goes to one of several places | position variation | Markush systems |
| a group of unknown composition | generic group, homology variation, superatom | Markush systems |
| a site; the atoms outside it (group R) | synthon; virtual atom | Corey; the synthon model |
| a pair smeared over several atoms | delocalised electron system, multicentre bond, bonding system | Ugi and Stein; Dietz |
| a contact with no shared electrons | zero-order bond; a bonding system with zero electrons | Clark; Goldstein and March |

## 2. Sources

### 2.1 The bond-electron matrix

- **J. Dugundji, I. Ugi (1973).** An algebraic model of constitutional chemistry as a basis for chemical computer programs. Topics in Current Chemistry 39, 19-64. https://doi.org/10.1007/BFb0051317 (link resolved; year and pages from memory). **Not read**: only the abstract. The abstract names be-matrices, reaction matrices, ensembles of molecules (EM) and the family of isomeric ensembles (FIEM).
- **I. Ugi, J. Brandt, J. Friedrich, J. Gasteiger, C. Jochum, P. Lemmen, W. Schubert (1978).** The deductive solution of chemical problems by computer programs on the basis of a mathematical model of chemistry. Pure and Applied Chemistry 50, 1303. https://joomla.iupac.org/publications/pac/1978/pdf/5011x1303.pdf **Read through a tool's account of the full text.** A symmetric matrix with non-negative entries: formal bond orders off the diagonal, free valence electrons on it. A reaction is B + R = E; the entries of R sum to zero, so valence electrons are conserved. The starting ensemble is a block matrix, one block for each compound. By that account the paper does not treat ionic, hydrogen or coordinate bonds, isotopes, or incompletely specified structures.
- **I. Ugi, N. Stein, B. Gruber (1994).** Proceedings of the Estonian Academy of Sciences, Chemistry, 1994, no. 4, 121-136 (issue and pages from the name of the file; the title was not recorded). https://kirj.ee/wp-content/plugins/kirj/pub/chem-4-1994-121-136_20230210173934.pdf **Read through a tool's account of the full text.** Extended matrices (xbe, xr): each system of delocalised electrons gets one more row and column; the entries tie the atoms to the system and the diagonal entry is the number of electrons in it.
- **I. Ugi, N. Stein, M. Knauer, B. Gruber, K. Bley, R. Weidinger (1993).** New elements in the representation of the logical structure of chemistry by qualitative mathematical models and corresponding data structures. Topics in Current Chemistry 166, 199-233. **Not read**; reference from the bibliography of Krenn et al. 2022.
- **N. Stein (1995).** New perspectives in computer-assisted formal synthesis design: treatment of delocalized electrons. J. Chem. Inf. Comput. Sci. 35, 305-309. **Not read**; same origin.

### 2.2 The synthon model

- **J. Koča, M. Kratochvíl, V. Kvasnička, L. Matyska, J. Pospíchal (1989).** Synthon Model of Organic Chemistry and Synthesis Design. Lecture Notes in Chemistry 51, Springer. Chapter "S-Graphs and Synthons": https://doi.org/10.1007/978-3-642-93416-2_7 (record). **Not read**: the publisher's summary of one chapter only. Molecular graphs are generalised so that some vertices are distinguished as virtual vertices; the original model defines a transformation for isomeric graphs only, which is awkward for the notion of a synthon.
- **E. Hladká, J. Koča, M. Kratochvíl, V. Kvasnička, L. Matyska, J. Pospíchal, V. Potůček (1993).** The synthon model and the program PEGAS for computer assisted organic synthesis. Topics in Current Chemistry 166. https://doi.org/10.1007/bfb0111462 (record). **Not read**: a third-party summary only. An extension of the Dugundji-Ugi model in which a synthon is composed of atoms, virtual atoms, bonds and lone electrons. Whether a virtual atom may stand for an unknown number of atoms is not known to me.

### 2.3 Bonding systems

- **A. Dietz (1995).** Yet another representation of molecular structure. J. Chem. Inf. Comput. Sci. 35, 787-802. https://doi.org/10.1021/ci00027a001 (record). **Not read**: the abstract, and the account in the next source. Constitution as unshared valence electrons and "bonding systems", which hold the pairwise bonding relations from shared electrons and from electrostatic interaction.
- **O. Goldstein, S. March (2026).** Representing molecules with algebraic data types: beyond SMILES and SELFIES. arXiv:2501.13633v5. https://arxiv.org/abs/2501.13633 **Read in full** (85 pages). Dietz's constitution: a set of atoms, each with its unshared electrons, and a set of bonding systems (s, F), s electrons shared over a non-empty set F of atom pairs, in equal parts; the electrons of an atom, its formal charge and the formal bond order are derived. Dietz rejects hyperedges because they do not say which pairs of their atoms are neighbours. The authors add that electrostatic contacts, ionic or hydrogen-bond, "can be modeled, if desired" as systems with s = 0. Their list of future work has tautomer sets, ionic and non-covalent contacts and polymers; their reaction type holds lists of molecules with coefficients, and conservation is not enforced.

### 2.4 Generic (Markush) structures

- **J. M. Barnard (1982).** The computer storage, retrieval and searching of generic structures in chemical patents: the machine-readable representation of generic structures. PhD thesis, University of Sheffield. https://etheses.whiterose.ac.uk/15079/1/256636.pdf **Read in part through a tool's account** (about 300 of 370 pages; the appendix of listings not). The language GENSAL: alternatives; positions of attachment as sets; multipliers with ranges written as lists with an open top, such as `<0-6,8,12,15-19,23-25,31,43->`; a substituent that is wholly unknown, `?`; homologous-series terms such as alkyl with eleven integer parameters (carbon atoms, double and triple bonds, branches, rings, ring atoms, heteroatoms and others), each a list of (lower, upper) pairs with an optional open top; conditions with `IF` and `RESTRICT`, sums included, such as `IF M1 + M2 + R1 C = <4> THEN`. No electron count, rule for charge or algebra over the representation is defined; the interpreter accepts the conditions without applying them.
- **The four kinds of variation** (substituent, position, frequency, homology): vendor documentation of Markush systems (ChemAxon, ACD/Labs) and a WIPO presentation; read as web pages. Used here only for the names.
- **A. M. Clark (2011)**, zero-order bonds. **Not read**; known from Krenn et al. 2022.

### 2.5 Recent context

- **M. Krenn and 30 others (2022).** SELFIES and the future of molecular string representations. Patterns 3, 100588; arXiv:2204.00056. **Read in part through a tool's account.** A survey that places BE-matrices, their extended forms, Dietz's representation and zero-order bonds side by side.
- **J. F. Joung and others (2025).** Electron flow matching for generative reaction mechanism prediction. Nature. https://doi.org/10.1038/s41586-025-09426-9 (record); arXiv:2502.12979. **Not read**: search excerpts only. A learning model built on BE-matrices so that mass and electrons are conserved; aromatic bonds are kept in Kekule form because an order of 1.5 in fused rings gives lone pairs of minus one half.
- **K. Han (2026).** Categorification of chemical reactions. arXiv:2605.14974v2. https://arxiv.org/abs/2605.14974 **Read through the cards** made of it earlier in this project. The BE-matrix is called a shadow of a labelled graph: it does not record isotope labels, nor which atom of one matrix corresponds to which atom of the next under composition.
- **S. Fujita (1980s; years from memory)**, imaginary transition structures; **A. Varnek and others**, condensed graph of reaction. **Not read**; search excerpts. A reaction as one structure whose bonds are unchanged, broken or made.
- **E. Arunan and others (2011).** Definition of the hydrogen bond (IUPAC Recommendations 2011). Pure and Applied Chemistry 83, 1637 (volume and page from memory). https://doi.org/10.1351/PAC-REC-10-01-02 (link resolved). **Not read**: only the abstract opened. Nothing in this draft leans on it at present.
- **A. Blake, C. M. Deane, F. Imrie (2026).** On the limitations of molecular representations. arXiv:2611.08420v2. https://arxiv.org/abs/2611.08420 **Read in full.** About fingerprints and learned embeddings, not about writing a structure down: between 225 million and about 4 billion of the 10.3 billion molecules of a screening library have a fingerprint shared with a structurally different molecule. Motivation only: a representation that loses structure passes the loss on.

## 3. What is not new, and what was not found elsewhere

| | Status |
|---|---|
| a symmetric matrix with shared electrons off the diagonal and kept electrons on it | Dugundji and Ugi (they count electrons; we count pairs) |
| a reaction as two such matrices over the same atoms; the starting molecules as blocks; conservation of electrons as a zero sum | Dugundji and Ugi |
| a part of a molecule with a stand-in for the rest | the synthon model (virtual atoms), as far as its summaries say |
| a value written as a list of ranges, open at the top; counts of a generic group as such ranges; an unknown part; linear relations between counts | GENSAL (Barnard 1982) |
| delocalised electrons as a first-class thing | extended BE-matrices (one more row and column); Dietz (a bonding system) |
| a contact without shared electrons as a bond of order zero | Clark; Goldstein and March |

Not found in anything read or summarised above:

1. **The two together**: set-valued entries in the cells of the bond-electron matrix itself (a bond order or a number of kept pairs that is not known), with one shared list of parameters and linear constraints, so that a record is a set of structures and questions are answered over the whole set (possible or not, bounds, all solutions).
2. **Laws checked on such a record**: room in the shell and charge that follows from the matrix, each of them a linear condition, so that "this cannot be" is a computed answer. GENSAL records relations and does not apply them.
3. **The isotope in the type of a column and the position of a column as the identity of an atom**, which are the two gaps Han names in the classical matrix.
4. **Formal symbols**: a share that is exact knowledge and not ignorance, kept apart from parameters; with it, fused aromatic rings without the defect of 1.5.
5. **Kinds of atoms as values of the same type**: a set of nuclides narrowed like any other value, with the properties of an element usable inside constraints.
6. The aim: a form in which these statements can be stated and proved in Lean.

How a bonding system of Dietz reads here: one linear constraint, "the cells of these pairs add up to half its electrons"; the equal parts are a further statement, made with numbers where symmetry requires it and with a formal symbol where it does not.

## 4. What this claim rests on

The four primary sources that matter most (Dugundji and Ugi 1973; the 1993 chapter on extended matrices; Hladká et al. 1993; Dietz 1995) were not read; copies could not be obtained. No search forward and backward through citations was made. The list above says what was found, not what exists: in particular, whether the synthon model or a later paper of the Munich or Brno groups has unknown numbers of atoms or interval-valued entries is not known to me.

## Constraint networks and interval constraint propagation (searched 2 January 2027)

Why it is here: the author's design now separates three levels (a value; the set of intervals a cell may take; the rules that tie cells together) and allows a second matrix over the same columns for distances. The rules need not be linear. Nothing of this is in the prototype yet. "Abstract" and "account" below mean: known from the abstract or search record only; known from an automatic account of the full text, so numbers need checking in the paper before reuse.

| Source | What it has | What it lacks for us | Read |
|---|---|---|---|
| Distance bounds matrix in RDKit ([documentation](https://sources.debian.org/data/main/r/rdkit/201203-3/Docs/Programs/RDPharm3D/BuildingBoundsMatrix.htm)), after Crippen and Havel, *Distance Geometry and Molecular Conformation*, 1988 | one matrix over the atoms, a lower and an upper bound for every pair, tightened by the triangle inequality until nothing changes; default lower bound from van der Waals radii | every atom known; one interval per pair; used to generate shapes, not to prove that none exists | documentation page read; book not read |
| Korytko, Schulz, Madison, Munk 2003, HOUDINI, [10.1021/ci034057r](https://doi.org/10.1021/ci034057r); COCOA (Christie, Munk 1988); US patent 11127487 | a symmetric n x n matrix over the atoms of an unknown compound, each bond fixed, possible or excluded, narrowed by constraints | n fixed by the formula; no electrons, charge or distances found in the account | paper: abstract; patent: account |
| Nuzillard, 1995, "Applying the constraint satisfaction problem paradigm to structure generation" | structure generation stated as a constraint satisfaction problem | as above | record |
| Krippahl, Barahona 2002, PSICO, [10.1023/A:1020577603762](https://doi.org/10.1023/A:1020577603762) | protein structures from NMR distance constraints by constraint programming; the same group applied it to docking ([10.1007/s10601-007-9036-6](https://doi.org/10.1007/s10601-007-9036-6)) | all atoms known | abstract |
| Cassioli et al. 2015, interval branch-and-prune, [10.1186/s12859-015-0451-1](https://doi.org/10.1186/s12859-015-0451-1) | enumerates protein backbones that satisfy interval distances; separate sign test for handedness | intervals are replaced by sample points, so it is not complete and proves no impossibility; the full set of measured constraints excluded every solution | account |
| Gao, Avigad, Clarke 2012, [arXiv:1204.3513](https://arxiv.org/abs/1204.3513); Gao, Kong, Clarke 2013, dReal, [10.1007/978-3-642-38574-2_14](https://doi.org/10.1007/978-3-642-38574-2_14); proofs from it, [arXiv:1409.6414](https://arxiv.org/abs/1409.6414) | interval constraint propagation for nonlinear rules: answers "impossible" or "possible up to a stated error"; a failed search becomes a proof tree | not chemistry; not every answer could be checked as a proof | abstracts; the third: account of a part |
| FloatLib, [arXiv:2609.19352](https://arxiv.org/abs/2609.19352) | in Lean 4: a system of inequalities is refuted by cutting a box into parts, with a certificate checked by the kernel | needs a bounded box; unknown whole numbers not mentioned | account of a part |
| LeanCert, [page](https://reservoir.lean-lang.org/@alerad/LeanCert) | in Lean 4: certified interval bounds | as above | page |

Not new, therefore: intervals in a matrix over atoms, their tightening by rules, the use of constraint networks for structures and for shapes, and kernel-checked refutation by cutting boxes. Not found in this search (which does not show that it does not exist): columns that stand for unknown atoms in unknown number inside such a matrix; one network that ties electron pairs, counts, kinds of atoms and distances together; impossibility proofs about molecules checked by a proof assistant this way.

A warning from Cassioli et al.: bounds that are slightly too tight make everything "impossible". For statements of impossibility every bound must err on the wide side and carry its source.

## Clifford (geometric) algebra and molecules (searched 2 January 2027)

Considered as the one type of value for all cells; not yet decided by the author.

| Source | What it has | Read |
|---|---|---|
| Dress, Havel 1993, "Distance geometry and geometric algebra", Found. Phys. 23, 1357-1374 | the link itself, by one of the founders of distance geometry for molecules | title only, from a reference list |
| Andrioni 2013, [arXiv:1305.1596](https://arxiv.org/abs/1305.1596) | places each next atom by turning and shifting; the second candidate is the mirror image in the plane of the three atoms before it; exact distances only, no experiments | account of the full text |
| Alves, Lavor 2017, [10.1007/s00006-016-0653-2](https://doi.org/10.1007/s00006-016-0653-2); Alves, Lavor, Souza, Souza 2018, "Clifford algebra and discretizable distance geometry" | geometric algebra for uncertain distances | title; abstract |
| Lavor et al. 2020, [10.1515/cmb-2020-0103](https://doi.org/10.1515/cmb-2020-0103) | conformal geometric algebra used to **shrink a distance interval** before the search; an empty intersection discards the branch; one worked example of five atoms ([0.7, 1.0] to [0.861, 0.963]) | account of the full text |
| Dorst 2019, "Boolean Combination of Circular Arcs using Orthogonal Spheres", [10.1007/s00006-019-0959-y](https://doi.org/10.1007/s00006-019-0959-y) | an arc (a piece of a ring) as one element of the conformal algebra; intersections of arcs; notes that from the sixth atom on the places are not spread evenly and the problem becomes one of probability | account of the full text |
| Costa, Bouwmeester, Lodwick, Lavor 2017, Inf. Sci. 415-416, 41-52 | possible conformations from uncertain distances by constraint interval analysis | title only |
| Wieser, Song 2022, [10.1007/s00006-021-01164-1](https://doi.org/10.1007/s00006-021-01164-1); Mathlib `LinearAlgebra.CliffordAlgebra` | Clifford algebra over any commutative ring, in Lean | abstract; the Mathlib file used |

So geometric algebra together with intervals of distances for known atoms of a protein is not new. Not found: the same algebra as the type of value of the electron-pair matrix as well, and groups of unknown atoms.

What the full texts add. These works use the **conformal** algebra: two more letters beside the three directions. There a point, a sphere and a circle are single elements, a circle is the product of two spheres, and the product of two points gives their distance. They need it because they place atoms in one common space, where shifts matter. In the site notation a cell is a vector from one atom to another, shifts cancel, and three directions are enough. Two limits of the conformal form for our use (from general knowledge, not from these papers): it has no ellipsoid among its elements, and our region of a chain between two atoms is one. In Mathlib both are the same definition with another quadratic form, so a later change would not change the type.

In all of them every atom is known and placed in a fixed order from the three before it, and the bond lengths and angles are exact. Electrons, unknown atoms and proofs of impossibility do not appear.

### What came after Dorst 2019 (searched 2 January 2027)

OpenAlex counts nine citing works and its list gave eight; the two of 2026 below were found by search.

| Source | Step | Read |
|---|---|---|
| Lavor, Alves, Fernandes 2022, [10.1016/j.eswa.2021.115993](https://doi.org/10.1016/j.eswa.2021.115993) | spheres with one spherical shell, in any dimension; linear algebra against geometric algebra | abstract |
| da Rocha, Lavor, Liberti, de Melo Costa, Secchin, Malliavin 2026, J. Glob. Optim., [10.1007/s10898-026-01651-4](https://doi.org/10.1007/s10898-026-01651-4), [arXiv:2508.09143](https://arxiv.org/abs/2508.09143) | for one atom the **exact** set of admissible angles, a finite union of intervals (arcs), before sampling; the sign of a torsion angle is the sign of a triple product; 21 proteins. Says itself that exhausting a sampled tree does not certify that the continuous problem has no solution | account of most of the text |
| Alves, Lavor 2026, Phil. Trans. R. Soc. A 384, 20250101, [10.1098/rsta.2025.0101](https://doi.org/10.1098/rsta.2025.0101); notebooks on [Dryad](https://datadryad.org/dataset/doi:10.5061/dryad.rxwdbrvrh) | spherical shells as objects in their own right: tighten each, reconcile in pairs, until **emptiness is certified** or a consistent family of intervals remains. The nearest known relative of our network | **read in full** (open access, CC BY 4.0) |
| Pepe, Lasenby 2023, [10.1002/mma.9608](https://doi.org/10.1002/mma.9608) | geometric algebra features for predicting protein coordinates | title |

Left open by Dorst and not found solved in this search: "arcs of arcs", the region of an atom when the atoms it is measured from are themselves only known to lie in regions. He proposed a probabilistic description. In the site notation this is the ordinary case (a cell is a vector between two atoms that both may move, and a group is a region), and it is handled by the rule that paths add up; whether the bounds stay narrow enough to be useful is not tested.

### Alves and Lavor 2026, read in full

- Setting: spheres with exact centres and radii, whose intersection is sigma, and any number of shells with exact centres and interval radii, in any dimension. For one shell the admissible radii end where a polynomial of degree four with even powers only is zero. Shells are then compared in pairs, one pass over the pairs.
- Centres are exact throughout: the "arcs of arcs" left open by Dorst are not treated. No directions, no handedness, no electrons, no unknown atoms, no proof assistant.
- Their example in three dimensions was recomputed here in two ways (their Algorithm 1 written anew; and directly along the whole circle sigma). Both give the printed result: [4.2, 4.569], [6.023, 6.2], [7.722, 7.776]. It is usable as an outside test.
- **Pairs are not enough.** Shells that meet in every pair need not have a common point. In 3650 random cases with three shells (own code, 2 January 2027) the algorithm as printed returned a consistent family of intervals in 71 where the three have no common point; it never called a non-empty case empty. So "no intersection" from it can be trusted, while intervals returned do not show that a solution exists. The abstract calls the method a decision test. To be checked again, and with the authors, before anything is said of it in print.
- For us: after the pairwise step the remaining region must still be split and examined, or an example given (SPEC 12.6: possible only with an example).

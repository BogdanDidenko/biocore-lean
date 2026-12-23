# The reaction library (`BioCoreMaterial/Rhea/`)

Not part of the core: every theorem here is conditional on formulas copied from ChEBI and reactions copied from Rhea, and no core theorem uses any of them.

Every master reaction of Rhea release 143 (2026-11-04), read with the formulas and charges of ChEBI release 257, and given to the Lean kernel. For each reaction inside the grammar there is one theorem, proved by `decide`:

    rhea_<id>_isBalanced : FSum.IsBalanced rhea_<id>        or        rhea_<id>_unbalanced : ¬ FSum.IsBalanced rhea_<id>

By `BioCore.Bridge.isBalanced_real`, each balanced reaction is also balanced as a matrix equation over the real numbers.

## Result

| Class | Reactions |
|---|---|
| Proved balanced | 18,595 |
| Proved unbalanced | 6 |
| Not expressible | 404 |
| Total (master reactions of `rhea-directions.tsv`) | 19,005 |

Not expressible, by first reason: a polymer participant 289; a symbolic coefficient (n, 2n, n+1) 77; a ChEBI entry without a formula 33; a ChEBI accession absent from release 257 as a primary identifier 5.

`results/rhea_results.parquet` has one row per reaction: class, reason, theorem name, file, Rhea status, EC numbers, equation, terms, and the flags below.

## How to read it

- **Agreement with Rhea is the expected outcome.** The source is curated, so the confirmations are a check of the library and not a finding.
- **The six unbalanced reactions.** Three are Preliminary records that Rhea itself flags as unbalanced (RHEA:33095, 42428, 42456). Three are Approved iron-sulfur cluster reactions (RHEA:16585, 22076, 71239) where the ChEBI 257 formula carries a different hydrogen count from the copy of the formula inside Rhea. That is a mismatch between two databases. Looked up again on 2026-12-22 (ChEBI and Rhea web services): the ChEBI formulas of all participants are the same as in release 257, the charge is balanced in all three, and the hydrogen imbalance (−4, −2, +6) equals the difference of the hydrogens that ChEBI's formulas carry for the cluster entities ([4Fe-4S] `H4Fe4S4`, [3Fe-4S] `HFe3S4`, L cluster `CH6Fe8S9`, [2Fe-2S] `Fe2S2`). So it is not drift between releases; whether those hydrogens belong in the formulas is for the curators, and nothing here says that a record is wrong.
- **1,249 reactions balance trivially**: the same species stand on both sides (1,229 are transport reactions). The library has no compartments, so these theorems carry no information.
- **3,375 reactions have a macromolecule participant** (a protein, a nucleic acid). It is represented by its reactive parts, each a ChEBI entry; the rest of the macromolecule is taken to be the same on both sides, which is also how Rhea writes these reactions.
- **2,600 reactions use a generic group.** ChEBI's `R` (generic group), `X` (generic halogen) and `A` (generic hydrogen acceptor) are conserved pseudo-quantities 1000, 1001 and 1002. Balance in them means equal counts of generic groups on both sides, not that the groups are the same group.
- **A rule was changed after counts were known.** The rules were written down before any reaction reached the kernel. They admitted `R` and `X` only. The generator then showed that 477 reactions were excluded because of the symbol `A` in two ChEBI entries (CHEBI:13193 hydrogen acceptor, CHEBI:17499 hydrogen donor). `A` was admitted before any of these reactions was given to the kernel. Under the original rules the counts are 18,119 balanced, 5 unbalanced, 881 not expressible; the table keeps both classifications for every row (`class_frozen_choices`).
- **A balanced reaction is not a reaction that happens.**

## Grammar

A reaction is expressible when every coefficient is a positive integer, every participant is a small molecule or a macromolecule with reactive parts, and every ChEBI entry has a charge and a formula of this form:

```
formula    = part , { "." , part } ;
part       = [ multiplier ] , item , { item } ;
item       = symbol , [ count ] ;
symbol     = one of the 118 element symbols | "R" | "X" | "A" ;
```

Formulas with brackets (repeat units, isotope labels) and any other symbol are not expressible. Formulas and charges come from ChEBI `chemical_data.tsv.gz` only. Compartments are dropped. A species is written as pairs (quantity, amount) in order of first occurrence, then `(0, charge)` if the charge is not zero.

## Files

| File | Content |
|---|---|
| `BioCoreMaterial/Rhea.lean` | root: imports the whole library |
| `Basic.lean` | hand-written helper lemmas and the pseudo-quantity numbers |
| `Species00.lean` … `Species.lean` | one `Species` per ChEBI accession used by Rhea |
| `Chunk0001.lean` … `Chunk0063.lean` | 300 reactions per file, each with its theorem |
| `Balanced.lean` | `balancedLibrary` and `balancedLibrary_all : ∀ r ∈ balancedLibrary, FSum.IsBalanced r` |
| `KernelSpecies.lean` | the species of `BioCoreMaterial/Tables/Monomers.lean` equal the library species of the same accession |

All but `Basic.lean` are written by `tools/gen_rhea.py` from the Rhea RDF and the ChEBI flat files, which are not in the repository (Rhea: https://ftp.expasy.org/databases/rhea/, ChEBI: https://ftp.ebi.ac.uk/pub/databases/chebi/flat_files/). The generator has not been rerun since the files were converted to Lean modules and renamed in place; it was changed to write the same form.

Data: Rhea and ChEBI, both CC BY 4.0; see `NOTICE.md`.

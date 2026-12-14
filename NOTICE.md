# Notice: third-party data, code and names, and their terms

This repository contains data copied from public databases. Each stays under its own terms, as found on 2026-11-22.

| Source | What is used here | Where | Terms as stated by the source |
|---|---|---|---|
| ChEBI, release 257 (EMBL-EBI), http://www.ebi.ac.uk/chebi | formulas and charges of chemical entities | `BioCore/Tables/Monomers.lean`, `BioCore/Rhea/Species*.lean`, `BioCore/Sites/Data.lean`, `tools/monomers_chebi257.tsv` | Creative Commons Attribution 4.0 International (licence file of the release) |
| Rhea, release 143 (SIB Swiss Institute of Bioinformatics), https://www.rhea-db.org | master reactions: participants, coefficients, status | `BioCore/Rhea/Chunk*.lean`, `results/rhea_results.parquet` | Creative Commons Attribution 4.0 International (Rhea "License & Disclaimer" page); data are provided for research, educational and informational purposes, not for medical use |
| UniProtKB, release 2026_04 (UniProt Consortium), https://www.uniprot.org | the controlled vocabulary of residue modifications (`ptmlist.txt`: correction formulas and mass differences); the two chains of human insulin (P01308) | `BioCore/Tables/PTM.lean`, `BioCoreTest/Mass.lean` | Creative Commons Attribution 4.0 International (UniProt licence page) |

A data definition in a Lean file is an assumption copied from the source. The Lean kernel checks what follows from it. It does not check that the formula describes the real molecule.

Please cite the sources when you reuse these data: ChEBI (Hastings et al., Nucleic Acids Research 2016, doi:10.1093/nar/gkv1031), Rhea (Bansal et al., Nucleic Acids Research 2022, doi:10.1093/nar/gkab1016).

Isotope and electron masses in `BioCore/Tables/Masses.lean` and `BioCore/Tables/Isotopes.lean` are copied from the python package `periodictable` 2.1.0 (public domain), which takes them from the AME 2020 atomic mass evaluation (Wang et al., Chinese Physics C 45, 030003, 2021).

## Code and names

- **Mathlib** (tag `v4.36.0`, commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`, Apache License 2.0) is a build dependency fetched by `lake`. No file of Mathlib is included in this repository.
- **facebookresearch/atlas-lean** (commit `b00c08307e0efcef79c2b5160f97ea0a8ddd2b4b`): the names `IsBalanced`, `amountAfterExtents`, `mulVec_add_smul_of_isBalanced`, `mulVec_amountAfterExtents_of_isBalanced`, `IsBalanced.intCast`, `exactMass`, `nominalMass` and `massNumber`, and the form of the statements in `BioCore/Theory/Balance.lean`, follow that library so that the two can be read side by side. The proofs were written for this repository. No file of `atlas-lean` is included and it is not a dependency.

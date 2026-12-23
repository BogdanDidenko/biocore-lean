# Notice: third-party data, code and names, and their terms

This repository contains data copied from public databases. Each stays under its own terms, as found on 2026-11-22.

| Source | What is used here | Where | Terms as stated by the source |
|---|---|---|---|
| ChEBI, release 257 (EMBL-EBI), http://www.ebi.ac.uk/chebi | formulas and charges of chemical entities | `BioCore/Tables/Monomers.lean`, `BioCore/Rhea/Species*.lean`, `BioCore/Sites/Data.lean`, `tools/monomers_chebi257.tsv` | Creative Commons Attribution 4.0 International (licence file of the release) |
| Rhea, release 143 (SIB Swiss Institute of Bioinformatics), https://www.rhea-db.org | master reactions: participants, coefficients, status | `BioCore/Rhea/Chunk*.lean`, `results/rhea_results.parquet` | Creative Commons Attribution 4.0 International (Rhea "License & Disclaimer" page); data are provided for research, educational and informational purposes, not for medical use |
| eQuilibrator training data for the component contribution method, version 1.1 (Zenodo, doi:10.5281/zenodo.5495826), values compiled from the NIST Thermodynamics of Enzyme-Catalyzed Reactions Database | measured apparent equilibrium constants of three aconitate hydratase reactions (298.15 K, pH 7.4) and bounds derived from them | `BioCore/Tables/Equilibrium.lean` | Creative Commons Attribution 4.0 International (Zenodo record) |
| UniProtKB, release 2026_04 (UniProt Consortium), https://www.uniprot.org | the controlled vocabulary of residue modifications (`ptmlist.txt`: correction formulas and mass differences); the two chains of human insulin (P01308) | `BioCore/Tables/PTM.lean`, `BioCoreTest/Mass.lean` | Creative Commons Attribution 4.0 International (UniProt licence page) |

A data definition in a Lean file is an assumption copied from the source. The Lean kernel checks what follows from it. It does not check that the formula describes the real molecule.

Please cite the sources when you reuse these data: eQuilibrator (Beber et al., Nucleic Acids Research 2022, doi:10.1093/nar/gkab1106), the NIST TECRDB (Goldberg, Tewari and Bhat, Bioinformatics 2004, doi:10.1093/bioinformatics/bth314), ChEBI (Hastings et al., Nucleic Acids Research 2016, doi:10.1093/nar/gkv1031), Rhea (Bansal et al., Nucleic Acids Research 2022, doi:10.1093/nar/gkab1016).

Isotope and electron masses in `BioCore/Tables/Masses.lean` and `BioCore/Tables/Isotopes.lean` are copied from the python package `periodictable` 2.1.0 (public domain), which takes them from the AME 2020 atomic mass evaluation (Wang et al., Chinese Physics C 45, 030003, 2021).

## Code and names

- **Mathlib** (tag `v4.36.0`, commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`, Apache License 2.0) is a build dependency fetched by `lake`. No file of Mathlib is included in this repository.
- **facebookresearch/atlas-lean** (commit `5bb0413ff5c4659cb8c3180ebdc4be76e82d3c6a`) is a build dependency fetched by `lake`, with its own dependencies cslib and Physlib (tag `v4.36.0`). No file of `atlas-lean` is included in this repository. BioCore imports from it: `Chemistry.Stoichiometry.IsBalanced`, `amountAfterExtents`, `mulVec_add_smul_of_isBalanced`, `mulVec_amountAfterExtents_of_isBalanced` (`PhyslibExt/Chemistry/Stoichiometry/Balance.lean`); `Matrix.exists_nonneg_mulVec_eq_iff` (`MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean`); `not_containsLoop_iff_certificates`, `ContainsLoop` and `IsThermodynamicallyFeasibleFor` (`Domains/Biology/Dynamics/`); `open_elemental_balance` (`Domains/Chemistry/ProcessBalances/OpenElementalBalance.lean`); `reactionEnthalpy`, `hess_law`, `reactionEnthalpy_shift_of_isBalanced` and `kirchhoff_law` (`PhyslibExt/Chemistry/Thermodynamics/Thermochemistry.lean`). The full map is `docs/reused.md`. The names `exactMass`, `nominalMass` and `massNumber` follow that library; their definitions here are BioCore's own. The `LICENSE` of atlas-lean is the Apache License 2.0 preceded by one line of its own: "Codebase is not intended for use to train, fine-tune, distill, evaluate, or otherwise develop ML models". Its `NOTICE` file lists retained source attributions. Both apply to atlas-lean, not to the files of this repository.

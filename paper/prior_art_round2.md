# Prior art, second round (26 December 2026)

Source: a second literature search run for us. Unless marked otherwise, WE HAVE NOT READ these papers; what is said of them comes from that search and must be confirmed in the paper before it is cited as fact. DOIs listed in `references_verified.json` resolve at Crossref.

## Verdict on our four novelty claims

| Claim | Stands? | Wording to use |
|---|---|---|
| No published count of calculated elemental-analysis values that contradict the printed formula | Yes | Earlier work compares found with calculated (Kandioller 2022; Kuveke 2022), never calculated with formula |
| No cross-paper audit of binding-table identities | Only as "no published count" | The SCORPIO database curators checked ΔG = ΔH − TΔS entry by entry and annotated failures, but published no count (Olsson et al. 2008) |
| No published count of violated cycles in TECRDB | Only as "no published count with a stated tolerance" | openTECR curators flag single records by a leave-one-reaction-out network fit (GitHub issues); a 2026 preprint audits Haldane relations on 21 records (Simons & Washburn, arXiv:2607.02784) |
| No proof-assistant-checked refutation of published numbers | Yes | Lean chemistry work verifies theory or software (Bobbin 2024; LeanBET arXiv:2605.16169; reactors arXiv:2509.01130; ChemLean arXiv:2612.24774) |

## Items to cite or to set ourselves apart from

1. Christmann 2024/2025, Org. Lett. 27, 4 (10.1021/acs.orglett.4c03458): READ IN FULL by us. Companion editorial in the same issue (Org. Lett. 2025, 27, 1–3; DOI not verified).
2. Olsson, Williams, Pitt & Ladbury 2008, J. Mol. Biol. 384, 1002 (10.1016/j.jmb.2008.09.073): SCORPIO, 405 ITC experiments on 254 complexes in the 2007 release; curators' comments include "ΔG != ΔH − TΔS … Authors contacted". No aggregate count.
3. Olsson, Ladbury, Pitt & Williams 2011, Protein Sci. 20, 1607 (10.1002/pro.692): 171 interactions; about compensation, not arithmetic.
4. Kandioller, Theiner, Keppler & Kowol 2022, Inorg. Chem. Front. 9, 412 (10.1039/D1QI01379C): literature survey is one paragraph: "about 5–10 % of the publications show elemental analysis data where most or all values deviate ≤ 0.10 % from the theoretical calculation"; number of papers and journals not given. Own measurements: six pure compounds, six instruments; typical deviations 0.05–0.20 %.
5. Kuveke et al. 2022 (full text on disk): 47 of 436 results failed ±0.4 % (10.8 %) [number from the search; check in the text].
6. Chirico, Frenkel et al. 2013, J. Chem. Eng. Data 58, 2699 (10.1021/je400569s): NIST TRC checks of submitted thermophysical data for five journals; "significant problems identified in roughly one-third" of nearly 1,000 articles per year. Closest institutional analogue.
7. Robien 2021, Molecules 26, 3413 (10.3390/molecules26113413): automated review of 10,039 published 13C spectra; 1.3–3.4 % of compounds with a gross deviation across six journals.
8. Fritzemeier et al. 2017, PLoS Comput. Biol. 13, e1005494 (10.1371/journal.pcbi.1005494): energy-generating cycles in 350 published metabolic models.
9. Gevorgyan, Poolman & Fell 2008, Bioinformatics 24, 2245 (10.1093/bioinformatics/btn425): stoichiometric inconsistency of reaction sets.
10. Jenkinson & Goutsias 2011, BMC Syst. Biol. 5, 64 (10.1186/1752-0509-5-64): a published kinetic model violates its Wegscheider conditions.
11. Anaya 2016, GRIMMER (10.7287/peerj.preprints.2400v1); Heathers et al. 2018, SPRITE (10.7287/peerj.preprints.26968v1): preprints.
12. Katsnelson 2022, ACS Cent. Sci. 8, 1569 (10.1021/acscentsci.2c01438): news feature on the elemental-analysis debate. Drinkel et al. 2013, Organometallics (10.1021/om4000067): the "just make up an elemental analysis" Supporting Information; a correction followed and the editors reported no evidence of falsified analyses.
13. Gans et al. 2025, Database baaf061 (10.1093/database/baaf061): curation errors in PDBbind protein–protein affinities (database against paper, not identities within a paper).
14. Manoj et al. 2026, arXiv:2610.34642: physical identities used to catch errors in literature-mined materials data; no formal proof. Preprint.
15. Wang et al. 2025, Sci. Data (10.1038/s41597-025-06245-5): NMRexp, extraction from about 200,000 Supporting Information files; benchmark for extraction accuracy.
16. Spek 2003, J. Appl. Cryst. 36, 7 (10.1107/S0021889802022112): checkCIF/PLATON, the crystallographic analogue of automated validation.
17. Du et al. 2018, Biophys. J. (published version of the bioRxiv preprint; DOI in `references_verified.json`): curated TECRDB for missing conditions and errors.

## Not searched in that round (so "not found" means nothing)

Chemical-database structure/formula error studies; checkCIF alert-rate studies; BindingDB/MOAD/PDBcal curation; Active Thermochemical Tables; MEMOTE prevalence; Carlisle-type checks; PubMed Central XML against publisher PDF; content analyses of chemistry errata.

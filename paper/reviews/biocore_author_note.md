## Note for the author (remove before submission)

**Read in full** (main text as extracted from PubMed Central, without figures and supplementary files): Fritzemeier *et al.* 2017 [1], Swainston *et al.* 2016 [21], Levering *et al.* 2016 [22], Nogales *et al.* 2008 [23]. Christmann 2024 [10] was read in full according to the prior-art notes.

**Cited but not read in full:** [2] MEMOTE; [3] Beard *et al.*; [4] Noor *et al.* 2012; [5] Gevorgyan *et al.*; [6] Jenkinson & Goutsias; [7] Noor *et al.* 2013 and [8] Beber *et al.* (only the cited statements were checked in the full text); [9] Olsson *et al.*; [11] Bobbin *et al.*; [12–15] preprints; [17] Dvorak & Kolmogorov; [20] Duarte *et al.* (no full text on disk; the statement on availability comes from the case-study notes); [24] CarveMe; [25, 26] Goldberg *et al.*; [28–32] the five sources of binding rows; [33] Kandioller *et al.*; [34] Ebrahim *et al.*; [35] MONGOOSE; [36] Du *et al.*; [37] Simons & Washburn; [38] preprint.

**Places where the sources disagreed, and what this text does:**

1. *Axiom check.* The case-study notes say that the model-cycle theorems use standard axioms only. The automatic check (`BioCoreTest/Axioms.lean`) does not import `ModelEnergyCycles.lean`, so it does not cover them. Section 2.3 says so.
2. *Reader comparison.* The plan says that reader output is compared with libSBML for every file used. The case-study notes list the two diatom files, an SBML version of RECON1 and four others, but not the two JSON files that the examples use. Section 3.2 follows the notes.
3. *Number of laws.* The plan counts two laws for the TECRDB cycles and one for the binding rows. The Lean files describe them as laws C, S and E, and as laws S and E. The text keeps the levels of the plan and explains the difference in section 4.2.4; for binding rows it names the relation used.
4. *Factor 3.* The Lean theorems for the cycles are at a factor 1.5 only. The refusals at a factor 3 are ordinary arithmetic, and the text says so.
5. *Recon 1.* The case-study notes say that the ATP yield is infinite "on every carbon source". Table 2 of Swainston *et al.* marks several fatty acids as not present in Recon 1. The text says "each of the listed carbon sources that the model contains".
6. *Levering* et al. The article reports that ATP could not be produced without inputs; the deposited file permits it. The case-study notes do not mention this. Section 4.1.3 reports both.
7. *Withdrawn files.* The Lean header says that the four files carry no bounds. The notes add that seven of the eight files flagged at first had none. The text gives both facts.
8. *MONGOOSE and Ebrahim* et al. The sources name this precedent in one sentence only, and neither work is in the verified reference list.

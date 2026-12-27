# Independent recheck: TECRDB cycles

Own script: `/tmp/recheck/check.py` (python3 -I; no existing analysis script read or reused).

## Verdict
All claimed numbers in items 1-3 are CONFIRMED. No DIFFERS, no COULD NOT CHECK.
The Lean proofs were not compiled (not requested); their numerical content was checked with fractions.

## 1. Counts
| item | claimed | recomputed | status |
|---|---|---|---|
| records used | 3,975 | 3,975 | CONFIRMED |
| distinct reactions | 500 | 500 | CONFIRMED |
| cycles of three | 40 | 40 | CONFIRMED |
| cycles of four | 124 | 124 | CONFIRMED |
| cycles with a matched condition | 28 | 28 | CONFIRMED |
| refused beyond 1.25 / 1.5 / 2 / 3 | 13 / 11 / 6 / 5 | 13 / 11 / 6 / 5 | CONFIRMED |

The cycle counts are the same whether "no smaller cycle" means no smaller +1/-1 cycle or no smaller linear dependency.

## 2. Eleven cycles
The eleven Lean namespaces are exactly the cycles refused beyond 1.5.
For every row below: listed records = matched records at the stated condition (IDs, reference, K', T, pH, reversed flag);
no record-centred condition has a smaller gap; `stoich` matches the reactions; `loop` closes; `lo`/`hi` (and `lo3`/`hi3`)
contain the widened interval with excess at most 1e-4 per side; `mix` (and `mix3`) make every reaction strictly negative
at both ends of the bounds, which contain the data interval. Exact fractions; logarithms taken to 60 digits
(smallest containment margin 1.6e-7).

| cycle | gap (header) | largest refused factor (header) | factor-3 block | status |
|---|---|---|---|---|
| 54 | 897.96 (898) | 5.4741 (5.47) | yes | CONFIRMED |
| 26 | 509.09 (509.1) | 4.7501 (4.75) | yes | CONFIRMED |
| 29 | 65.333 (65.33) | 4.0276 (4.02) | yes | CONFIRMED |
| 48 | 92.857 (92.86) | 3.1042 (3.10) | yes | CONFIRMED |
| 40 | 27.922 (27.92) | 3.0338 (3.03) | yes | CONFIRMED |
| 77 | 13.770 (13.77) | 2.3969 (2.39) | no (below 3) | CONFIRMED |
| 154 | 14.522 (14.52) | 1.9521 (1.95) | no | CONFIRMED |
| 122 | 5.9163 (5.916) | 1.8086 (1.80) | no | CONFIRMED |
| 153 | 7.4378 (7.438) | 1.6514 (1.65) | no | CONFIRMED |
| 49 | 7.1069 (7.107) | 1.6328 (1.63) | no | CONFIRMED |
| 127 | 3.7904 (3.79) | 1.5592 (1.55) | no | CONFIRMED |

The header factors are rounded down (4.0276 is written 4.02, 2.3969 as 2.39), which is right for "refused up to".
Text that rounds to nearest would give 4.03, 2.40, 1.81, 1.56.

`tecrdb_cycles_refused.csv` (checked as well): all 11 rows agree on gap, factor, number of reactions, T, pH,
conditions tried, record count, sources and refused_at_3.

## 3. Worked example
| item | claimed | data | status |
|---|---|---|---|
| 2-propanol, NAD (tecrdb:1966, 298.15 K, pH 8.0) | 0.53 | 0.53 | CONFIRMED |
| 2-propanol, NADP (tecrdb:1674, pH 8.02) | 0.551 | 0.551 | CONFIRMED |
| homoserine, NAD (tecrdb:4126, pH 7.9) | 0.0088 | 0.0088 | CONFIRMED |
| homoserine, NADP (tecrdb:4127, pH 7.9) | 0.00063 | 0.00063 | CONFIRMED |
| quotient 0.53/0.551 | 0.962 | 0.96189 | CONFIRMED |
| quotient 0.0088/0.00063 | 14.0 | 13.968 | CONFIRMED |
| gap | 14.5 | 14.522 | CONFIRMED |

All four are read in the direction alcohol + NAD(P) = ketone or aldehyde + NAD(P)H, as in the data table.

## One point for the text (not an error in any number)
The rule does not say which condition is taken when several share the smallest gap. This happens in several of the
eleven cycles, and in cycles 40, 48, 54 and 127 the tied conditions give different reaction intervals, hence
different possible `lo`/`hi`. Gaps, factors and counts are unaffected. The listed condition is always one of the
tied ones (apparently the first in order of T, pH); the rule should state the tie-break.

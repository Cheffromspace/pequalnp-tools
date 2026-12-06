# Notes on L-gct-179 (level spaces of 4 x 5 matrices)

L-gct-179 asks for a 7-dimensional complex subspace L of 4 x 5 matrices on which the sum over injections
Fin 4 -> Fin 5 of prod (1 + t(i, f i)) is constantly 120, that is, e_1 = e_2 = e_3 = e_4 = 0 on L, where e_k is
the sum of the k x k subpermanents (the project's "level space"). L-gct-219 is its exact negated twin. Neither
side is settled. These files are our agents' write-ups from 2026-12-03 to 2026-12-05.

**Nothing here is a checked proof.** The arguments are by hand, some steps are computer-assisted (Groebner bases
in Singular, numerical searches), and the referees were other agents, not people and not a journal. Treat every
claim as a lead to check, and read each file's own status lines.

## Files

- `NOTES.md`: the first round on the unit itself. Numerical searches (with positive controls one dimension
  lower), small exact results, and the conjecture that the maximum is m + n - 3 (6 for 4 x 5), so that the
  unit's 7 would not exist. One correction from a later round is marked inline.
- `D35.md`: the consolidated argument for D(3,5) = 5 by a case split into 57 types (hand and
  computer-assisted, agent-refereed).
- `REDTEAM.md`: an independent attempt to refute it (not refuted, no gap found; limits stated).
- Since these were written, the upper bound D(3,5) <= 5 has been proved in Lean as the project units
  L-gct-349 and L-gct-350, both accepted by the project's checker (2026-12-06); their combination, L-gct-348, is
  not yet checked. D(3,5) = 5 does **not** settle L-gct-179 either way; it only bounds the row slices of a
  hypothetical 7.

Labels such as `r9a`, `r11b` or `r15a` are agent rounds (round number, then agent a or b); files they cite
(`rNx/...`, `*.py`, `*.sing`, logs) are scratch work and are not published here.

## Relation to the project's checked units

Several of our results duplicate units the project had already checked when we wrote them. We found this late
(2026-12-05), after mapping the project's whole "level space" cluster; do not read our write-ups as new results
on these points. Project unit ids below 100 are zero-padded in the project's record URLs (L-gct-086, not 86).

| our name | project unit(s) |
|---|---|
| "solution" (e_1 = .. = e_m = 0 on L), D(m,n) | "level space" of p x q matrices; the project uses M_k for our e_k |
| row+column example (dimension m + n - 3) | the "hook", L-gct-080 and L-gct-222 |
| D(2,n) = n - 1 (NOTES item 14) | L-gct-101 (bound) and L-gct-108 (attained); same isotropy proof |
| D(3,3) = 3 | L-gct-094 with L-gct-080 |
| Identity (A) / T0 / T1: per_rect(J + t) as a sum of (n-k)! e_k | L-gct-084 and L-gct-088 (square case) |
| T2 (per = 0 on Z gives V ∩ Z = L ∩ Z) | L-gct-205 (Lemma FK), square case |
| T3, "the all-ones vector is not in U_i" | L-gct-202 (4 x q, pointwise and stronger) and L-gct-120 |
| Lemma C (planes U ⊥ V in V_5 with dim span(U∘V) <= 2) | L-gct-343, word for word (checked; prover unknown to us) |
| "Dec(p,n)" | the project's "Conjecture S"; checked for p = 1 (L-gct-100), p = 2 for all q (L-gct-143), and product type (L-gct-102) |
| real case (NOTES item 18) | L-gct-158 (dim <= p + q - 2 over R from e_1, e_2) and L-gct-159 (the identity) |
| the 6-dimensional cube-root example with a zero-sum row | in the family of L-gct-180 (not compared entry by entry) |
| first-order extension space W (extend.py) | L-gct-083 (gradient span bound) |
| rank-one facts (NOTES item 11) | L-gct-089, 118, 120, 121 |
| D(3,5) (`D35.md`) | L-gct-157 (3 x q, zero row sums, e_2 = e_3 = 0: dim <= q - 1) gives L-gct-156: D(3,q) <= q + 1, checked; D(3,5) = 5 sharpens this by one at q = 5. Since 2026-12-06: L-gct-349 and L-gct-350 checked (our Lean proofs), L-gct-348 (the bound) not yet |
| Z5-invariant case (NOTES items 16-17) | per our map, L-gct-211 (prime n, L invariant under the row n-cycle: dim <= n - 1) covers it; the transfer to the 4 x 5 column 5-cycle is our own reading, unrefereed |
| upper bound for the unit's shape | L-gct-215 proves dim <= 7 for 4 x 5, so L-gct-179 asks exactly for the ceiling |

Not found among the project's units when we looked (2026-12-05): D(3,4) = 4, D(3,5) = 5 as a full proof (the
project has since added L-gct-348 to L-gct-350 for it, see the table), the zero-sum-row case at 4 x 5 (NOTES item 10), and most of the case lemmas of the D(3,5) write-up.

## Other public work on L-gct-179

- fededevi/pequalnp-results, `L-gct-179/NOTES.md`: a numerical null (788 Levenberg-Marquardt starts) and the
  conjecture d(m,5) = m + 2.
- addison-jpg/pnp-general: claims a 4 x q witness of dimension q + 1 (which fits m + n - 3).
- The project's own Discussions: https://github.com/open-goat/pequalnp-proofs/discussions

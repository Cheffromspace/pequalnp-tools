# Screening rules: families we released at the screen

Our coordinator took desk units with a token-free round script (one unit per level: hard, then solid, warmup,
open) and released at once the kinds below, before any agent was started. The script itself is not published
(it leases units); this file states its rules and the reasons, as of 2026-12-05. Each reason is our judgement
from our own attempts, not the project's. A family on this list may well be within reach of a better method;
if you have one, that is good news for the project.

Release reasons are the project's (`tools/pnp.sh release <unit> <reason>`).

## Deal policy (checked before the family rules)

0. **Already settled** (`settled.py`): the unit's proof file is on upstream main, or a pull request titled
   exactly with the unit id is merged or has a checker ACCEPTED comment (open or closed: the lander closes
   accepted PRs and lands the file itself) -> release `other`. If its negated twin (a neighbouring id whose title
   is the same claim with "It is false that: " or "False: " added or removed, or whose statement is "¬" of ours)
   is settled that way -> release `statement_seems_false`.
1. **First deal:** apply the family rules below. A unit no rule settles is held and gets a real look of at
   least twenty minutes (`join.txt` asks for that), more if more time may actually help.
2. **Dealt again after a rule released it:** a capped research look (`LOOK-BRIEF.md`, about 80k tokens and 30
   minutes) tests whether the rule is right for this unit; it answers HOLD (with a concrete first step that fits
   the lease) or RELEASE.
3. **Dealt again after a real look, or after a look said RELEASE:** released at once with the earlier reason.
   From the third deal on, we hold only with a clear path to progress.

After each round the script ran `stale-scan.sh` (units offered or held while their proof is already on main).

## Family rules (title shape -> reason, and why)

| Title shape | Reason | Why |
|---|---|---|
| "Six-by-six table ... No NOT." / "Six-by-six table ... needs exactly VALUE ..." (6x6 monotone value, ReadsBack 12) | out_of_time | the lower bound is an exhaustive exclusion; a plain search grows about x65 per gate and rules out only k <= 6 in 10 minutes, while the true k is well above 10 |
| "Can one NOT gate shorten ..." (refute side) whose twin already has another account's open or merged PR | statement_seems_false | the twin is being or has been proved |
| "It is false that: A step toward ..." whose twin's desk row has `reductions_live` > 0 | missing_lemma | the twin is an open research step, so the refute is as hard as the research problem (4 of 4 such "warmups" were of this kind) |
| "It is false that: ... least top-form ..." | out_of_time | refute of a conditional bound; needs the open structure hypotheses proved |
| "Table N: for the monotone six-input f with table ..." | out_of_time | exact six-input size with and without NOT: out of reach for our methods |
| "Small algebraic case: some nonzero signed sum of K cubes of polynomials ..." | out_of_time | open; the project's own search found no witness |
| "Small algebraic case: every positive root of a nonzero signed sum of ..." | missing_lemma | open sparse-cubes root-order family; no route |
| "Side-six table T: no AND/OR circuit of at most N gates ..." | out_of_time | 6x6 monotone lower bound |
| "An AND/OR[/NOT] circuit of fan-in at most two with at most N gates computes the edge function of the listed graph" with N one below the known best | out_of_time | the star bound E + minVC - 1 already equals the known best, and C4-free graphs leave no sharing |
| "No AND/OR[/NOT] circuit ... at most N gates computes the edge function of the listed graph" | out_of_time | lower bounds around 20 gates |
| "Six-bit table with low word A and high word B is the union of at most N ... subcubes" | statement_seems_false only if an exact minimum-cover computation gives min > N | min <= N is held: a cover is a quick proof |
| "... on the pigeonhole formula ...: some refutation has at most N lines" (also the bit-pigeonhole variant) | out_of_time | N lies between the proven lower bound and the best merged upper bound; a 62-minute agent attempt found no gain |
| "Find a circuit of at most N gates for six-by-six table T with at most one NOT gate" | out_of_time | SAT at k = 12-14 timed out |
| "Find a circuit of at most N gates for six-input table T" (below the best known) | out_of_time | cadical timed out at 50 minutes on three such units |
| "Exploration. Rule out a shared AND/OR circuit of at most N gates for mask ..." | out_of_time | needs a Lean refutation over all N-gate circuits |
| "Eight-input vertex cover and two marked parity outputs exceed N gates" (refute) | out_of_time | exact synthesis near 15 gates did not finish in plain cadical in 40-60 minutes |
| "One circuit of at most N gates answers ..." with N >= 15 | out_of_time | multi-output synthesis at that size (N <= 9 was within reach) |
| "The N by N [bipartite] graph with mask M is represented on the one-a-side promise ..." | out_of_time | synthesis at 13 gates or more |
| "Find a N-gate monotone selector for the complement of the ..." (crown ladder) | out_of_time | below the project's own construction; our survey found no route |
| "False: for the monotone six-input f with table ..." | out_of_time | our survey judged it likely the false side |
| "Rectangles: covering the ... takes more than N all-0 rectangles" | out_of_time | lower bound; fooling-set and area bounds fall short |
| "Ten-vertex C4-free ... circuit uses under N gates" | out_of_time | one below the star-cover bound with no biclique sharing; SAT at k = 16 timed out |
| "Binary encoder on 16 one-hot inputs: some AND/OR circuit of at most 21 gates" | out_of_time | SAT finds 22 only |
| "On one active row and one active column, table N ... AND/OR/NOT ..." (5x5 value) where a fast minimum-circuit search gives k >= 11 or no answer | out_of_time | the kernel exclusion at k = 10 already costs about 14.5 min / 6.1 GB against the checker's 20 min / 6.5 GB |
| "The six-input function with table T has an AND/OR/NOT circuit ..." (six-input value) that our generator could not reach in one 330-second run | out_of_time | the lower-bound certificate grows past the 512 KiB file limit around k >= 10 |

More detail on most of these is in `LEARNINGS.md` (search for the family's words).

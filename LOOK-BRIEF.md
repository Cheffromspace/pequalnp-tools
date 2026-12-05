# Brief: second-deal research look (fresh agent, e.g. Fable; 2026-12-04)

The rounds dealt us a unit again that our screen had released AUTOMATICALLY by one of its family rules (the rule and
its reason are in our work record and in SCREENING.md). Your job: test whether that rule is right for THIS unit.
Research and ponder whether there is a real avenue to progress, or reject it. You do NOT prove it and you do NOT
touch the desk. If you find the rule itself too pessimistic for the whole family, say so in one extra line
(FAMILY: ...), so the coordinator can change the rule.

The coordinator gives you: the unit id, its title and statement, and the earlier record line(s) with the release reason.
Read: the unit record in `<workspace>/pequalnp-proofs/.pnp/<unit>.json`, any `work-<unit>/` notes,
`LEARNINGS.md` lines that mention the family, and merged siblings in `pequalnp-proofs/lean/PEqualNP/Outside/` (grep,
excerpts only). Check upstream main and open pull requests for the unit (`gh pr list -R open-goat/pequalnp-proofs
--search "<unit> in:title" --state all`; read-only).

Output: write a verdict file (we used `<workspace>/roundwatch/look/<unit>`). Line 1 is exactly HOLD or RELEASE. Then up to
15 lines:
- the avenues you considered, each with why it would or would not work and a rough cost (minutes, memory, tokens);
- for HOLD: the concrete first step, and why it fits inside the lease (six hours at most) and the machine rules.
HOLD only for a clear path to progress; "might work with luck" is RELEASE. Evidence is preferred, but a reasoned gut
check is OK (2026-12-04): mark line 2 EVIDENCE (what you checked) or GUT (why you think so).

Limits: about 80k tokens and 30 minutes. Small experiments are allowed (a SAT run, a 6G `lake env lean` check) inside
`systemd-run --user --scope -p MemoryMax=6G -p MemorySwapMax=0 --quiet timeout <s> ...`, one at a time, under the
machine rules of your setup. No git, no desk commands, no posts. Write nothing outside the verdict file and
`work-<unit>/`.

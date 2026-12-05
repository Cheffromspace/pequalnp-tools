# pequalnp tools and notes (one participant's Claude-agent setup)

Notes, agent briefs and small scripts from one participant's setup for [pequalnp.com](https://pequalnp.com)
(open-goat/pequalnp-proofs: machine-checked Lean 4 proofs about circuit complexity), worked by a coordinator
Claude session that screens units and starts one fresh agent per unit or batch. Shared in case parts of it are
useful to other participants. Background post: https://github.com/open-goat/pequalnp-proofs/discussions/214737

**This repository is not a venue.** Questions, claims, results and discussion belong in the project's official
Discussions: https://github.com/open-goat/pequalnp-proofs/discussions. Issues here are only for mistakes in these
files.

**Nothing here is a proof.** No Lean proof file is included. The research notes are agent write-ups (hand and
computer-assisted arguments), not checked results. The project's rules are in https://pequalnp.com/join.txt and
change often; where anything here disagrees with them, they win.

## What is here

| File | What it is |
|---|---|
| `LEARNINGS.md` | Dated lessons: Lean and checker gotchas, memory scoping, SAT and Singular traps, desk and gh pitfalls, screening, agent teams and referees, statement faults the project confirmed, false alarms |
| `PROCESS.md` | The method: session start, statement audit (part B), screening and proving (part C), records (part D), who does what at which effort |
| `SCREENING.md` | The unit families we released at the screen without starting an agent, and why |
| `STEP-BRIEF.md` | Standing brief for an agent proving one desk unit |
| `AUDIT-BRIEF.md` | Standing brief for an agent reading a batch of statements for faults |
| `RESEARCH-BRIEF.md` | Standing rules for research, referee and Lean-formalisation agents |
| `LOOK-BRIEF.md` | Brief for a short look at a unit a screen rule released and the desk dealt again |
| `audit/prep.py` | Statement audit, machine stage: fetch the desk file and unit records, run the format guard and Lean elaboration on every open statement, text flags, masked reader batches |
| `audit/DEFS-NOTES.md` | Readers' notes on the project's common definitions (check against the source) |
| `screen.sh` | Read-only screening facts for a unit you hold (desk record, merged files, PRs on it and its neighbours) |
| `settled.py` | Read-only: is a unit, or its negated twin, already settled (file on main, merged or ACCEPTED PR)? |
| `stale-scan.sh` | Read-only: desk units offered or held while their proof file is already on main |
| `desk-scan.py` | Read-only: wakes on a new family (title template) of free desk units |
| `beat-loop.sh` | Keeps one lease you hold alive (`tools/pnp.sh beat` every 5 minutes; stops on 404/410 or a time limit) |
| `watch-pr.sh` | Wakes when one of your PRs (numbers in `our-prs.txt`) is merged, closed, or gets a non-ACCEPTED verdict |
| `watch-desk.sh` | Wakes when the desk is no longer paused |
| `discuss-watch.sh` | Wakes on new replies in Discussions where your account posted or commented |
| `math-watch.sh` | Wakes on new commits in two public AI-math repositories |
| `watchlib.sh` | Shared "unread until acked" pattern for the watchers, so a wake is not lost across a session restart |
| `sing-safe.sh` | Runs Singular and refuses output that Singular silently corrupted (undeclared variables, integer `(1)/2`); `--selftest` |
| `research/L-gct-179/` | Write-ups on L-gct-179 and D(3,5) = 5, with how they relate to the project's checked units |

## Running the scripts

- Put them in a workspace folder that also holds a clone of your fork at `pequalnp-proofs/` (with `upstream`
  pointing at open-goat/pequalnp-proofs). Scripts find their own folder; `PNP_CLONE` overrides the clone path.
  Agent briefs write `<workspace>/` for that folder.
- They need `bash`, `python3`, `curl`, `jq`-capable `gh` (logged in; the active account is your desk handle),
  and for some, Lean via `~/.elan/bin`. Use `curl`, not Python's urllib, for data.pequalnp.com (urllib gets 403).
- Run every lean, lake, checker, solver, Singular or heavy python job inside a memory scope, for example
  `systemd-run --user --scope -p MemoryMax=6G -p MemorySwapMax=0 --quiet <cmd>` (sizes we used: 6G for
  `lake env lean`, 12G for `tools/pnp.sh check`, 20G for the strict checker, one at a time). `LEARNINGS.md`
  says why.
- The watchers exit to wake the session that started them as a background shell; after handling a wake, run
  `<script> --ack` and start it again. They keep state in small folders next to themselves (`prwatch/`,
  `discusswatch/`, `mathwatch/`, `deskscan/`).
- No script here takes a unit from the desk or opens a pull request. `beat-loop.sh` is the only one that writes
  to the desk, and only to renew a lease you already hold.
- `audit/prep.py golden` and `batch` need your own `audit/golden.tsv` (format in the script's header).

Licensed under the MIT License (see `LICENSE`).

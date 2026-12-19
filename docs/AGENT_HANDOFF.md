# Agent Handoff

Session-to-session handoff for work on the framework itself. The session plan
(`docs/SESSION_PLAN.md`) captures intent before work; this file captures state
after work. Durable learnings go to `docs/MEMORY.md` on the maintainer's
approval, not here. The lasting record of each session — what was asked,
decided, and learned — is its summary in `docs/sessions/`.

## How to Handoff

At the end of every push, replace the entry below (only the latest handoff is
kept; history lives in `docs/sessions/`, `CHANGELOG.md`, and the commit log):

1. **Current Status**: what was achieved.
2. **Next Steps**: the Next Steps procedure (`AI_WORKFLOW.md`, "Next Steps
   Procedure") — the same one that ends the summary and the pull request
   description. `scripts/check_next_steps.sh --strict .` runs in CI.
3. **Known Blockers**: what was encountered.
4. **Context Hints**: files or decisions the next agent should read.

## Latest Handoff

### Session: 2026-12-19 (Bump tooling: regenerate, and the rule helper)

The two gaps found on the 1.57.0 rollout are fixed on branch
`feat/bump-tooling-gaps`, under `Unreleased`. `bump_adopters.sh` runs a
`regenerate: <command>` named on an adopter's line of the fleet list, and
the new `add_instruction_rule.sh` adds a rule to every instruction file of a
repository or names the files it could not. 1.58.0 is released and the
31-repository fleet is pinned to it. Summary:
`docs/sessions/2026-12-19-bump-tooling-gaps.md`.

**Known blockers:** none. Five files in three adopters lack the drawings
rule since 1.57.0 (`TODO.md`). `BrightBox-AI` is not on the fleet list (last
seen on 1.56.0).

**Context hints:** `regenerate:` is not yet on the maintainer's fleet list.
The script on `main` before this change would read such a line as one URL,
so add it only after the merge.

## Next Steps

**Human action required:** steps 1, 2, and 4.

1. [ ] **HUMAN** — Review and merge the pull request that carries this
   handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Approve adding
   `regenerate: python3 scripts/generate_manifest.py` to the
   `patients-served` line of the fleet list _(blocked by step 1)_.
   - **Why a human:** the list is the maintainer's own file, and the line
     lets the bump run that repository's code.
   - **Done when:** it is approved or declined.
3. [ ] **AGENT** — Add the drawings rule to the five files that lack it, one
   pull request in each of the three adopters _(blocked by step 1)_.
4. [ ] **HUMAN** — Decide whether `BrightBox-AI` joins the fleet list and is
   bumped to 1.58.0.
   - **Why a human:** the repository belongs to an organization, and the
     list is the maintainer's own file.
   - **Done when:** it is approved or declined.
5. [ ] **AGENT** _(suggestion)_ — Update the stale 1.44.0 references in
   `AI-Process-Engineer`'s `memory/` files, and look into the flaky
   `gentle-table` end-to-end check.
6. [ ] **AUTOMATED** — `tests.yml` runs on the pull request.

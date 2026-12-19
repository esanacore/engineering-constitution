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

### Session: 2026-12-19 (1.58.0 released and rolled out)

1.58.0 is released (`v1.58.0` on merge commit `4516e2d`, published as
Latest) and carries the guided manual trial standard (ADR-0009). The fleet
bump is done: all 31 listed repositories are pinned to `4516e2d`. 30 were
bumped by pull request; `ch9329-cli` had moved itself and was added to the
list on 2026-12-19, by the maintainer's decision.
The 12 that drive a device also have a `TODO.md` item about guided trials.
Summary: `docs/sessions/2026-12-18-guided-manual-trials.md`.

**Known blockers:** none. `BrightBox-AI` pins the constitution and is not on
the fleet list, so the bump did not reach it (last seen on 1.56.0). Five adopters that hold CAD have no
drawing set (`TODO.md`).

**Context hints:** on the bump, `gentle-table`'s end-to-end check timed out
once and passed on a re-run, and a review bot wrongly said the
`patients-served` pull request did not move the pin. Both are recorded in
the session summary.

## Next Steps

**Human action required:** steps 1 and 2.

1. [ ] **HUMAN** — Review and merge the pull request that carries this
   handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Decide whether `BrightBox-AI` joins the fleet list and is
   bumped to 1.58.0.
   - **Why a human:** the repository belongs to an organization, and the
     list is the maintainer's own file.
   - **Done when:** it is approved or declined.
3. [ ] **AGENT** _(suggestion)_ — Fix the two bump-tooling gaps: manifest
   regeneration in `bump_adopters.sh`, and a tested rule-insertion helper
   (`TODO.md`).
4. [ ] **AGENT** _(suggestion)_ — Update the stale 1.44.0 references in
   `AI-Process-Engineer`'s `memory/` files, and look into the flaky
   `gentle-table` end-to-end check.
5. [ ] **AUTOMATED** — `tests.yml` runs on the pull request.

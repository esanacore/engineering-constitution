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

### Session: 2026-12-19 (1.58.0 released, fleet bump opened)

1.58.0 is released: pull request #124 merged, `v1.58.0` tagged on merge
commit `4516e2d` and published as Latest, and `release-tag-alignment`
passed. It carries the guided manual trial standard (ADR-0009). The fleet
bump is open, not merged: one `constitution/bump-v1.58.0` pull request in
each of the 30 listed repositories. The 12 that drive a device also get a
`TODO.md` item about guided trials, and `patients-served` has its document
manifest regenerated. `TESTING.md` now links to the worked example in
`ch9329-cli`. Summary: `docs/sessions/2026-12-18-guided-manual-trials.md`.

**Known blockers:** none for the release. `ch9329-cli` pins 1.57.0 and is
not on the fleet list, so this bump did not reach it. `BrightBox-AI` is not
on the list either and was last seen on 1.56.0. Five adopters that hold CAD
have no drawing set (`TODO.md`).

**Context hints:** Dependabot also opens submodule bumps in some adopters;
those are superseded by the bump pull requests. `patients-served` and
`gentle-table` accept squash merges only (`docs/MEMORY.md`).

## Next Steps

**Human action required:** steps 1, 2, and 4.

1. [ ] **HUMAN** — Review and merge the pull request that carries this
   handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Approve merging the 30 fleet bump pull requests, or merge
   them yourself.
   - **Why a human:** merges are the maintainer's decision.
   - **Done when:** the agent is told to merge, or the pull requests are
     merged.
3. [ ] **AGENT** — Merge the approved bump pull requests whose checks pass,
   and report any that do not _(blocked by step 2)_.
4. [ ] **HUMAN** — Decide whether `ch9329-cli` and `BrightBox-AI` join the
   fleet list and are bumped to 1.58.0.
   - **Why a human:** the list is the maintainer's own file, the owner
     approves every commit in `ch9329-cli`, and `BrightBox-AI` belongs to an
     organization.
   - **Done when:** each is approved or declined.
5. [ ] **AGENT** _(suggestion)_ — Fix the two bump-tooling gaps: manifest
   regeneration in `bump_adopters.sh`, done by hand again this time, and a
   tested rule-insertion helper (`TODO.md`).
6. [ ] **AUTOMATED** — `tests.yml` runs on the pull request, and each
   adopter's own CI runs on its bump.

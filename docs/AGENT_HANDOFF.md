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

### Session: 2026-12-18 (Guided manual trials, ADR-0009, and release 1.58.0)

Pull request #123 merged the guided manual trial standard (`TESTING.md`,
"Guided Manual Trials"; ADR-0009). The release pull request on branch
`release/v1.58.0` bumps every version reference to 1.58.0 and dates the
CHANGELOG section. The release is MINOR: a new standard and template, no
checker, and nothing that can change an adopter's CI. Summary:
`docs/sessions/2026-12-18-guided-manual-trials.md`.

**Known blockers:** the release is not tagged or published until the pull
request merges. Carried over from 1.57.0: `BrightBox-AI` is still on 1.56.0,
and five adopters that hold CAD have no drawing set (`TODO.md`).

**Context hints:** tag the merge commit by its SHA, not by name, and check
it with `git show v1.58.0^{commit}:VERSION` (`docs/MEMORY.md`). The fleet
list is `~/.config/engineering-constitution/adopters.txt`. The worked
example, `scripts/guided_trial.py` in `ch9329-cli`, was uncommitted on
2026-12-18, so `TESTING.md` does not link to it yet.

## Next Steps

**Human action required:** steps 1, 2, and 4.

1. [ ] **HUMAN** — Review and merge the 1.58.0 release pull request.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Say whether the agent tags `v1.58.0` on the merge commit
   and publishes the GitHub Release, or do it yourself
   _(blocked by step 1)_.
   - **Why a human:** a tag and a published release cannot be taken back
     cleanly, so the maintainer approves them.
   - **Done when:** `gh release list` shows v1.58.0 as Latest and
     `release-tag-alignment` passes.
3. [ ] **AGENT** — Bump the fleet to 1.58.0 with `bump_adopters.sh`, and
   add an open item about guided trials to each hardware adopter's
   `TODO.md` _(blocked by step 2)_.
4. [ ] **HUMAN** — Commit `scripts/guided_trial.py` in `ch9329-cli`, so the
   standard can link to it as the worked example.
   - **Why a human:** the owner approves every commit in that repository.
   - **Done when:** the script is on that repository's `main`.
5. [ ] **AGENT** — Link the worked example from `TESTING.md`
   _(blocked by step 4)_.
6. [ ] **AGENT** _(suggestion)_ — Fix the two bump-tooling gaps before the
   fleet bump: manifest regeneration in `bump_adopters.sh`, and a tested
   rule-insertion helper (`TODO.md`).
7. [ ] **AUTOMATED** — `tests.yml` runs the suite and the self-governance
   checks on the pull request; `release-tag-alignment` runs when the tag
   lands.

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

### Session: 2026-12-18 (Guided manual trials, ADR-0009)

`TESTING.md` has a new section, "Guided Manual Trials": how a person tests
what only a person can judge, such as software or firmware driving a new
device. It is a "should" for repositories that drive hardware or firmware
and a suggestion elsewhere. `AI_WORKFLOW.md` points to it from "During Work"
and from the Next Steps rules, `DOCUMENTATION.md` lets a confirmed trial step
count as traceability evidence, and `templates/docs/MANUAL_TRIAL.md` holds
the step list and report. The work is on branch `docs/guided-manual-trials`
and sits under `Unreleased`. Summary:
`docs/sessions/2026-12-18-guided-manual-trials.md`.

**Known blockers:** none for this change. Adopters pin a release, so they do
not get the standard until 1.58.0 is cut and the fleet is bumped. Carried
over from 1.57.0: `BrightBox-AI` is still on 1.56.0, and five adopters that
hold CAD have no drawing set (`TODO.md`).

**Context hints:** the pattern comes from `ch9329-cli`
(`scripts/guided_trial.py` there, uncommitted on 2026-12-18, so it is not
linked yet). The maintainer chose the strength of the rule, the template
without a guide program, and a separate release. The agent chose to add no
checker and no instruction-file rule; ADR-0009 records both.

## Next Steps

**Human action required:** steps 1, 2, and 5.

1. [ ] **HUMAN** — Approve pushing branch `docs/guided-manual-trials` and
   opening its pull request.
   - **Why a human:** the repository is public, and publishing is the
     maintainer's decision.
   - **Done when:** the pull request is open, or the push is declined.
2. [ ] **HUMAN** — Review and merge the pull request.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
3. [ ] **AGENT** — Cut release 1.58.0 in its own pull request
   _(blocked by step 2)_.
4. [ ] **AGENT** — Bump the fleet to 1.58.0, and add an open item about
   guided trials to each hardware adopter's `TODO.md`
   _(blocked by step 3)_.
5. [ ] **HUMAN** — Commit `scripts/guided_trial.py` in `ch9329-cli`, so the
   standard can link to it as the worked example.
   - **Why a human:** the owner approves every commit in that repository.
   - **Done when:** the script is on that repository's `main`.
6. [ ] **AGENT** — Link the worked example from `TESTING.md`
   _(blocked by step 5)_.
7. [ ] **AGENT** _(suggestion)_ — Fix the two bump-tooling gaps before the
   1.58.0 fleet bump: manifest regeneration in `bump_adopters.sh`, and a
   tested rule-insertion helper (`TODO.md`).
8. [ ] **AUTOMATED** — `tests.yml` runs the suite and the self-governance
   checks on the pull request.

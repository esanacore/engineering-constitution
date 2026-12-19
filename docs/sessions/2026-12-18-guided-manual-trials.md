# Session: Add guided manual trials to the testing standard

- **Date:** 2026-12-18
- **Agent:** Claude Code (Claude Fable 5.2)
- **Branch / PR:** `docs/guided-manual-trials`, pull request #123; then `release/v1.58.0` (#124) and `docs/handoff-1-58-0-released`
- **Topics:** guided manual trial, manual testing, hardware, firmware, simulated device, TESTING.md, MANUAL_TRIAL.md, release, 1.58.0, fleet bump, Next Steps HUMAN step, Done when, traceability evidence, ADR-0009, ch9329-cli
- **Related:** [ADR-0009](../adr/0009-guided-manual-trials.md), ADR-0005

## Request

The maintainer pasted a handoff note from a session in `ch9329-cli`. It asked
for a workflow in the constitution for testing by hand what only a person at
a device can judge, and listed questions to settle: rule or suggestion, for
which repositories, whether to ship a helper, how it ties to existing rules,
and that adopters need a release to get it.

## Context

- In `ch9329-cli`, on 2026-12-17 and 18, a trial with no guide gave little:
  the owner could not see what happened, a flat checklist left no usable
  record, and "all looks good" hid findings. A guide written there fixed
  this, and its saved record showed steps marked Pass that were never done.
- The worked example, `scripts/guided_trial.py` in that repository, was not
  yet committed, so this change does not link to it.
- This repository had no rule on manual testing. `TESTING.md` covered
  automated tests only.

## Decisions

- **Maintainer:** a "should" for repositories that drive hardware or
  firmware, and for any feature only a person at the device or screen can
  judge; a suggestion elsewhere. Rejected: suggestion only, and a "should"
  for every `HUMAN` test step.
- **Maintainer:** ship the pattern and a record template, not a guide
  program. A reusable guide waits for a second repository to use the
  pattern.
- **Maintainer:** land this under `Unreleased`, then cut 1.58.0 in its own
  pull request.
- **Agent:** put the section in `TESTING.md`, with pointers from
  `AI_WORKFLOW.md` ("During Work" and the Next Steps rules). No new workflow
  step number, so existing references stay true.
- **Agent:** no checker, no compliance tier entry, and no rule in the agent
  instruction files. Most adopters have no device, and each instruction-file
  rule costs a fleet-wide edit. Recorded in ADR-0009; the maintainer may
  change it.
- **Agent:** bootstrap does not install the template. A repository that
  needs it copies it to `docs/trials/`.
- **Agent:** a step on a simulated device does not verify a requirement
  about the real one. The template has a Device column for this.

## Discoveries

- The handoff asked whether this repository needs the owner's approval for
  each commit, as `ch9329-cli` does. `docs/MEMORY.md` says work goes through
  pull requests merged on the maintainer's word, with no per-commit rule.
  The agent committed on a branch and asked before pushing.

## Outcome

- Added "Guided Manual Trials" to `TESTING.md`, two pointers in
  `AI_WORKFLOW.md`, a line in `DOCUMENTATION.md`'s traceability section,
  `templates/docs/MANUAL_TRIAL.md`, ADR-0009, and entries in `README.md`,
  the wiki, `CHANGELOG.md`, and `TODO.md`.
- No script changed, so no test was added. The full suite was run.
- Pull request #123 was merged the same day. A second pull request, on
  branch `release/v1.58.0`, bumps every version reference to 1.58.0.
- On 2026-12-19, after #124 merged: `v1.58.0` tagged on `4516e2d` and
  published as Latest, and bump pull requests opened in all 30 listed
  adopters. The agent chose which 12 count as driving a device and added a
  `TODO.md` item there. `patients-served` needed its manifest regenerated
  by hand, the known gap in `bump_adopters.sh`.
- `ch9329-cli` committed its guide script, so `TESTING.md` links to it. That
  repository was not on the fleet list; the maintainer had it added on
  2026-12-19. It had already moved to 1.58.0 in its own commit.
- All 30 bump pull requests merged on 2026-12-19 with the maintainer's
  approval. `gentle-table`'s end-to-end check timed out once and passed on
  a re-run. A review bot said the `patients-served` pull request did not
  move the pin; it did, and the comment was answered and resolved.
- Left out: a guide program and a checker.

## Open Questions

- Should hardware adopters get an instruction-file rule later, once more
  than one repository has run a trial?
- Where should a repository with no findings document put confirmed
  results? The standard says "findings or test documentation".

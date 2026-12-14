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

### Session: 2026-12-13 (Release 1.57.0)

On `release/v1.57.0`: version references moved to 1.57.0 and the drawings
standard (ADR-0008, pull requests #118 and #119) has a dated `CHANGELOG.md`
section. The release also moves `cross-spawn` to 7.1.2 in
`mcp-server/package-lock.json`, which closes Dependabot alerts #46 and #47.
Before the release, review findings on #119 were fixed
(`check_drawings.sh` skips only the plate and formal figure sheets, and
accepts `QUANTITY`), and #117, the 1.56.0 release record, was merged.
Summary: `docs/sessions/2026-12-13-release-1-57-0.md`.

**Known blockers:** none for the release. Once `v1.57.0` is tagged, every
adopter is one tag behind, and adopters with a required version gate
(`gentle-table`, `patients-served`) block their own pull requests until the
fleet bump lands.

**Context hints:** `docs/drawings` is in the recommended tier, so adopters
that run `check_compliance.sh --strict` (`patients-served`,
`MultiplatformTestApp`) need a plate in the same pull request as the pin
(`docs/MEMORY.md`). A formal figure sheet is named with the word `formal` on
its own or kept in a `formal/` directory (`DOCUMENTATION.md`, "Formal Figures
for a Filing"); that naming rule was the agent's choice and the maintainer
may change it. All `constitution/bump-v1.56.0` pull requests are merged.

## Next Steps

**Human action required:** steps 1, 5, and 6.

1. [ ] **HUMAN** — Review the release pull request (`release/v1.57.0`) and
   approve its merge.
   - **Why a human:** a release to every adopter is the maintainer's to
     approve.
   - **Done when:** the pull request is merged, or changes are requested.
2. [ ] **AGENT** — Tag the merge commit `v1.57.0`, verify the tag by SHA,
   run `scripts/check_release_tag_alignment.sh .`, and publish the GitHub
   Release as Latest from the 1.57.0 section of `CHANGELOG.md` _(blocked by
   step 1)_
3. [ ] **AGENT** — Run the fleet bump (`scripts/bump_adopters.sh`), and in
   each bump pull request draw the adopter's plate with its key and add the
   drawings line to its instruction files; hardware adopters also link
   their drawing set _(blocked by step 2)_
4. [ ] **AUTOMATED** — `tests.yml` runs the suite and the self-governance
   checks on the pull request; `release-tag-alignment` runs when the tag
   lands.
5. [ ] **HUMAN** — Walk the pitch deck (`pitch-deck.html`); approve the
   voice or list edits, and give a consulting contact for the call to action
   if you want one.
   - **Why a human:** personal brand and public contact details are the
     author's.
   - **Done when:** the deck is approved as it is, or edits and a contact
     string are given.
6. [ ] **HUMAN** — Name the public hardware repository whose drawing set
   becomes the worked example linked from `DOCUMENTATION.md`, and choose a
   participant, a bounded request, and a decision owner for the discovery
   pilot.
   - **Why a human:** which design is shown publicly, and who takes part in
     a pilot, are the owner's decisions.
   - **Done when:** a repository is named, and the pilot has a participant
     and an owner, or either is declined.
7. [ ] **AGENT** _(suggestion)_ — Hand-merge the session-log rule into
   adopters' `.aider.conf.yml` and `.continue/config.json`, and bring the six
   older-style adopters' instruction files up to the current templates
   (`TODO.md`).
8. [ ] **AGENT** _(suggestion)_ — Take the runner pins off
   `AI-Process-Engineer` and `MultiplatformTestApp` (`TODO.md`).

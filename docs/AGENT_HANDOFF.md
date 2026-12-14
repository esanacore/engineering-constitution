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

### Session: 2026-12-13 (Release 1.57.0 and its fleet bump)

1.57.0 is released: pull request #121 merged, `v1.57.0` tagged on merge
commit `8eb12f1` and published as Latest, and `release-tag-alignment`
passed. It carries the drawings standard (ADR-0008) and moves `cross-spawn`
to 7.1.2 in `mcp-server/package-lock.json`. The fleet bump is done for the 18
repositories on the fleet list: each is pinned to `8eb12f1`, and each bump
pull request also added the adopter's plate, its key, a README pointer, and
the drawings rule in its instruction files. Summary:
`docs/sessions/2026-12-13-release-1-57-0.md`.

**Known blockers:** the fleet list is incomplete. Thirteen more of the
maintainer's repositories pin the constitution and are not on it, so the
bump did not reach them: they are still on 1.56.0 and their version-gate
check now fails. Several of them hold CAD, so the drawings standard asks
them for a drawing set as well as a plate.

**Context hints:** the plates were drawn with a throwaway helper kept outside
this repository; the framework still ships no plate generator, by the
maintainer's decision. A formal figure sheet is named with the word `formal`
on its own or kept in a `formal/` directory (`DOCUMENTATION.md`, "Formal
Figures for a Filing"); that naming rule was the agent's choice and the
maintainer may change it. The two bump-tooling gaps found on this rollout are
in `TODO.md`.

## Next Steps

**Human action required:** steps 1, 2, 3, and 4.

1. [ ] **HUMAN** — Review and merge this handoff pull request.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Decide how the 13 adopters missing from the fleet list
   are bumped to 1.57.0, and whether they join the list.
   - **Why a human:** the list is the maintainer's own file, one of the
     repositories belongs to an organization, and the ones holding CAD need
     a decision on their drawing sets.
   - **Done when:** the list is updated or the exclusions are stated, and
     the bump for those repositories is approved or declined.
3. [ ] **HUMAN** — Walk the pitch deck (`pitch-deck.html`); approve the
   voice or list edits, and give a consulting contact for the call to action
   if you want one.
   - **Why a human:** personal brand and public contact details are the
     author's.
   - **Done when:** the deck is approved as it is, or edits and a contact
     string are given.
4. [ ] **HUMAN** — Name the public hardware repository whose drawing set
   becomes the worked example linked from `DOCUMENTATION.md`, and choose a
   participant, a bounded request, and a decision owner for the discovery
   pilot.
   - **Why a human:** which design is shown publicly, and who takes part in
     a pilot, are the owner's decisions.
   - **Done when:** a repository is named, and the pilot has a participant
     and an owner, or either is declined.
5. [ ] **AGENT** _(suggestion)_ — Fix the two bump-tooling gaps: manifest
   regeneration in `bump_adopters.sh`, and a tested rule-insertion helper
   (`TODO.md`).
6. [ ] **AGENT** _(suggestion)_ — Hand-merge the session-log and drawings
   rules into adopters' `.aider.conf.yml` and `.continue/config.json`, and
   bring the six older-style adopters' instruction files up to the current
   templates (`TODO.md`).
7. [ ] **AGENT** _(suggestion)_ — Take the runner pins off
   `AI-Process-Engineer` and `MultiplatformTestApp` (`TODO.md`).
8. [ ] **AUTOMATED** — `tests.yml` runs the suite and the self-governance
   checks on the pull request.

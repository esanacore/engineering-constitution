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

### Session: 2026-12-19 (Private book library)

The repository carries no book or article material, and each person can keep a
private library of books they own (ADR-0011): `scripts/book_library.sh`, the
`private-book-library` skill, and a rewritten `KNOWLEDGE_SOURCES.md`. The
branch contains #130, which requires a versioned drawing set of hardware
projects and fixes review findings. Summary:
`docs/sessions/2026-12-19-private-book-library.md`.

**Known blockers:** none. `BrightBox-AI` is not on the fleet list (last seen
on 1.56.0).

**Context hints:** adopters' instruction files keep the old drawings wording
until a fleet bump replaces it; `add_instruction_rule.sh` only inserts.

## Next Steps

**Human action required:** steps 1, 2, 3, and 4.

1. [ ] **HUMAN** — Merge #130, then review and merge the pull request that
   carries this handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** both are merged.
2. [ ] **HUMAN** — Decide whether the withdrawn summaries should also be
   removed from the Git history.
   - **Why a human:** it rewrites public history and release tags, and breaks
     the commit that every adopter pins until each one is bumped.
   - **Done when:** it is approved or declined.
3. [ ] **HUMAN** — Approve releasing 1.59.0 and bumping the fleet. Settle
   step 2 first, so that the release does not have to be redone.
   - **Why a human:** a release and changes to other repositories need the
     maintainer's go-ahead.
   - **Done when:** it is approved or declined.
4. [ ] **HUMAN** — Say which of `benchloupe`, `heliorover`, `lightkeeper`,
   `overwatch`, and `string-lights-controller` have settled dimensions, and
   whether `BrightBox-AI` joins the fleet list.
   - **Why a human:** only the designer knows whether a design is settled,
     and the list is the maintainer's own file.
   - **Done when:** each has an answer.
5. [ ] **AGENT** — After step 3, cut the release and replace the old drawings
   wording in adopters on the bump. After step 4, add the drawing sets or the
   `Status:` lines.
6. [ ] **AUTOMATED** — `tests.yml` and the review bots run on the pull
   request.

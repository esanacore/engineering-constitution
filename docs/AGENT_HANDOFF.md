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

### Session: 2026-12-19 (Bump tooling, and fixes from its review)

`bump_adopters.sh` can refresh an adopter's derived files, and
`add_instruction_rule.sh` adds a rule to every instruction file (#127,
merged, under `Unreleased`). Review found two defects in the helper, fixed
on branch `fix/rule-helper-tabs-and-links`: tab-indented items, and links
under `--dry-run`. The fleet list now names the `regenerate:` command for
`patients-served`. Pull requests in `ate-harness-demo`, `macbook-home-hub`,
and `gentle-table` add the drawings rule to the five files that lacked it.
Summary: `docs/sessions/2026-12-19-bump-tooling-gaps.md`.

**Known blockers:** none. `BrightBox-AI` is not on the fleet list (last seen
on 1.56.0).

**Context hints:** the fleet list needs the `bump_adopters.sh` from #127 or
later; an older copy reads the `patients-served` line as one URL.

## Next Steps

**Human action required:** steps 1, 2, and 3.

1. [ ] **HUMAN** — Review and merge the pull request that carries this
   handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** the pull request is merged.
2. [ ] **HUMAN** — Merge the three drawings-rule pull requests.
   - **Why a human:** merges are the maintainer's decision.
   - **Done when:** all three are merged.
3. [ ] **HUMAN** — Decide whether `BrightBox-AI` joins the fleet list and is
   bumped to 1.58.0.
   - **Why a human:** the repository belongs to an organization, and the
     list is the maintainer's own file.
   - **Done when:** it is approved or declined.
4. [ ] **AGENT** _(suggestion)_ — Update the stale 1.44.0 references in
   `AI-Process-Engineer`'s `memory/` files, and look into the flaky
   `gentle-table` end-to-end check.
5. [ ] **AUTOMATED** — `tests.yml` runs on the pull request.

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

### Session: 2026-12-19 (Optional drawings, and visuals from project data)

Drawings are optional (ADR-0010, superseding ADR-0008 in part): no
recommended-tier entry, no finding for what is absent, and a bootstrap
scaffold only with `--drawings`. The new `project-visuals` skill draws
diagrams from project files, backed by `scripts/project_facts.sh` and
`scripts/check_visual_sources.sh`. The branch contains the rule-helper fixes
of #128. Summary:
`docs/sessions/2026-12-19-optional-drawings-project-visuals.md`.

**Known blockers:** none. `BrightBox-AI` is not on the fleet list (last seen
on 1.56.0).

**Context hints:** adopters' instruction files keep the old drawings wording
until a fleet bump replaces it; `add_instruction_rule.sh` only inserts.

## Next Steps

**Human action required:** steps 1, 2, and 3.

1. [ ] **HUMAN** — Merge #128, then review and merge the pull request that
   carries this handoff.
   - **Why a human:** merging to `main` is the maintainer's decision.
   - **Done when:** both are merged.
2. [ ] **HUMAN** — Approve releasing this as 1.59.0 and bumping the fleet.
   - **Why a human:** a release and changes to other repositories need the
     maintainer's go-ahead.
   - **Done when:** it is approved or declined.
3. [ ] **HUMAN** — Decide whether `BrightBox-AI` joins the fleet list.
   - **Why a human:** the repository belongs to an organization, and the
     list is the maintainer's own file.
   - **Done when:** it is approved or declined.
4. [ ] **AGENT** — After step 2, cut the release, then replace the old
   drawings wording in adopters on the bump.
5. [ ] **AGENT** _(suggestion)_ — Correct the layer tables of `gentle-table`,
   `pretty-fast-ethernet`, and `whisker-and-wrench`, which name folders that
   do not exist.
6. [ ] **AUTOMATED** — `tests.yml` runs on the pull request.

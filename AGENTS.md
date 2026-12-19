# AGENTS.md

This repository is Eric's Engineering Constitution Framework.

## Before Beginning Work

Read:

- `CONSTITUTION.md`
- `AI_WORKFLOW.md`
- `INTEGRATION.md` when the task touches adopter integration, bootstrap, or IDE/multi-tool setup — a reference, not session-start reading
- `TESTING.md`
- `DOCUMENTATION.md`
- `SECURITY.md`
- `OPERATIONS.md`
- `ARCHITECTURE.md`
- `RELEASES.md`
- `TODO_GUIDELINES.md`
- `README.md`
- `TODO.md` — open (`[ ]`/`[~]`) items; completed entries are history, read on demand
- `CHANGELOG.md` — the `Unreleased` section and the most recent release; older sections are history, read on demand

## Work Standards

- Keep framework documents consistent with each other.
- Update `VERSION` for released framework changes.
- Update templates when standards change.
- Update the sample project when templates or integration guidance changes.
- Validate shell scripts with `bash -n`.
- Document user-facing changes in `CHANGELOG.md`.
- Record future framework opportunities in `TODO.md`.
- When editing workflow or template files, verify that `docs/SESSION_PLAN.md` and `docs/MEMORY.md` guidance stays consistent across all agent instruction templates.
- End every push with a Next Steps procedure (`AI_WORKFLOW.md`, "Next Steps Procedure"): a numbered checklist of what happens next, each step tagged **HUMAN**, **AGENT**, or **AUTOMATED**, with every step only a person can do (hardware, credentials, approvals) called out and described; put it in the pull request and `docs/AGENT_HANDOFF.md`.
- Keep the demo page current — when a change alters user-facing behavior and the repository has a `demo.html`, update it in the same change; a demo still showing the old behavior is an incomplete change (`DOCUMENTATION.md`, "Demo Page").
- Keep the drawings current — a project that designs a physical part keeps a dimensioned drawing set under version control, linked from its documents, once the dimensions are determined; a plate and project visuals are optional; when a change alters what any of them show, update them in the same change (`DOCUMENTATION.md`, "Drawings" and "Project Visuals").
- Consult and extend the session log — before planning, read the newest rows of `docs/sessions/README.md` and search `docs/sessions/` for earlier sessions on the same topic (`bash scripts/find_sessions.sh <keyword>`), reading the ones that match; before completing non-trivial work, add this session's summary there (request, context, decisions, discoveries, outcome — a summary, never a transcript, and never a secret) and list it in the index (`AI_WORKFLOW.md`, "Session Summaries").

## Before Completing Work

- Review documentation impact.
- Review testing or validation impact.
- Update TODO.md.
- Update CHANGELOG.md.
- Perform a security review.
- Summarize changed files and validation.

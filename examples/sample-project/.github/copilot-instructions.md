# Copilot Instructions

This is the sample project from Eric's Engineering Constitution framework.

It follows [Eric's Engineering Constitution](constitution/CONSTITUTION.md).

## Before Making Changes

Read:

- `constitution/CONSTITUTION.md` — universal engineering principles
- `constitution/AI_WORKFLOW.md` — required workflow steps
- `README.md` — project purpose and setup
- `TODO.md` — current roadmap and known issues (open items only; completed entries are history)
- `CHANGELOG.md` — recent changes (`Unreleased` + the most recent release only)
- `docs/MEMORY.md` — project memory: codebase learnings, decisions, and user preferences
- `docs/SESSION_PLAN.md` — check it for a previous interrupted session, then write your own plan there before implementing

## Development Standards

- Follow existing project conventions.
- Keep changes focused and maintainable.
- Add tests for new behavior and regression tests for bug fixes.
- Update documentation when behavior, setup, architecture, or operations change.
- Update `TODO.md` with discovered follow-up work.
- Update `CHANGELOG.md` for user-facing changes.
- End every push with a Next Steps procedure (`constitution/AI_WORKFLOW.md`, "Next Steps Procedure"): a numbered checklist of what happens next, each step tagged **HUMAN**, **AGENT**, or **AUTOMATED**, with every step only a person can do (hardware, credentials, approvals) called out and described; put it in the pull request and `docs/AGENT_HANDOFF.md`.
- Keep the demo page current — when a change alters user-facing behavior and the repository has a `demo.html`, update it in the same change; a demo still showing the old behavior is an incomplete change (`constitution/DOCUMENTATION.md`, "Demo Page").
- Keep the drawings current — a project that designs a physical part keeps a dimensioned drawing set under version control, linked from its documents, once the dimensions are determined; a plate and project visuals are optional; when a change alters what any of them show, update them in the same change (`constitution/DOCUMENTATION.md`, "Drawings" and "Project Visuals").
- Consult and extend the session log — before planning, read the newest rows of `docs/sessions/README.md` and search `docs/sessions/` for earlier sessions on the same topic (`bash constitution/scripts/find_sessions.sh <keyword>`), reading the ones that match; before completing non-trivial work, add this session's summary there (request, context, decisions, discoveries, outcome — a summary, never a transcript, and never a secret) and list it in the index (`constitution/AI_WORKFLOW.md`, "Session Summaries").

## Project-Specific Rules

- This is a sample project. Treat it as an illustrative example only.
- Do not add real application logic here.

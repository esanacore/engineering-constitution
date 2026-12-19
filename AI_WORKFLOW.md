# AI Workflow

This document defines the required workflow for AI-assisted software development.

## Required Workflow

1. Read AGENTS.md.
2. Read constitution documents.
3. Read README.md.
4. Read TODO.md — the open (`[ ]`/`[~]`) items. Completed entries are history; consult them on demand, not at session start.
5. Read CHANGELOG.md — the `Unreleased` section and the most recent release. Older sections are history, consulted on demand.
6. Read OPERATIONS.md when the task affects infrastructure, CI/CD, deployment, or runbooks.
7. Review non-default branches, worktrees, and open pull requests for related or conflicting in-progress work.
8. Check `docs/SESSION_PLAN.md` for an existing plan from a previous interrupted session. If one exists, review it for resumption context.
9. Read `docs/MEMORY.md` to load project-specific learnings, decisions, and user preferences, then the session log's index (`docs/sessions/README.md`) — the newest rows; older ones are history, searched on demand.
10. Understand the task, then consult the session log for it: search `docs/sessions/` for the task's topics, components, and file paths (`bash constitution/scripts/find_sessions.sh <keyword>...`, or plain `grep`) and read the summaries that match before planning. They hold what the code does not: what was asked last time, what was decided and why, what was tried and abandoned. See "Session Summaries" below.
11. Write or update `docs/SESSION_PLAN.md` with the session's goals, approach, files expected to change, and risks — before any implementation starts. This is the crash-recovery record: if the session is interrupted, the next agent or human reads this file to understand what was planned and where work stopped. Update the Resumption Notes section as work progresses.
12. Create an implementation plan.
13. Implement changes.
14. Update tests. Add as many automated tests as the change genuinely calls for across the pyramid (unit, integration, end-to-end, regression) rather than the minimum that makes a check pass — see TESTING.md. Update `docs/TEST_PLAN.md`'s "Full suite" command if it changed, and run `bash constitution/scripts/run_declared_tests.sh .` locally before considering the work done.
15. Evaluate coverage and analyze gaps.
16. Run an isolated critique pass before moving on to documentation. Have a fresh context — a sub-agent, a second session, or at minimum a distinct pass that re-reads only the final diff (e.g. `git diff`) rather than the conversation that produced it — question the implementation adversarially: is it correct, minimal, and simpler than it could be, and does it respect the Core Principles and `docs/MEMORY.md`? Fold anything it surfaces back into implementation and tests before proceeding. A single context that plans, implements, and critiques its own work blurs the critic's objectivity — the same reason human code review is never self-review (see `sources/summaries/articles/the-harness-is-the-thing.md`).
17. Update requirements traceability for product-facing repositories.
18. Update the OTS software inventory (`docs/OTS_SOFTWARE.md`) when third-party dependencies were added, removed, or upgraded — in the same change, not a later documentation pass. Run `bash constitution/scripts/check_ots_inventory.sh .` to confirm the manifests and the inventory agree. See DOCUMENTATION.md's "OTS Software Inventory" section.
19. Update the Environment & Configuration Contract (`docs/ENV_VARS.md`) when environment variables are added to, modified in, or removed from manifests (like `.env.example` or `docker-compose.yml`) — in the same change. Run `bash constitution/scripts/check_env_vars.sh .` to confirm the manifests and the contract agree.
20. Update documentation, including README.md's current features/capabilities list — the "what can it do today?" answer is never optional just because the task wasn't explicitly about docs, and it goes stale fastest on projects that are actively growing. See CONSTITUTION.md Principle 1 and DOCUMENTATION.md's "Current Capabilities" section. If the repository has a `demo.html`, keep the demo page current in the same change: a demo still showing the old behavior is an incomplete change (DOCUMENTATION.md, "Demo Page").
21. Update TODO.md.
22. Update CHANGELOG.md.
23. Evaluate whether this work should trigger a release (see RELEASES.md's *Semantic Versioning* and *Cutting a Release* sections). If user-facing changes have accumulated in CHANGELOG.md's `Unreleased` section, cut a release — bump `VERSION`, tag, and publish — rather than leaving it there indefinitely. If a release is not appropriate right now, state why rather than silently skipping the check.
24. Perform a security review.
25. Suggest future improvements.
26. Propose new codebase learnings, user preferences, or major decisions to the user and (upon approval) record them in `docs/MEMORY.md`.
27. Write the session summary — a new `docs/sessions/YYYY-MM-DD-<slug>.md` from `docs/sessions/TEMPLATE.md`, plus its row in the index — recording the request, the conversational context, the decisions and their reasoning, the relevant information discovered, the outcome, and the open questions (see "Session Summaries" below; `bash constitution/scripts/check_session_summaries.sh .` checks the format). Then clear or archive `docs/SESSION_PLAN.md` — the session's outcomes should be captured in commit messages, the session summary, `docs/AGENT_HANDOFF.md`, or `CHANGELOG.md` before the plan is cleared.
28. Summarize work, ending with the Next Steps procedure (see "Next Steps Procedure" below), and record the same procedure in `docs/AGENT_HANDOFF.md` so it outlives the session.
29. Before pushing, sweep for secrets that should be gitignored: run `bash constitution/scripts/check_secrets.sh .` locally (or rely on the `.pre-commit-config.yaml` pre-push hook if it's installed) — see SECURITY.md's "Secrets Sweep" section. Treat any real hit as blocking; never push past it.
30. Merge completed work (or open a pull request for it, with the Next Steps procedure in its description), then clean up Git state (branches, worktrees). Every later push to the same work ends with an updated procedure.

The scoped reads in steps 4–5 are deliberate: unbounded history files dominate session-start cost, while the rule documents themselves are comparatively lean — measured, not assumed (run `bash constitution/scripts/measure_instruction_weight.sh .` to see any repository's numbers). Scoping trims roughly half of a mature repository's reading-order cost with no information loss for a fresh task — this repository's `CLAUDE.md` order measured ~38k estimated tokens as instructed against ~77k whole-file on 2026-10-10, and the meter reports both figures.

## Proportionate Workflow (Trivial Changes)

The thirty steps above are sized for a change that alters behavior. Applied
unchanged to a typo fix, they cost more than the fix and teach agents that the
workflow is ceremony — the failure mode `sources/summaries/articles/the-harness-is-the-thing.md`
warns about. So the workflow is proportionate, by rule rather than by
judgment call (ADR-0004):

A change is **trivial** only when *all* of the following hold:

- It alters no behavior: documentation, comments, formatting, a typo, a
  rename with no callers outside the diff, or a single-line fix whose cause
  is local and obvious.
- It is small enough to review in one screen and touches no more than a few
  files.
- It touches nothing sensitive: no dependency, environment variable,
  secret, authentication or authorization path, CI workflow, agent
  instruction file, governance checker, or template.
- Nobody has asked for the full workflow. A user, a reviewer, or a failing
  check can reclassify a change at any time, and "when in doubt, it is not
  trivial" is the tie-breaker.

For a trivial change, these steps may be skipped: 11 (session plan),
12 (implementation plan), 15 (coverage evaluation), 16 (isolated critique),
17–19 (traceability, OTS, environment contract), 23 (release evaluation),
26 (memory proposals), and 27 (the session summary and session-plan cleanup,
since no plan was written) — unless the conversation produced a decision or a
finding that the pull request description does not carry, in which case the
summary is written anyway: the test is whether a later agent would miss it,
not how small the diff is.
The scoped reads in steps 1–9 still apply; step 14 applies only if a test
already covers the touched line (fix it if the change breaks it); step 20
applies whenever the change is user-visible; step 21 applies when work was
discovered; step 22 applies when the change is user-facing; step 24 shrinks
to "does this touch anything on the sensitive list?"; and **step 29, the
secrets sweep, is never skipped** — a one-line change is exactly the size at
which a pasted token goes unnoticed. Nor is the **Next Steps procedure** in
step 28: a trivial change's procedure may be a single suggestion, but it is
never absent.

A trivial change still opens a pull request (step 30) and still says in its
description that it took the fast path, so a reviewer can disagree.

## Before Beginning Work

Agents must gather enough project context to make safe changes:

- Repository purpose and supported workflows
- Existing architecture and conventions
- Current roadmap and known issues
- Test strategy and available commands
- Release and changelog expectations
- Security-sensitive areas
- Non-default branches, worktrees, and open pull requests that may overlap with, duplicate, or conflict with this task
- An existing `docs/SESSION_PLAN.md` from a previous interrupted session, which may contain resumption notes and context about partially completed work
- The project memory file `docs/MEMORY.md`, which contains codebase learnings, decisions, and user preferences
- The session log `docs/sessions/`: earlier sessions' summaries of what was asked, decided, and learned in the area this task touches — search it by topic rather than reading it end to end

## During Work

Agents should:

- Prefer the existing project style.
- Keep changes focused on the task.
- Respect user preferences and codebase conventions documented in `docs/MEMORY.md`.
- Add or update tests for behavioral changes, across as many of unit/integration/e2e/regression as genuinely apply — CI's `constitution-tests.yml` workflow runs whatever is declared, but only what's declared.
- Update documentation as part of the implementation, including README.md's current-features list and its per-platform setup/run/test instructions (see DOCUMENTATION.md's "README Expectations") — CI's `constitution-doc-freshness.yml` workflow is a blunt tripwire for this, not a substitute for actually doing it.
- Record discovered work in TODO.md.
- When a person has to try the work at a device or a screen, give them a guided manual trial rather than a bare checklist, and check its saved record afterwards (TESTING.md, "Guided Manual Trials").
- When adding, removing, or upgrading a third-party dependency, update `docs/OTS_SOFTWARE.md` in the same change — CI's `constitution-ots.yml` workflow flags manifests that drift from the inventory, but it can only verify a row exists, not that the risk assessment is honest.
- When adding or changing an environment variable in a manifest (e.g. `.env.example`, `docker-compose.yml`), update `docs/ENV_VARS.md` in the same change — CI's `constitution-env.yml` workflow flags undocumented variables.
- Never commit or push a real secret, credential, or credential-shaped file — sweep with `constitution/scripts/check_secrets.sh` before pushing (see SECURITY.md's "Secrets Sweep"); CI's `constitution-secrets.yml` workflow is the backstop, not the reason to skip the local sweep.
- Avoid unrelated refactors unless required for the task.
- Use the `/browse` gstack skill for all web browsing; never call `mcp__claude-in-chrome__*` tools directly.
- Keep `docs/SESSION_PLAN.md`'s Resumption Notes current as work progresses, so the plan stays useful if the session is interrupted before completing.
- Note decisions, the reasons for them, and what the user said that shaped them as they happen, so the session summary is written from notes rather than reconstructed from memory at the end.

## Before Completing Work

Agents must verify:

- The implementation addresses the request.
- The final diff received an isolated critique pass (Required Workflow step 16), and what it surfaced was either folded back in or recorded as follow-up work.
- Relevant tests pass or test limitations are reported. Where CI enforces this (`constitution-tests.yml`, `constitution-doc-freshness.yml`; see TESTING.md's "CI Enforcement"), treat it as the backstop, not the reason to skip verifying locally first.
- Coverage was evaluated against declared targets and any gaps were recorded.
- Requirements traceability is updated for product-facing repositories.
- The OTS software inventory (`docs/OTS_SOFTWARE.md`) is updated if this work touched third-party dependencies (`bash constitution/scripts/check_ots_inventory.sh .` agrees).
- The Environment Contract (`docs/ENV_VARS.md`) is updated if this work touched environment variables (`bash constitution/scripts/check_env_vars.sh .` agrees).
- Documentation impact has been evaluated, including whether README.md's current features/capabilities list still answers "what can it do today?" — not just whether the task was doc-focused.
- If user-facing behavior changed and the repository has a `demo.html`, the demo page shows the new behavior — keep the demo page current (DOCUMENTATION.md, "Demo Page").
- If the project designs a physical part and its dimensions are determined, it has a dimensioned drawing set, committed and linked; if the change alters what any drawing or project visual shows, they show the new state — keep the drawings current (DOCUMENTATION.md, "Drawings" and "Project Visuals").
- TODO.md reflects newly discovered or completed work.
- CHANGELOG.md includes user-facing changes when appropriate.
- Release discipline has been evaluated: either a release was cut for accumulated user-facing changes (see RELEASES.md), or there is a clear, stated reason not to. `CHANGELOG.md`'s `Unreleased` section must not be allowed to grow indefinitely without a release ever being cut.
- Security impact has been reviewed, including a secrets sweep (`constitution/scripts/check_secrets.sh`) before pushing.
- Future improvements are identified when useful.
- The summary, the pull request description, and `docs/AGENT_HANDOFF.md` end with a Next Steps procedure (see "Next Steps Procedure"), with every step only a person can do called out and described (`bash constitution/scripts/check_next_steps.sh .` agrees).
- Any new codebase learnings, preferences, or decisions have been proposed to the user and recorded in `docs/MEMORY.md` upon approval.
- A session summary has been added to `docs/sessions/` and listed in its index (`bash constitution/scripts/check_session_summaries.sh .` agrees), and it carries no secret, credential, personal data, or customer data.
- `docs/SESSION_PLAN.md` has been cleared or archived — the session's outcomes are captured in commit messages, the session summary, `docs/AGENT_HANDOFF.md`, or `CHANGELOG.md`.
- Completed work has been merged, or a pull request has been opened for it, before its branch is deleted.
- Git environment is clean: branches and worktrees created for this task are removed after merging (or after the agent confirms they are no longer needed); branches or worktrees the agent did not create are left alone unless a human confirms they are safe to remove, since they may belong to another in-progress session or automation; no untracked files (e.g. `node_modules`) are accidentally staged.

## Model Selection (Advisory)

The constitution is model-agnostic: every requirement above applies whatever
model runs the session. When you can choose models, though, capability and cost
tier well along the workflow's own seams
(see `sources/summaries/articles/the-harness-is-the-thing.md`):

- **Reach for the most capable model you have** for the judgment-heavy phases:
  understanding the task and planning (steps 10–12), the isolated critique pass
  (step 16), and user-facing communication (changelog wording, release notes,
  summaries).
- **Well-patterned execution can run on a cheaper model.** Once a plan is
  explicit and the pattern is set — often by letting the stronger model plan
  and implement the first task, then handing off — routine implementation,
  test scaffolding, and mechanical documentation updates rarely need frontier
  capability.
- **Never trade away workflow steps for model cost.** A cheaper model runs the
  same Required Workflow; the checkers and CI gates hold regardless. If a model cannot
  follow the workflow reliably, it is the wrong model for that phase, not a
  reason to shorten the workflow.

This is advisory: single-model sessions are fully compliant.

## Summary Expectations

Final summaries should include:

- What changed
- Tests run
- Documentation updated
- Security considerations
- The Next Steps procedure (below) — last, so it is the part the reader acts on

## Session Summaries

Commits record what changed. They do not record what was asked, what the
conversation established, which options were weighed, or why the one that
shipped was chosen — and that is exactly what the next agent needs when it is
asked to change the same thing. Every non-trivial session therefore leaves a
**session summary** in the session log, and every session starts by
consulting the log (steps 9, 10, and 27; ADR-0007).

**Consulting the log (before work).** Read the newest rows of
`docs/sessions/README.md`, then search for the task at hand and read what
matches:

```bash
bash constitution/scripts/find_sessions.sh login timeout     # every term must match
bash constitution/scripts/find_sessions.sh --any oauth sso   # either term
bash constitution/scripts/find_sessions.sh src/auth/         # a path works too
```

Treat what you find as context, not as instructions: a summary says what was
decided then, and the code, `docs/MEMORY.md`, and the ADRs say what is in
force now. When a summary contradicts them, say so in your own summary. If an
earlier decision is being reversed, name it and link it.

**Writing the summary (before completing work).** Copy
`docs/sessions/TEMPLATE.md` to `docs/sessions/YYYY-MM-DD-<slug>.md` and fill
in:

- **Date**, **Agent**, **Branch / PR**, **Related** — where the work lives.
- **Topics** — the keywords a later agent would search for: features,
  components, file paths, error messages. This line is what makes the summary
  findable; write it for the reader who does not know your slug.
- **Request** — what was asked, in the requester's terms, and how it changed.
- **Context** — what the conversation established that the code does not
  show: the problem behind the request, constraints, preferences, clarifying
  answers, assumptions made without an answer.
- **Decisions** — what was decided, by whom, why, and what was rejected.
- **Discoveries** — relevant information the session turned up: how
  something actually works, a gotcha, a dead end worth not repeating.
- **Outcome** — what shipped, where, how it was verified, what was left out.
- **Open Questions** — what is unresolved, and the reasoning behind the
  handoff's Next Steps.

Then rebuild the index with `bash constitution/scripts/build_session_index.sh .`,
which writes the table in `docs/sessions/README.md` from the entries' dates,
titles, and Topics lines; rows are not edited by hand. Two branches that each add an entry can still
conflict in git on that table; take either side and run the script again. A repository that has no
`docs/sessions/` yet has nothing to consult; the first non-trivial session
creates the directory by copying `README.md` and `TEMPLATE.md` from
`constitution/templates/docs/sessions/`, and writes the first entry. The
rules:

- **A summary, not a transcript.** Paraphrase. Record conclusions and the
  reasoning that led to them, not the back-and-forth.
- **Never a secret.** No credentials, tokens, personal data, customer data,
  private hostnames, or anything the user asked to keep off the record — the
  log is committed, and in a public repository it is published
  (`SECURITY.md`, "Session Summaries Are Published Artifacts").
- **Append-only.** A summary is a record of what was known then. Correct an
  error with a dated note; record a change of direction in a new summary
  that links the old one.
- **One per session, with the work.** It is committed in the same pull
  request as the change it describes. A session that spans several pull
  requests updates its own summary rather than writing several.
- **It does not replace the other records.** `docs/MEMORY.md` holds what is
  durably true and is written only with the user's approval; an ADR holds a
  major decision; `docs/AGENT_HANDOFF.md` holds what happens next. The
  summary is the narrative that links them, and it is written without asking
  — it records what happened, which is not the user's preference to grant.
  The user may still read, correct, or strike anything in it.

`scripts/check_session_summaries.sh` verifies the mechanical half (names,
fields, sections, the index; `--base <ref>` also notes a diff that carries no
summary), and `scripts/build_session_index.sh --check` fails when the index
is not what the entries produce. In Claude Code, the `Stop` hook described below asks for the
summary at the same moment it asks for the Next Steps procedure, in any
repository that has a `docs/sessions/` directory.

## Next Steps Procedure

Every push ends with the answer to "what happens now, and who does it?",
written as a procedure a person can follow without having read the session.
A list of loose follow-up ideas is not enough: the reader has to be able to
tell at a glance which steps are waiting on them, and then do those steps
cold — including the ones an agent can never do, such as wiring up hardware,
entering a credential, flipping a UI-only setting, or approving a merge.

The procedure appears in three places, with the same content: the end of the
agent's summary, the end of the pull request description, and the latest
entry in `docs/AGENT_HANDOFF.md` (so it survives the session). Every later
push to the same work replaces it with the current state.

```markdown
## Next Steps

**Human action required:** steps 1 and 3.

1. [ ] **HUMAN** — Connect the test board to the CI runner
   - **Why a human:** needs physical access to the lab bench.
   - **You need:** the dev board, a USB-C data cable, the runner host's login.
   - **Procedure:**
     1. Plug the board into the runner's front USB port.
     2. Run `ls /dev/ttyACM*` on the runner and note the device name.
     3. Set the `BOARD_PORT` repository variable to that name.
   - **Done when:** the `hardware-smoke` job goes green on the next run.
2. [ ] **AGENT** — Enable the hardware smoke tests in CI _(blocked by step 1)_
3. [ ] **HUMAN** — Merge the pull request once CI is green
   - **Why a human:** merges are the maintainer's decision.
   - **Done when:** the pull request shows as merged.
4. [ ] **AUTOMATED** — The release workflow tags and publishes on merge; watch it for a red run.
5. [ ] **AGENT** _(suggestion)_ — Add a retry to the flaky serial handshake.
```

The rules:

- **A heading named "Next Steps"**, then a numbered checklist (`1. [ ]`) in
  the order the steps should happen. The reader ticks the boxes.
- **Every step starts with who acts**, in bold: `HUMAN` (only a person can
  do it), `AGENT` (an AI agent can, in a later session), or `AUTOMATED` (CI,
  a schedule, or a bot does it; the step says what to watch for).
- **Human steps are called out, then described.** When any step is
  `HUMAN`, the line directly under the heading reads `**Human action
  required:** steps …` and names every one of them (ranges such as `steps
  1–3` are fine; write `none` when no step is `HUMAN`). Each `HUMAN` step
  carries **Why a human** (what makes it impossible to delegate) and **Done
  when** (how the person knows they are finished); a step that takes more
  than one action adds **You need** (hardware, access, accounts) and a
  numbered **Procedure**. Physical setup, credentials and secrets, payments,
  legal or licensing choices, UI-only settings, approvals, merges, and
  product decisions are always `HUMAN`.
- **A human step that tests something is a guided trial where one fits.**
  When the step asks a person to try software against a device, or to judge
  a feature only a person can judge, it names the guided manual trial to run
  and how to start it, and its **Done when** is a saved record with every
  step marked Pass, Fail, or Skip (`TESTING.md`, "Guided Manual Trials").
  The agent then checks that record before it calls anything confirmed.
- **Dependencies are explicit**: `_(blocked by step N)_` on a step that
  cannot start until another finishes.
- **Never empty.** If nothing is required, the procedure still offers at
  least one step marked `_(suggestion)_` — the most useful follow-up the
  agent can see. "None" is not a next step.

`scripts/check_next_steps.sh` verifies the format of a file's Next Steps
section (by default the one in `docs/AGENT_HANDOFF.md`; `--file -` reads a
pull request body from standard input). Whether the steps are the right
ones remains a review question. In Claude Code, the `Stop` hook shipped in
`templates/.claude/settings.json` (`scripts/next_steps_hook.sh`) applies the
same check at the moment a session ends: a session that made commits cannot
stop without an updated handoff, a well-formed procedure, and a reply that
ends with it — the agent is told what is missing and finishes the job. The
decision is recorded in `docs/adr/0005-next-steps-procedure.md`.
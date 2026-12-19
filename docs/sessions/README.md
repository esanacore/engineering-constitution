# Session Log

One summary per working session: what was asked, the context the conversation
established, the decisions and their reasoning, what was learned, and what
shipped. Commits and the changelog record *what changed*; this log records
*why*, so a later agent or person can find it instead of rediscovering it.

**Before starting work**, read the newest rows below, then search the log for
the task's topic and read the summaries that match:

```bash
bash scripts/find_sessions.sh <keyword> [<keyword>...]
```

The scripts are bash and the commands are the same on every platform: Linux
and macOS run them as written; on Windows, run them from Git Bash or WSL.

**Before completing non-trivial work**, copy `TEMPLATE.md` to `YYYY-MM-DD-<slug>.md`, fill
it in, and rebuild the table below with
`bash scripts/build_session_index.sh .` (it is generated from the entries; do not
edit rows by hand). Summaries are append-only:
correct a mistake with a dated note, and record a change of direction in a
new summary that links the old one. A summary is not a transcript and never
carries secrets, credentials, personal data, or customer data.

`bash scripts/check_session_summaries.sh .` checks the format and
that every summary is listed here.

## Index

Newest first.

| Date | Session | Topics |
| --- | --- | --- |
| 2026-12-19 | [Fix the two bump-tooling gaps](2026-12-19-bump-tooling-gaps.md) | bump_adopters.sh, regenerate, manifest, patients-served, add_instruction_rule.sh, instruction files, instruction_files.sh, instruction_rule.awk, fleet bump, drawings rule |
| 2026-12-19 | [Make the plate optional and add the project-visuals skill](2026-12-19-optional-drawings-project-visuals.md) | drawings, plate, optional, ADR-0010, project-visuals, project_facts.sh, check_visual_sources.sh, docs/visuals, Mermaid, diagrams, check_drawings.sh, bootstrap --drawings |
| 2026-12-19 | [Remove book material and add a private book library](2026-12-19-private-book-library.md) | copyright, books, private library, book_library.sh, private-book-library, KNOWLEDGE_SOURCES.md, sources, overlap check, ADR-0011, MCP server, check_source_summaries.sh |
| 2026-12-18 | [Add guided manual trials to the testing standard](2026-12-18-guided-manual-trials.md) | guided manual trial, manual testing, hardware, firmware, simulated device, TESTING.md, MANUAL_TRIAL.md, release, 1.58.0, fleet bump, Next Steps HUMAN step, Done when, traceability evidence, ADR-0009, ch9329-cli |
| 2026-12-13 | [Prepare the 1.57.0 release](2026-12-13-release-1-57-0.md) | release, 1.57.0, drawings, ADR-0008, check_drawings.sh, formal figures, QUANTITY, cross-spawn, Dependabot alerts, mcp-server lockfile, workflow approval, action_required, fleet bump |
| 2026-11-21 | [Resolve the handoff pull-request merge conflict](2026-11-21-resolve-handoff-conflict.md) | merge conflict, origin/main, AGENT_HANDOFF.md, git merge |
| 2026-11-20 | [Drawings standard: a plate for every repository, a drawing set for hardware](2026-11-20-drawings-and-the-plate.md) | drawings, plate, patent-style drawing, exploded view, docs/drawings, check_drawings.sh, mechanical drawings, CAD, drawing set, ADR-0008, recommended tier, deprecation window |
| 2026-11-14 | [Tag and roll out 1.55.0, then generate the session-log index](2026-11-14-generated-session-index.md) | build_session_index.sh, session log index, docs/sessions/README.md, fleet bump, bump_adopters.sh, check_compliance.sh --strict, recommended tier, ubuntu-latest, Python 3.8, JDK 25, v1.54.0 backfill |
| 2026-11-14 | [Sales pitch deck for the engineering constitution](2026-11-14-pitch-deck.md) | pitch-deck.html, consulting, AI-native FDE, harness expert, sales, marketing, demo.html, stakeholder presentation |
| 2026-11-14 | [Prepare the 1.55.0 release](2026-11-14-release-1-55-0.md) | release, 1.55.0, version references, CHANGELOG, missing tag, v1.54.0, v1.53.0, GitHub Release, OTS inventory, Dependabot, fleet bump |
| 2026-11-14 | [Prepare the 1.56.0 release and settle the session-log questions](2026-11-14-release-1-56-0.md) | release, 1.56.0, ADR-0007 decisions, recommended tier, approval gating, docs/MEMORY.md, build_session_index.sh --check, constitution-compliance.yml, RELEASES.md, fleet rollout |
| 2026-11-14 | [Add session summaries and a searchable session log](2026-11-14-session-summaries.md) | session summaries, session log, docs/sessions, conversational context, decisions, agent memory, find_sessions.sh, check_session_summaries.sh, AI_WORKFLOW steps 9 10 27, next_steps_hook.sh, instruction templates, ADR-0007 |

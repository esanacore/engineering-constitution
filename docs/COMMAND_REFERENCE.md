# Command Reference

Every command runs from the repository root. Checkers follow the shared
contract in `TESTING.md` ("CI Enforcement"): warn by default, `--strict` to
fail, `--help` for usage, exit `2` on a usage error.

## Testing

- `bash scripts/run_all_tests.sh`: run every `scripts/test_*.sh` suite (the declared "Full suite").
- `bash scripts/run_all_tests.sh --quiet`: one line per suite; failing output replayed.
- `bash scripts/test_<name>.sh`: run one suite.
- `bash scripts/run_declared_tests.sh --strict .`: what CI runs; reads the command from `docs/TEST_PLAN.md`.

## Session Log

- `bash scripts/find_sessions.sh <keyword>...`: earlier session summaries mentioning every term, best match first (`--any` for either term, `--list` for all, `--limit <n>`).
- `bash scripts/build_session_index.sh .`: rebuild the index table in `docs/sessions/README.md` from the entries (`--check` to fail when it is stale, without writing).
- `bash scripts/check_session_summaries.sh .`: format and index check for `docs/sessions/` (`--strict` to enforce).
- `bash scripts/project_facts.sh .`: what the project records about itself, with sources; `--output docs/visuals/project.md` draws it.
- `bash scripts/check_visual_sources.sh .`: check that visuals in `docs/visuals/` are backed by project files.

## Self-Governance (what CI runs against this repository)

- `bash scripts/check_secrets.sh --strict .`
- `bash scripts/check_instruction_templates.sh --strict --anchor SESSION_PLAN --anchor MEMORY.md --anchor "Next Steps procedure" --anchor "demo page current" --anchor "docs/sessions" --anchor "drawings current" .` (also `templates` and `examples/sample-project`; CI passes the Next Steps anchor explicitly)
- `bash scripts/check_readme.sh --strict .` (also `--file templates/README.md` and `--file templates/docs/SETUP.md`)
- `bash scripts/check_next_steps.sh --strict .` (or `--file -` to check a pull request body piped on standard input)
- `bash scripts/check_session_summaries.sh --strict .` (also `examples/sample-project`; `--base <ref>` adds the no-summary tripwire)
- `bash scripts/check_skills.sh --strict .`
- `bash scripts/check_demo_page.sh --strict .`
- `bash scripts/check_drawings.sh --strict .` (also `examples/sample-project`)
- `bash scripts/check_visual_sources.sh --strict .`
- `bash scripts/check_wiki_links.sh --strict .`
- `bash scripts/check_ots_inventory.sh --strict --manifest-dir mcp-server .`
- `bash scripts/test_release_docs.sh`
- `bash scripts/check_compliance.sh .` (informational: the source repository has no `constitution/` submodule)

## Adopter-Facing Checkers (run through the submodule by adopters)

- `check_compliance.sh`, `check_traceability.sh`, `check_version_alignment.sh`, `check_constitution_freshness.sh`
- `check_doc_freshness.sh --base <sha> --head <sha>`, `check_wiki_freshness.sh --base <sha> --head <sha>`
- `check_ots_inventory.sh`, `check_env_vars.sh`, `check_architecture.sh`, `check_secrets.sh`
- `run_declared_tests.sh`, `measure_instruction_weight.sh`

## Bootstrap and Fleet

- `bash scripts/bootstrap.sh [--force] [--agents=<list>] <project> <constitution-url>`: adopt the constitution in a repository.
- `bash scripts/audit_adopters.sh [--fetch] <parent-dir>...`: report which adopters are behind.
- `bash scripts/bump_adopters.sh --sha <commit> --repos <file> [--no-pr]`: pin the fleet to a release (see `RELEASES.md`).
- `bash scripts/add_instruction_rule.sh --rule <text> --after <phrase> [--label <text>] [--dry-run] [dir]`: add one rule to every agent instruction file of a repository.
- `bash scripts/setup-machine.sh`: one-time per-machine agent toolchain install.

## Release

- `bash scripts/version_analyzer.sh .`: suggest the next version from Conventional Commit prefixes.
- `bash scripts/check_release_tag_alignment.sh .`: prove `VERSION`, `HEAD`, and the latest tag agree.

## Private Book Library

- `bash scripts/book_library.sh add <file>`: add a book you own to your private library, outside every repository.
- `bash scripts/book_library.sh list`: show which books still need notes.
- `bash scripts/book_library.sh done <id>`: mark a book's notes finished; refused while they repeat its wording.
- `bash scripts/book_library.sh check .`: report project files that repeat eight or more words in a row from your books.
- `bash scripts/check_source_summaries.sh`: deprecated (ADR-0011).

## MCP Server

- `cd mcp-server && npm install && node index.js`: run the server on stdio.

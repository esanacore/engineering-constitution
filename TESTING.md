# Testing Standards

Testing is required for sustainable software delivery.

## Core Expectations

- All new functionality should include automated tests.
- Bug fixes should include regression tests.
- Changed behavior should update existing tests.
- Broken tests should be repaired rather than bypassed.
- Coverage should not be reduced without explicit justification.
- Every requirement with a stable ID should map to at least one test (see `DOCUMENTATION.md` and `docs/REQUIREMENTS_TRACEABILITY.md`).

## Preferred Testing Pyramid

Use a balanced testing strategy:

1. Unit tests for isolated behavior.
2. Integration tests for interactions across modules, services, or storage.
3. End-to-end tests for critical user workflows.

## Testability

Testability is a design requirement.

Prefer designs that:

- Separate pure logic from side effects.
- Make dependencies explicit.
- Support deterministic tests.
- Avoid hidden global state.
- Provide stable interfaces for verification.

## Coverage Targets

Each repository should declare explicit coverage targets in `docs/TEST_PLAN.md` rather than relying on an implicit goal. Targets should be expressed as concrete, measurable thresholds, for example:

- A line or statement coverage floor (for example, 80 percent).
- A branch coverage floor for critical modules.
- A requirement may state that security-critical or high-risk modules carry a higher floor than the repository-wide default.

New or modified code should meet the declared floor on its own rather than relying on untouched legacy code to keep the aggregate number up.

## Continuous Coverage Evaluation

Coverage should be evaluated continuously, not measured once. On every change, coverage should be measured locally and, where possible, enforced in CI, with the latest figures recorded in `docs/TEST_PLAN.md`.

- Treat a downward trend as a signal to investigate, even when the number stays above the floor.
- A change that drops measured coverage below a declared floor requires explicit, documented justification.

## Coverage Gap Analysis

An aggregate coverage percentage hides which behavior is untested. Coverage gaps should be analyzed and recorded rather than left implicit behind a single number.

- Record known untested behavior in the `docs/TEST_PLAN.md` gap log, with a risk level and a follow-up item in `TODO.md` under Testing.
- For product-facing repositories, any requirement ID with no verifying test is a coverage gap; reconcile gaps against `docs/REQUIREMENTS_TRACEABILITY.md`.

## Test Data

Fixtures, seed scripts, and recorded responses are synthetic. Never copy a
production record, a real customer, or a real credential into a test, however
anonymized it looks — a name and a date of birth survive most anonymization,
and a fixture committed once is in history forever. Generate data that has the
*shape* of the real thing (the same fields, edge cases, and volume), label it
as fake where a reader might mistake it, and keep anything that must resemble
a secret (a signing key for a signature test, an API token for a client test)
obviously invalid and gitignored when it is not. See `SECURITY.md`'s "Data
Classification" for the levels this rule protects and the secrets sweep for
the credential-shaped subset it can catch mechanically.

## Guided Manual Trials

Some behavior only a person can judge: a new board on the bench, a window
that takes over the keyboard, a motor that should turn the right way. An
automated test cannot stand in for that person, and an unguided trial gives
little back. Three things go wrong without a guide:

- The agent runs the program and reads its output. The person uses the
  device, sees nothing, and cannot tell whether anything worked.
- A flat checklist ("type, click, drag, scroll") leaves no record of which
  output belongs to which item, or whether an item was tried at all.
- "All looks good" hides real findings, and false alarms too.

A repository that drives hardware or firmware should run such a trial as a
**guided manual trial**. So should any repository for a feature that only a
person at the device or the screen can judge. Elsewhere it is a suggestion.
It adds to automated tests and never replaces one: whatever a test can check
is still checked by a test.

The trial has these parts:

- **Simulated device first.** Run the steps against a simulated device, so
  that nothing can reach real hardware, and say so on screen. Then run the
  same steps, with the same numbers, against the real device.
- **A guide beside the thing under test.** A small window or terminal that
  stays in view and shows one step at a time: what to do, and what the tester
  should see.
- **The thing under test runs as its own program**, apart from the guide, so
  that focus and input behave as they do in real use.
- **Live feedback.** As the tester acts, the guide shows what would be sent
  to the device, the program's own status, and the raw events the system
  reported. Raw events are what tell a real fault from a false alarm.
- **A mark and a note for every step.** Pass, Fail, or Skip, with free text.
  The tester can go back to redo a step, and can start from a named step to
  run again only what is open.
- **A record kept with the step it belongs to.** A timestamped event log and
  a results file, saved in a git-ignored folder (for example
  `private/trials/`). The record can hold serial numbers, device paths, host
  names, and keys the tester typed, so it is never committed and never pasted
  whole into a document (`SECURITY.md`, "Data Classification").
- **The agent checks the record against each Pass.** A mark is the tester's
  opinion; the record is the evidence. A step marked Pass whose record does
  not show the action is still open. Say so; do not count it.
- **Results are written down as confirmed or still open.** Confirmed results
  go to the repository's findings or test documentation, in a few plain
  lines. Each open step goes to `TODO.md` under Testing, naming the trial and
  the step to run again.

How it ties to the other standards:

- **Requirements.** A confirmed step may be cited as evidence in
  `docs/REQUIREMENTS_TRACEABILITY.md`, next to any automated test: the trial,
  the step, the date, and whether the device was simulated or real. A step on
  a simulated device does not verify a requirement about the real one.
- **Gaps.** Behavior that only a manual trial covers stays in the
  `docs/TEST_PLAN.md` gap log, marked as covered by hand, with the trial
  named. Automate it when a way is found.
- **Next Steps.** A `HUMAN` step that asks a person to test names the trial
  and how to start it. Its **Done when** is a saved record with every step
  marked, not "it works" (`AI_WORKFLOW.md`, "Next Steps Procedure").

`templates/docs/MANUAL_TRIAL.md` is a starting point for the step list and
the report. The framework does not ship a guide program: the guide depends on
the device and the toolkit, so each repository writes its own, and keeps it
small (`docs/adr/0009-guided-manual-trials.md`). The worked example is
[`scripts/guided_trial.py` in `ch9329-cli`](https://github.com/esanacore/ch9329-cli/blob/main/scripts/guided_trial.py),
a Tk guide for a keyboard and mouse pass-through window.

## Governance Tooling Must Be Tested

The optional product discovery checker has negative regression cases for stale
revision/digest bindings, incomplete decision records, blocking unknowns and
requirement references. It does not execute product tests or certify human
approval. Its suite is discovered by the existing full-suite runner.

Scripts that enforce the standards — coverage gates, requirements-traceability checkers, version gates, bootstrap and audit scripts — are themselves code, and a silent bug in them removes the protection they appear to provide. Treat governance tooling as production code:

- Give every reference checker or gate unit tests, including **negative cases** that prove it fails when it should.
- A traceability checker must have a test proving a missing system-layer ID (for example, `FR-007`) is still detected when a same-numbered ID from another layer (for example, `BB-FR-007`) is present. Pattern matchers that are not anchored on both sides pass this case incorrectly; see the ID-grammar guidance in `DOCUMENTATION.md`.
- A checker that can only pass is worse than no checker, because it advertises a guarantee it does not deliver.

The framework ships a reference traceability checker, `scripts/check_traceability.sh`, that adopters can run through the `constitution/` submodule. It confirms that every requirement ID declared in `docs/PRODUCT_REQUIREMENTS.md` has a non-empty verifying-test entry in `docs/REQUIREMENTS_TRACEABILITY.md`, matching IDs by exact cell value so a layered ID never satisfies a system-layer ID. Its own negative-case suite (`scripts/test_check_traceability.sh`) includes the `BB-FR-007` / `FR-007` collision case described above. Use it as the worked example of this standard.

The framework also ships `scripts/check_compliance.sh`, which verifies an adopting repository carries the required governance files, with negative-case tests (`scripts/test_check_compliance.sh`) proving it fails on a missing required file and honors its strict modes.

The framework also ships `scripts/book_library.sh`, which keeps a person's private book library (`KNOWLEDGE_SOURCES.md`, ADR-0011). Its tests (`scripts/test_book_library.sh`) prove that a location Git would track is refused, that copied wording is caught in notes and in a project across line breaks, case, and punctuation, that protected files are refused, and that this repository itself carries no book or article material. `scripts/check_source_summaries.sh` is deprecated and keeps its tests until it is removed.

The framework also ships `scripts/check_version_alignment.sh`, which verifies that adopter-facing files do not drift away from the actual pinned `constitution/VERSION`. Its companion tests (`scripts/test_check_version_alignment.sh`) cover both a mismatched `CONSTITUTION_VERSION` file and a stale governance-document reference.

The framework also ships `scripts/run_declared_tests.sh`, which extracts the "Full suite" command an adopter declares in `docs/TEST_PLAN.md` and runs it, so "run all automated tests" is enforced in CI rather than left to an agent remembering to run them locally. Its negative-case tests (`scripts/test_run_declared_tests.sh`) prove a missing or still-placeholder command warns by default and fails under `--strict`, and — the more important guarantee — that a *declared* command which fails always fails this checker, with or without `--strict`. A checker that only enforces the "did you declare something" case and not the "does the declared thing actually pass" case would let broken tests through unnoticed.

The framework also ships `scripts/check_doc_freshness.sh`, a CI Enforcement tripwire (below) that flags a pull request changing source files without touching `README.md`/`CHANGELOG.md`. It is intentionally blunt, not smart change detection — pure refactors and test-only changes will sometimes trip it too, which is why it warns by default rather than failing. Its tests (`scripts/test_check_doc_freshness.sh`) prove both directions: a real doc-worthy change with no doc update is flagged, and changes limited to the ignore list (`docs/**`, lockfiles, etc.) are correctly *not* flagged even under `--strict` — a checker whose ignore list silently does nothing would just be noise with extra steps.

The framework also ships `scripts/check_secrets.sh`, which sweeps tracked and untracked-but-not-gitignored files for secrets that should never reach a remote: credential-shaped filenames (`.env`, `id_rsa`, `*.pem`, `credentials.json`, ...) and high-confidence content patterns (AWS access keys, GitHub/Slack tokens, PEM private key blocks). See `SECURITY.md`'s "Secrets Sweep" section. Its tests (`scripts/test_check_secrets.sh`) prove a real hit always fails regardless of `--strict` — for both a tracked secret-shaped file and an untracked one that was never even committed — that a placeholder file (`.env.example`) is not flagged, and that the separate `.gitignore`-coverage recommendation follows the warn-by-default, `--strict`-to-fail contract the other checkers use.

The framework also ships `scripts/check_ots_inventory.sh`, which cross-checks the runtime dependencies declared in a repository's root-level manifests (`package.json`, `requirements.txt`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Gemfile`) against the OTS software inventory (`docs/OTS_SOFTWARE.md`; see `DOCUMENTATION.md`'s "OTS Software Inventory" section), so a dependency added without documentation is flagged in the same change rather than found in a later audit. Manifest names are matched against the inventory's Name cells by exact value (case-insensitive), never by substring — its negative-case tests (`scripts/test_check_ots_inventory.sh`) prove an inventory row for `dunder-proto` cannot satisfy a check for the dependency `proto`, that unfilled `<placeholder>` rows never count as documentation, and that the declared scope is real: package.json `devDependencies`, Cargo.toml `[dev-dependencies]`, and go.mod `// indirect` requires are excluded, while inventory rows beyond the manifests (system-level OTS such as databases) are informational and never fail the check.

The framework also ships `scripts/check_env_vars.sh`, which cross-checks the environment variables declared in a repository's root-level manifests (`.env.example`, `.env.template`, `docker-compose.yml`) against the Environment & Configuration Contract (`docs/ENV_VARS.md`; see `DOCUMENTATION.md`'s "Environment & Configuration Contract" section), so a configuration variable added without documentation is flagged in the same change rather than found in a later deployment issue. Variables are matched against the contract's Variable cells by exact value. Negative-case tests (`scripts/test_check_env_vars.sh`) verify that missing variables fail the check in strict mode, and that unfilled `<placeholder>` rows do not satisfy the check.

The framework also ships `scripts/check_architecture.sh`, the one checker that verifies code *structure* rather than the presence of a file: a repository can carry every governance document and still have its domain layer importing its web framework. When a project declares its layers in `docs/ARCHITECTURE.md` under a `Layer Boundaries` heading (see `ARCHITECTURE.md`'s "Enforcing the Dependency Rule"), it scans every source file under each layer and reports imports that resolve to a layer the importing layer may not depend on, across Python, JavaScript/TypeScript, Go, Java/Kotlin/Scala, Swift, Rust, C#, Ruby, and PHP. Relative imports are resolved against the importing file's directory first, so `from '../infrastructure/repo'` is caught even though it never spells the layer path literally. It also runs a graph pass over the declared table, because a cycle is invisible to a per-import check: if two layers may each depend on the other, every edge of that cycle is individually legal under its own allow-list, yet dependencies cannot point inward. Checking the declared graph is sufficient rather than a shortcut — every real import is either permitted (an edge already in that graph) or a violation already reported — and it catches an unsound architecture before any code exercises it. A `May Depend On` entry naming no declared layer is surfaced too, since a typo there permits nothing and silently makes a layer stricter than intended. It reads each language's module roots — the `module` prefix from `go.mod`, `paths` aliases and `baseUrl` from `tsconfig.json`, a top-level `src/` for src-layout projects — so an import can be compared to a layer path in the same terms rather than by directory name alone. Attribution then runs in two passes over every candidate form of the reference: full declared paths across all layers first, then the shortest tail of each layer's path that is unique among all layers. The ordering is load-bearing, and getting it wrong produced a false negative that shipped in 1.39.0: testing both matches per layer in turn let an earlier layer's directory name beat a later layer's exact path, and when the wrong answer was the importing layer itself the import was dropped as a self-import and the violation vanished silently. Two layers sharing a directory name (`x/a/core`, `x/b/core`) are resolved the moment an import spells the disambiguating parent (`b/core` names only the second), with the longest matching suffix winning; an import naming only the bare shared name declines rather than guessing, because either guess reassigns a real dependency. Imports are attributed by path *component*, never by substring; negative-case tests (`scripts/test_check_architecture.sh`) prove a layer named `db` is not matched by an import of `dbutils`, that a legal inward dependency is never flagged, that a shared basename is resolved when a parent segment disambiguates it but declines when only the bare name is present, that a third-party Go import is not mistaken for an internal one, that an acyclic diamond is not mistaken for a cycle, that a cycle reachable from several entry points is reported once rather than once per path, and that vendored code under `node_modules/` is not attributed to the project. Layer enforcement is opt-in per project, since only the project knows its own layering — a repository with no table is never failed for lacking one.

That checker also reports **structural signals** (oversized files, crowded directories) which are advisory and never affect exit status, even under `--strict`. This is a deliberate exception to the usual pattern: `ARCHITECTURE.md`'s SRP guardrail says not to split a module merely because it is long, so failing a build on line count would contradict the principle the checker exists to serve. Its tests assert this directly — a 700-line file under `--strict` must still exit 0.

The framework also ships `scripts/check_wiki_freshness.sh`, a CI Enforcement tripwire (below) that flags a pull request which **adds or removes** source files without touching the wiki that catalogues them (see `docs/adr/0001-wiki-subsystem.md`). It is deliberately a *higher* bar than `check_doc_freshness.sh`, not a duplicate of it: doc-freshness asks "did any source change update README.md/CHANGELOG.md?", while this asks the narrower, wiki-shaped question "did the set of things this repository contains change — a file appeared or disappeared — without the wiki being updated?". Modifying existing files never trips it; only additions and deletions do, because a wiki is a high-altitude catalogue of capabilities, not a per-line mirror of the code. Its tests (`scripts/test_check_wiki_freshness.sh`) prove exactly that defining property — a modify-only diff exits 0 even under `--strict` — alongside the cases governance tooling must cover: an added file is flagged, a deleted file is flagged too (deletions are structural change, not only additions), test files and `docs/`/lockfile additions are correctly ignored, a custom `--wiki-dir` is honored, and a missing `--base`/`--head` reports a usage error. A checker whose ignore list silently did nothing, or that fired on every edit, would just be a noisier doc-freshness with no reason to exist.

The framework also ships `scripts/check_wiki_links.sh`, which verifies a wiki directory's internal integrity rather than its freshness: it flags dangling `[[WikiLinks]]` (a link whose target page does not exist) and orphan pages (a non-special page no other page links to). Link resolution follows GitHub's wiki (Gollum) rules — `[[Display|Target]]` resolves to the target, spaces map to hyphens, an `#anchor` is ignored, external `://` targets are skipped, and page names match case-insensitively — so the checker agrees with how the published wiki actually resolves links. Its tests (`scripts/test_check_wiki_links.sh`) prove a clean wiki passes even under `--strict`, that a dangling link and an orphan page are each caught, that the resolution rules do not turn a valid `[[Display|Target]]`/external/case-variant link into a false positive, that special pages (`Home`, `_Sidebar`, `_Footer`, `_Header`) are never reported as orphans, that a custom `--wiki-dir` is honored, and that a bad option reports a usage error — a link checker that silently resolved nothing would pass every wiki, including a broken one.

The framework also ships `scripts/check_instruction_templates.sh`, which verifies that every agent instruction file present in a directory (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`, `.goosehints`, the Solon agent, `docs/HELP.md`, and the rest) carries the same guidance anchors — by default the session-plan and project-memory rules. Keeping the vendor instruction files aligned was a manual grep, and the session-plan rollout missed half of them the first time; the constitution now runs this checker in CI against its root, its `templates/`, and its sample project, and the first run found twelve files that had drifted. Its tests (`scripts/test_check_instruction_templates.sh`) prove a file missing an anchor is named with the anchor it lacks, that files the checker does not know about are ignored, that custom `--anchor` values replace the defaults, and that a directory with no instruction files is not a failure.

`scripts/add_instruction_rule.sh` adds a rule to those same files; the two scripts share one file list (`scripts/lib/instruction_files.sh`). Its tests (`scripts/test_add_instruction_rule.sh`) prove a rule never lands inside a wrapped bullet or nested items, that numbered lists are renumbered, that a file with no matching item is named, left unchanged, and fails the run, that examples in code fences and comments are ignored, and that a second run changes nothing.

The framework also ships `scripts/check_demo_page.sh`, which checks a repository's `demo.html` against the mechanical half of `DOCUMENTATION.md`'s "Demo Page" standard: no remote resource loads, scripts and styles inline, no build-output or private-network references, and a link from `README.md`. Its tests (`scripts/test_check_demo_page.sh`) cover each finding kind, multi-line and uppercase tags, `>` inside quoted attributes, commented-out markup, page text that must not be scanned, and the shipped `templates/demo.html` passing its own checker.

The framework also ships `scripts/check_readme.sh`, which checks a README (or, with `--file`, `docs/SETUP.md` and any other document that hands the reader a command) against the mechanical half of `DOCUMENTATION.md`'s README standard: fenced command blocks come with a supported-platforms statement and mention Windows and macOS — naming a platform as unsupported counts — and `<details>` blocks have the blank lines the renderer needs, one level of nesting, a close, a summary that says what is inside, no `##`/`###` headings, and no POSIX shell commands in a block whose summary names Windows without naming Git Bash or WSL (whose syntax is bash syntax). Whether each platform's commands are correct stays a review question. Its tests (`scripts/test_check_readme.sh`) cover each finding, fenced and commented-out examples that must not count, and the worked examples (`templates/README.md`, `templates/docs/SETUP.md`, this repository's README) passing it.

The framework also ships `scripts/check_next_steps.sh`, which checks the Next Steps procedure that `AI_WORKFLOW.md` requires at the end of every push (ADR-0005): a "Next Steps" heading, a numbered checklist, every step tagged HUMAN, AGENT, or AUTOMATED, every HUMAN step carrying "Why a human" and "Done when", and a "Human action required" line naming exactly the HUMAN steps. It reads `docs/AGENT_HANDOFF.md` by default or a pull request body on standard input. Its tests (`scripts/test_check_next_steps.sh`) cover each finding, fenced and commented examples that must not count, section scoping, and the documented example, this repository's handoff, and the shipped handoff template passing it.

`scripts/next_steps_hook.sh` is the Claude Code hook that applies the same check when a session ends; `scripts/test_next_steps_hook.sh` drives it with real hook input against throwaway Git repositories: no commits (never blocked), a stale or uncommitted handoff, a malformed procedure, a reply without a well-formed procedure, the once-only block (`stop_hook_active`), a resumed session keeping its baseline, commits that are not the session's (a branch switch, a fast-forward pull, an old commit), a question-only turn after a compliant push, a subdirectory working directory, the opt-out, and the shipped settings registering both hooks.

The framework also ships `scripts/check_session_summaries.sh`, which checks the session log that `AI_WORKFLOW.md` step 27 writes (ADR-0007): every `docs/sessions/YYYY-MM-DD-<slug>.md` carries a title, a `**Date:**` matching its name, a non-empty `**Topics:**` line, and non-empty Request, Context, Decisions, Discoveries, Outcome, and Open Questions sections, carries no unanswered template prompt, and is linked from the index, which in turn links nothing missing; `--base <ref>` adds a blunt tripwire for a diff that changes files without adding or updating a summary. Its tests (`scripts/test_check_session_summaries.sh`) cover each finding, the shipped template copied but not filled in, fenced and commented text that must not count, CRLF input, `--dir`, the `--base` cases (index-only and log-only diffs included), and the framework's own log passing `--strict`. `scripts/find_sessions.sh`, the search helper agents use to consult the log, is not a checker but is tested the same way (`scripts/test_find_sessions.sh`): ranking, all-terms versus `--any`, literal matching of path fragments, `--limit`, and the empty and missing-log cases. `scripts/test_next_steps_hook.sh` covers the `Stop` hook asking for a summary only where `docs/sessions/` exists.

The framework also ships `scripts/check_drawings.sh`, which checks `docs/drawings/` against the mechanical half of `DOCUMENTATION.md`'s "Drawings" standard (ADR-0008; the plate is optional since ADR-0010): a plate is an SVG, is not the shipped template, says it is not a patent, and loads nothing from the network; the table under the key's `Key` heading lists at least three numerals and each appears on the plate; `README.md` points at `docs/drawings/`; and a repository holding CAD links a drawing set that exists, is tracked by Git, and states its revision, unless it says the dimensions are not determined or that it makes no parts. Its tests (`scripts/test_check_drawings.sh`, 15 cases) cover each finding, the shipped template copied but not filled in, namespace declarations and local references that must not count as remote loads, a numeral that is only a prefix of one on the plate, a numbered table outside the `Key` section, drawing-set links to missing files and links outside the section, the floor on detail (a sheet with an incomplete title block, a set with no parts list, a parts list headed `QUANTITY`, an outline-only sheet, ordinary sheets named `mounting-plate.svg` and `fixture.svg` still held to the title-block rule, the plate and formal figure sheets left alone by path, name, or `formal/` directory, a PDF-only set), CAD under vendored trees, GitHub Actions annotations, and the framework's own plate and the sample project's passing `--strict`.

The framework also ships `scripts/check_visual_sources.sh`, which checks `docs/visuals/` against `DOCUMENTATION.md`'s "Project Visuals" standard (ADR-0010): every visual has a Sources table, every source names a file (and text) that exists, every flowchart box has a row, every row is shown, and a page written by `scripts/project_facts.sh` is current. Its tests (`scripts/test_check_visual_sources.sh`) cover each finding and the flowchart shapes and arrows people use; `scripts/test_project_facts.sh` covers the facts themselves, including tables split by a note, placeholder rows, every form of `depends_on`, and layers whose path does not exist.

The framework also ships `scripts/check_skills.sh`, which validates every `skills/*/SKILL.md`: a front-matter block whose `name` matches its directory (tools load skills by that name, so a mismatch is a skill that never triggers), a non-empty `description`, an H1 body, and no reference to a script that does not exist under `scripts/` or `constitution/scripts/`. Its tests (`scripts/test_check_skills.sh`) prove each of those failures is caught and that an adopter's `constitution/scripts/` path satisfies a script reference.

The framework also ships `scripts/run_all_tests.sh`, its own declared "Full suite": it runs every `scripts/test_*.sh` and names each failing suite. Its tests (`scripts/test_run_all_tests.sh`) prove a failing suite fails the run, `--quiet` still replays failing output, and a directory with no suites is an error rather than a pass. `scripts/test_checker_contract.sh` is the meta-test that holds every `check_*.sh` to the contract below — `--help`, exit `2` on a bad option, `--strict` where documented, the executable bit, a paired negative-case suite, and CI annotations — so the 1.42.0 executable-bit regression and its relatives cannot ship again. `scripts/test_mcp_resources.sh`, `scripts/test_release_docs.sh`, `scripts/test_version_analyzer.sh`, and `scripts/test_bump_adopters.sh` cover the MCP server, the version references, the commit-prefix analyzer, and the fleet-bump script.

## CI Enforcement

Governance checkers are only as strong as the CI wiring around them. The framework ships CI workflow templates (installed by `scripts/bootstrap.sh` into `.github/workflows/`) for every checker above:

- `constitution-compliance.yml` — required-file presence (`check_compliance.sh`) and requirements traceability (`check_traceability.sh`).
- `constitution-version.yml` — the pinned `constitution/` submodule is current.
- `constitution-tests.yml` — runs the project's own declared test suite (`run_declared_tests.sh`) on every push and pull request. The constitution cannot know a project's language or runtime, so adopters add their own setup step before the test-run step; see the template's comments.
- `constitution-doc-freshness.yml` — the documentation decay tripwire (`check_doc_freshness.sh`) on pull requests only (it's meaningless on pushes).
- `constitution-wiki.yml` — the wiki-freshness tripwire (`check_wiki_freshness.sh`) on pull requests, a `links` job (`check_wiki_links.sh`) that checks link integrity on pull requests and pushes, and a publish-on-merge job that mirrors `wiki/` to the repository's built-in GitHub wiki so the rendered wiki never lags its reviewed source. See `docs/adr/0001-wiki-subsystem.md`.
- `constitution-secrets.yml` — the secrets sweep (`check_secrets.sh`) on every push and pull request.
- `constitution-ots.yml` — the OTS software inventory cross-check (`check_ots_inventory.sh`) on every push and pull request, plus a daily schedule.
- `constitution-env.yml` — the Environment Contract cross-check (`check_env_vars.sh`) on every push and pull request.
- `constitution-architecture.yml` — the Dependency Rule check (`check_architecture.sh`) on every push and pull request, plus a daily schedule.

Every checker sources `scripts/lib/ci_annotations.sh` and, when it runs under GitHub Actions, also prints `::warning::` / `::error::` workflow commands for its summary finding, so a warn-mode result surfaces in the pull request's Checks tab and Files-changed view instead of only in a job log. Outside Actions the helper is a no-op, so local output is unchanged.

The constitution runs the same discipline on itself: `.github/workflows/tests.yml` runs `scripts/run_declared_tests.sh --strict` (which reads `docs/TEST_PLAN.md` and runs `scripts/run_all_tests.sh`) and a `self-governance` job that runs the secrets sweep, the instruction-template and skills checkers, the wiki link checker, and the OTS inventory check against this repository in `--strict` mode on every pull request.

All follow the same rollout contract: **warn by default, `--strict` to fail.** A newly bootstrapped or newly updated repository should never go instantly red because it hasn't caught up to a new rule yet — adopters opt into `--strict` per checker, per repository, once they've confirmed it's actually compliant. There are two exceptions, where the check itself is never optional regardless of `--strict`: `run_declared_tests.sh`, once a real test command is declared, always fails on that command's failure (`--strict` only governs the "nothing declared yet" case); and `check_secrets.sh` always fails on a real secret-shaped hit (`--strict` only governs the separate `.gitignore`-coverage recommendation). `check_architecture.sh` runs the exception the other way: its structural signals never fail, with or without `--strict`, because line count is a prompt to look rather than a verdict — only its layer violations respond to `--strict`.

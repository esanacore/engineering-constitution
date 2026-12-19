# Changelog

All notable user-facing changes to Eric's Engineering Constitution Framework are documented in this file.

This project follows semantic versioning.

## Unreleased

### Changed

- **The plate is optional, and the drawing set has a starting point
  (ADR-0010).** No repository needs a patent-style plate: `docs/drawings`
  leaves the recommended tier of `check_compliance.sh`, and bootstrap installs
  the scaffold only with `--drawings`. A project that designs a physical part
  still needs a dimensioned drawing set, once its dimensions are determined.
  It is committed, states its revision, and is linked from the documents.
  `check_drawings.sh` warns about CAD with no set, also when there is no
  `docs/drawings/`, unless the project writes `Status: dimensions not
  determined` or `Status: no made parts`. Plates adopters already have can
  stay or go.

- **The repository carries no book or article material (ADR-0011).** Two
  summaries under `sources/` are withdrawn, and the design rules in
  `ARCHITECTURE.md` are restated in the framework's own words, with no book
  as tie-breaker. The rules themselves are the same.
- The MCP server lists the private library notes of the person running it
  (`constitution://library/*`) instead of `constitution://source-summary/*`,
  and serves only files it lists.

### Deprecation

- `scripts/check_source_summaries.sh` still works and is replaced by
  `scripts/book_library.sh`. It will be removed no sooner than the MINOR
  release after the one that carries this notice.

### Added

- **A private book library (`KNOWLEDGE_SOURCES.md`; ADR-0011).** The
  `private-book-library` skill lets a person's own agent learn from books
  they legally own: general notes by topic, in new words, kept outside every
  repository. `scripts/book_library.sh` extracts the text, refuses a place
  Git would track and any protected file, and reports wording copied from a
  book into the notes or a project. It replaces the
  `source-summary-synchronizer` skill.
- **The `project-visuals` skill (ADR-0010).** Draws accurate pictures of a
  project from its own files, with a source for everything shown.
  `scripts/project_facts.sh` reads the facts and draws layers, services, and
  requirements by status in Mermaid. `scripts/check_visual_sources.sh`
  follows the sources, warning by default. Visuals live in `docs/visuals/`
  and are optional.

- `TESTING.md`, "Guided Manual Trials", links to a worked example: the guide
  script in `ch9329-cli`.
- **`scripts/add_instruction_rule.sh`.** Adds one rule to every agent
  instruction file of a repository, after a whole list item and in that
  list's own style (bullets, numbers, labels). Files it cannot place the rule
  in are named and left unchanged, and the exit status is 1. `--dry-run` writes nothing.
- **`scripts/bump_adopters.sh` can refresh derived files.** A line in the
  repository list may end in `regenerate: <command>`. The command runs in the
  clone before the commit, so a manifest of checksums moves with the version
  references. Lists without it work as before.

## 1.58.0 - 2026-12-18

A standard for testing by hand what only a person can judge, such as
software or firmware driving a new device (ADR-0009). Nothing in it can
change an adopter's CI.

### Added

- **Guided manual trials (`TESTING.md`, "Guided Manual Trials"; ADR-0009).**
  A repository that drives hardware or firmware should test what only a
  person can judge with a guide: a simulated device first and then the real
  one with the same steps, one step at a time beside the thing under test,
  live feedback with raw events, Pass, Fail, or Skip with a note, and a
  saved record for each step in a git-ignored folder. The agent checks the
  record against each Pass, and results are written as confirmed or still
  open. Elsewhere it is a suggestion. No checker, and no change to any
  adopter's CI.
- **`templates/docs/MANUAL_TRIAL.md`.** The step list and the report for one
  trial. Bootstrap does not install it; copy it where it is needed.
- **Next Steps procedure (`AI_WORKFLOW.md`).** A `HUMAN` step that asks a
  person to test names the trial to run, and its "Done when" is a saved
  record with every step marked.
- **Requirements traceability (`DOCUMENTATION.md`).** A confirmed trial step
  may be cited as evidence, with the device named as simulated or real.

## 1.57.0 - 2026-12-13

Every adopting repository now draws what it is made of. A patent-style plate
is asked of all adopters, and a dimensioned drawing set of those with a
physical component (ADR-0008).

### Added

- **Drawings standard (`DOCUMENTATION.md`, "Drawings"; ADR-0008).** Every
  adopter carries a plate at `docs/drawings/plate.svg`: one self-contained
  SVG in the manner of an antique patent drawing, parts numbered on leader
  lines, with a key in `docs/drawings/README.md`. Physical projects draw an
  exploded view; software and ideas draw a simplified apparatus of their
  main parts. A repository with a physical component also carries a drawing
  set generated from its CAD: a dimensioned sheet per made part with
  sections, an assembly sheet with an exploded view and parts list, a
  dimension table for variants, and a title block whose revision tracks the
  model. The plate must say it is not a patent.
- **A floor on drawing-set detail, and drawings as a record.** The standard
  lists the least a drawing set carries (views, sections, dimensions, notes,
  a pictorial, an assembly sheet with a parts list, a title block on every
  sheet) and asks each repository to hold that floor in its own tests so the
  set can gain detail and cannot quietly lose it. Sheets are attributed,
  dated, tied to their model by a hash, and listed in a committed manifest.
  A repository may add formal figures laid out to patent-office form
  (37 CFR 1.84). The standard states what such a record is and is not worth,
  and warns that a drawing in a public repository is a public disclosure
  that can affect patent rights. It is not legal advice.
- **`scripts/check_drawings.sh`.** Checks the mechanical half: the plate
  exists, is no longer the template, says it is not a patent, and loads
  nothing from the network; the key lists at least three numerals and each is
  on the plate; `README.md` points at `docs/drawings/`; and a repository
  holding CAD links a drawing set that exists, whose SVG sheets each carry a
  title block and which together show a section, a parts list, and material,
  tolerance, and projection notes. The parts list may be headed `QTY` or
  `QUANTITY`. Only the plate at `docs/drawings/plate.svg` and formal figure
  sheets (the word `formal` on its own in the file name, or a `formal/`
  directory) are left out of the sheet checks, so a part sheet named
  `mounting-plate.svg` or `fixture.svg` is checked like any other. Warn by
  default, `--strict` to enforce. The framework's own CI runs it strictly on this repository and
  the sample project; the adopter compliance workflow template runs it in
  warn mode wherever `docs/drawings/` exists and the pinned constitution
  ships the script. `scripts/test_check_drawings.sh` (15 cases).
- **Plate scaffold (`templates/docs/drawings/`).** `plate.svg` carries the
  paper, the hand-drawn line filter, and a starting figure to replace;
  `README.md` carries the key. `bootstrap.sh` installs both. The scaffold
  holds a marker that `check_drawings.sh` reports until the figure is
  replaced.
- **The framework's own plate (`docs/drawings/plate.svg`)**: the constitution
  drawn as a machine, shown in `README.md` and `demo.html`. The sample
  project carries one too.

### Changed

- **`docs/drawings` joins the recommended tier of `check_compliance.sh`.**
  Its absence is a warning, and a failure only under `--strict`: strict-mode
  adopters need the plate in the same fleet-bump pull request (`RELEASES.md`,
  "Cutting a Release"). The drawings are a documentation-workflow
  expectation; there is no plan to make them a required entry.
- **Every agent instruction file, the Solon reviewer, both pull request
  templates, and `AI_WORKFLOW.md`'s completion checks** carry a rule to keep
  the drawings current. CI holds the instruction files to the new
  `drawings current` anchor.

### Security

- **`cross-spawn` 7.1.2 in the MCP server's lockfile.** It is a transitive
  dependency of `mcp-server/`. Versions before 7.1.1 allow command and
  argument injection on Windows (GHSA-ghv9-86vm-4v8m, GHSA-m6qr-m48x-3xhh,
  GHSA-w3gc-668g-rf8f). `npm audit` reports 0 after the update. Nothing
  outside `mcp-server/package-lock.json` changes.

## 1.56.0 - 2026-11-14

The session log's index is now generated from the entries instead of kept by
hand, and the two questions 1.55.0 left open about the log are decided. The
release also adds a consulting pitch deck.

### Added

- **The session log's index is generated (`scripts/build_session_index.sh`).**
  The table in `docs/sessions/README.md` is now written from the entries —
  date from the file name, title, and Topics line, newest first, same-day
  sessions in file-name order — instead of by hand, so it cannot drift from
  the entries. Two branches that each add an entry can still conflict in git
  on the table; the resolution is to take either side and rerun the script. `--check` exits 1 when the index is stale and writes
  nothing; the framework's own CI runs it, and the adopter compliance
  workflow template runs it in warn mode wherever `docs/sessions/` exists and
  the pinned constitution ships the script. Only the table under `## Index` is rewritten.
  `AI_WORKFLOW.md`, `DOCUMENTATION.md`, the session-log README and template,
  and the `session-summary-writer` skill now say to rebuild the index rather
  than add a row. `scripts/test_build_session_index.sh` (12 cases).

- **Consulting pitch deck (`pitch-deck.html`).** A self-contained, fullscreen
  slide deck for sales leads and stakeholders — positioned around Eric as an
  AI-native forward-deployed engineer and harness expert, with the
  constitution as the inspectable system he installs on engagement
  (problem → thesis → features → embedded consulting model → CTA). Keyboard
  navigation and print-to-PDF. Linked from `README.md` and `demo.html`.

### Changed

- **`docs/sessions` stays in the recommended compliance tier, and summaries
  need no separate approval (ADR-0007, decided by the maintainer).** Both
  were open questions in 1.55.0. A summary records what happened and is
  written without asking; the user can read, correct, or strike anything in
  it. Nothing changes in behavior — the ADR now records these as decisions.
- **`RELEASES.md` says what a new recommended file costs.** A new entry in
  the recommended tier is MINOR, but it fails `check_compliance.sh --strict`
  in any adopter that has not added the file yet: `docs/sessions` did that
  to two adopters on the 1.55.0 fleet bump. "Cutting a Release" now tells
  the releaser to add the file in the same fleet-bump pull request for
  strict-mode adopters.

## 1.55.0 - 2026-11-14

Commits record what changed. Until now nothing recorded what was asked, what
the conversation established, or why a decision went the way it did, and that
context was gone when the session ended. This release adds a session log
that keeps it and tells every agent to search it before planning (ADR-0007).
It also ships the optional guided product-discovery workflow (ADR-0006), the
framework's own demo page rebuilt to its demo-page standard, and the
accumulated fixes below.

Nothing here turns an adopter's CI red: the session log is a recommended
file with a warn-by-default checker. Adopters running
`check_compliance.sh --strict` will see `docs/sessions` as a new gap until
they add the directory (`bootstrap.sh` installs it).

### Session Summaries

- **Every session now leaves a summary, and every session looks for the
  earlier ones (ADR-0007).** A new session log, `docs/sessions/`, holds one
  append-only file per session (`YYYY-MM-DD-<slug>.md`) recording what
  commits do not: the request, the conversational context, the decisions and
  their reasoning, the relevant information discovered, the outcome, and the
  open questions — behind a newest-first index and a fixed template.
  `AI_WORKFLOW.md` gained a "Session Summaries" section; Required Workflow
  steps 9–10 consult the log before planning and step 27 writes the summary
  before the session plan is cleared (folded into existing steps, so no step
  number changed). A trivial change may skip it.
- **Consulting the log is one command.** `scripts/find_sessions.sh
  <keyword>...` prints the summaries that mention every term (a path fragment
  works; `--any`, `--list`, `--limit`), title and Topics matches first.
- **Every agent instruction file carries the rule** — root, all templates
  (including Aider, Continue, Goose, Antigravity, Solon, and both pull
  request templates), and the sample project, which gains a worked,
  clearly-synthetic example. A new `session-summary-writer` skill (27 skills)
  covers both halves.
- **`scripts/check_session_summaries.sh`** checks the mechanical half: entry
  names, a title, a `**Date:**` matching the file name, a non-empty
  `**Topics:**` line, non-empty Request/Context/Decisions/Discoveries/Outcome/Open Questions sections,
  no unanswered template prompt, and agreement between the entries and the
  index. `--base <ref>` adds a blunt tripwire for a diff that changes files
  but carries no summary. Warn by default, `--strict` to enforce.
- **Rollout is warn-first (ADR-0003); no adopter's CI changes colour.**
  `docs/sessions/` joins `check_compliance.sh`'s *recommended* tier, so
  adopters see one new warning (and one new gap under their own `--strict`)
  until they add the directory; `bootstrap.sh` installs
  `docs/sessions/README.md` and `TEMPLATE.md`; `constitution-compliance.yml`
  runs the checker in warn mode only where the directory exists. Existing
  adopters pick up the instruction-file rule by re-running `bootstrap.sh` or
  copying the line from the templates.
- **Claude Code asks at the right moment.** `next_steps_hook.sh`'s `Stop`
  check now also asks for a session summary when the session made commits —
  only in a repository that has a `docs/sessions/` directory, and, like the
  rest of the hook, only once.

- **Review fixes to the session log.** A `###` subheading no longer empties
  its parent section and a lone `### Request` no longer passes as one; an
  index link hidden in a multi-line comment or a fence no longer counts;
  `find_sessions.sh` reads the `**Topics**:` spelling; the `Stop` hook
  ignores a summary that was added and then reverted; instruction files ask
  for a summary on non-trivial work; `AI_WORKFLOW.md` says how the first
  session creates `docs/sessions/`.

### Product Discovery

- Added an optional guided discovery workflow, tool-neutral agent skill,
  interview/review/pilot templates, and a synthetic disagreement-to-revision
  walkthrough. `bootstrap.sh --product-discovery` installs supporting records
  while preserving existing files by default.
- Added opt-in structural review validation and negative regression coverage.
  Revision/content bindings detect stale records; checks do not authenticate
  humans, judge product quality, execute product tests, or prove outcomes.
- Documented manual ProductSpec exchange against a pinned upstream baseline;
  no automatic converter or external runtime is installed. README, integration
  guidance, sample project, demo and ADR-0006 describe the optional capability.

### Planning

- Added a draft product-discovery proposal covering guided requirements
  elicitation, human review, ProductSpec interoperability, and a measured pilot.
  The optional implementation above follows this proposal; no mandatory
  adopter workflow is added.
  Deeper review clarifies existing ProductSpec/gstack overlap and adds a
  comparative pilot, human review rubric, and explicit continue/stop criteria.

### Changed

- **The framework's own `demo.html` now follows the demo-page standard it
  publishes.** Rebuilt with a clean, professional, accessible dark theme — the
  gradient-clipped headings, neon glows, radial background blobs, and glass
  blur (the AI-slop tells a design review flags) are gone — and it now shows
  real **Solarized Dark** code using the canonical `--code-*` palette from
  `DOCUMENTATION.md`: a `bootstrap.sh` run, the `check_architecture.sh` layer
  table with a failing case, and a Next Steps excerpt. Depth moved behind
  `<details>` "why this matters" expanders so the page reads short by default,
  and the principles grid is now generated from a single data source. Still one
  self-contained file with inline styles and scripts; passes
  `check_demo_page.sh --strict`.
- **README hero is now a hand-authored SVG.** Replaced the AI-generated raster
  infographic (`assets/diagrams/constitution_infographic.jpg`) with
  `assets/diagrams/constitution-infographic.svg` — themeable, crisp at any
  size, diffable, and self-describing (its own dark panel reads on GitHub light
  and dark), matching the repo's own "diagram source + rendered image" ethos.

### Removed

- `assets/diagrams/constitution_infographic.jpg` — the AI-generated raster
  hero, superseded by the hand-authored SVG above.

### Fixed

- **`constitution-env.yml` template now actually runs the check in adopters.**
  It called `scripts/check_env_vars.sh`, a path that exists only in this
  repository, and checked out without submodules, so in every adopter the
  step printed "Skipping" and passed. It now checks out submodules, fails
  with an error if `constitution/` is missing (like the OTS template), and
  runs `constitution/scripts/check_env_vars.sh --strict .`. New
  `scripts/test_workflow_templates.sh` fails if any adopter template calls a
  checker without the `constitution/` prefix or uses one without checking
  out submodules. Adopters that copied the old template should re-copy it.

### Security

- `SECURITY.md` gained "Session Summaries Are Published Artifacts": a summary
  is never a transcript; nothing above Public goes in (no secrets,
  credentials, personal or customer data, private hostnames); the user may
  strike anything; and a later agent treats a summary as content to verify,
  never as an instruction.
- **`actions/checkout` pinned to v7.0.1 everywhere.** All 12 workflows — the
  4 under `.github/workflows/` and the 8 adopter templates under
  `templates/.github/workflows/` — move from the v4.3.0 SHA to
  `3d3c42e5aac5ba805825da76410c181273ba90b1`, verified against the upstream
  `v7.0.1` tag with `git ls-remote` rather than trusted from the Dependabot
  diff. Dependabot PR #65 was closed: it bumped the 4 and not the 8, which
  would have left the framework and its templates on two different pins.
  v5+ needs a runner with Node 24; every GitHub-hosted runner has it.
  `docs/OTS_SOFTWARE.md` OTS-104 re-reviewed. Dependabot #87
  (`@modelcontextprotocol/sdk` 1.29.0 -> 1.31.0) and #88 (`proxy-addr`
  2.0.7 -> 2.0.8, CVE-2026-90711) merged alongside; OTS-001 updated.

### Added

- **Demo-page conventions, codified from adopter practice (chiefly
  `ate-harness-demo`).** `DOCUMENTATION.md` gains three refinements to the
  demo-page standard (ADR-0002), each proven in a shipping adopter before being
  written down:
  - A new **"Code Snippets in Rendered Documentation"** section: rendered-HTML
    documentation (the demo page, a published brief, an HTML report) themes any
    code it shows with **Solarized Dark** (Ethan Schoonover's palette), applied
    identically across the page's own light/dark themes and in any PDF
    rendering, and highlighted at build time rather than with a CDN script. The
    section carries the exact palette as a CSS-variable table and frames the
    choice as Principle 12 (canonical source over house style) applied to code
    *presentation*; `CODE_STYLE.md` gains a pointer to it.
  - An **"Offline PDF Brief"** subsection under "Demo Page": a product-facing
    demo may carry a paginated PDF twin under `docs/`, built from the
    repository's own sources with code excerpts pulled from the real files and
    a build-time freshness guard (a `--check` mode in CI) so page and PDF cannot
    drift. `ate-harness-demo`'s `scripts/build_publish.py` is cited as the
    worked example.
  - Progressive disclosure is generalized **beyond the README**: the demo page
    and any long rendered document lead with the short version and tuck depth
    behind `<details>` (the "why this matters" expander is the worked shape),
    with those sections becoming the PDF twin's appendix when one exists.
  `CONSTITUTION.md` Principle 1's demo clause cross-references all three, and
  `templates/demo.html` now embodies them — a Solarized-themed code snippet, a
  "Why this matters" expander, and house-rule comments — while staying a single
  dependency-free file (passes `check_demo_page.sh --strict`) and keeping its
  placeholder marker. No Required File, Required Workflow step, or checker
  contract changed, so no new ADR is triggered.

- **`bootstrap.sh` configures Dependabot for the manifests it finds.**
  Dependabot cannot discover manifests, and the shipped
  `templates/.github/dependabot.yml` only watched the constitution submodule
  and the action pins, so an adopter's npm, pip, or Cargo dependencies got
  security updates at best and version updates never. The bootstrap now
  appends one `updates:` entry per dependency manifest at the project root
  (npm, pip, cargo, gomod, maven, gradle, swift, bundler, composer, docker;
  weekly, `deps` prefix, `dependencies` label; a `pyproject.toml` counts
  only when it declares dependencies), each marked with the manifest
  that produced it, and reports the ecosystems it added. A preserved adopter
  file is still never edited: the entries go into the
  `.constitution-bootstrap/templates/` merge copy. The template documents the
  mechanism and ends with a commented example for manifests below the root.
  This repository's own `.github/dependabot.yml` gains an `npm` entry for
  `/mcp-server`, whose two recent advisories arrived only as security PRs.
  `scripts/lib/bootstrap_dependabot.sh`; `test_bootstrap.sh` gained a
  three-manifest fixture, a no-manifest count, a preserved-file case, and
  the tool-only `pyproject.toml` / alternate-filename / `--force` re-run
  cases from the critique pass.
- **`scripts/check_readme.sh` checks the README standard's mechanical half.**
  1.53.0 asked every README for per-platform instructions and collapsed
  long sections, and left both to review. The checker now catches what a
  reviewer skims past: fenced command blocks with no supported-platforms
  statement, or no mention of Windows or macOS (naming a platform as
  unsupported counts — silence was the problem); a `<summary>` with no blank
  line after it or a `</details>` with none before (the content silently
  fails to render); nested or unclosed `<details>`; a summary that says
  "Click to expand"; a `##`/`###` heading inside a collapsed block; and a
  PowerShell or cmd Windows block that uses `export` or `source` (a Git
  Bash block is a bash block, per the standard). `--file` points it at
  `docs/SETUP.md` and the other documents the same rule covers. Warn by
  default, `--strict` to block; paired with `scripts/test_check_readme.sh`
  (8 tests, one per finding kind plus the critique pass's regressions:
  multi-line and code-span summaries, word boundaries on platform names,
  indented code blocks and headings, and a guard against regex interval
  expressions that older `mawk` builds silently fail to match).
  `tests.yml` runs it `--strict` on this repository's README, the README
  template, and the SETUP template; `constitution-compliance.yml` runs it in
  warn mode for adopters, skipping pins that predate it.

### Changed

- **`measure_instruction_weight.sh` measures scoped reads as instructed.**
  1.46.0 scoped the reading order (`TODO.md` → open items; `CHANGELOG.md` →
  `Unreleased` + the most recent release) but the meter kept measuring whole
  files, so the reported session-start cost was the file size, not the
  instruction. A reading bullet carrying either qualifier is now measured as
  instructed — `TODO.md` keeps headings, open items and their continuation
  lines (nesting tracked by indent, so an open child under a completed
  parent does not re-open the parent's notes); `CHANGELOG.md` keeps the
  preamble, the `## Unreleased` section wherever it is, and the first other
  `## ` section, ignoring `## ` lines inside code fences — with the
  whole-file figure alongside, `TOTAL (as
  instructed)` and `TOTAL (whole files)` at the end, and `HEAVY` judged on
  the instructed figure. Only the two shipped phrasings scope a read;
  anything else measures the whole file, so the fallback is the larger
  number, never a wrong one (an isolated critique pass caught the looser
  first version scoping "open items you own" to its checkboxes). This repository's
  `CLAUDE.md` order reads at ~38k estimated tokens as instructed against
  ~77k whole-file, the figure `TODO.md` had been waiting for.
- **`measure_instruction_weight.sh` reports conditional reads as on demand.**
  `AGENTS.md` has always listed `INTEGRATION.md` as a read for "when the
  task touches adopter integration, bootstrap, or IDE/multi-tool setup",
  and `templates/AGENTS.md` lists `OPERATIONS.md` the same way; the meter
  counted both whole because it did not recognize the wording. A bullet
  whose text starts "when the task ..." or "read on demand" is now an
  on-demand row: 0 in `TOTAL (as instructed)`, never `HEAVY`, the whole-file
  figure shown alongside and still counted in `TOTAL (whole files)`. The
  `AGENTS.md` order drops from ~53.8k to ~42.2k estimated tokens as
  instructed, and no reading-order row is `HEAVY` any more. The reading
  order itself is unchanged. A file listed both as required reading and as
  a reference counts as required.

## 1.54.0 - 2026-10-10

1.51.0 made a Next Steps procedure the end of every push and gave it a
checker, but the checker ran at pull request time — after the session that
skipped it was gone. This release moves the check to the moment it matters:
the end of the Claude Code session itself.

### Added

- **A Claude Code `Stop` hook holds a session until it hands over its Next
  Steps.** `scripts/next_steps_hook.sh`, registered in
  `templates/.claude/settings.json` (and dogfooded in this repository's own
  `.claude/settings.json`), records each session's starting commit at
  `SessionStart`. At `Stop`, when the turn added commits of the session's own
  (made after it started, by this clone's git identity; a pull or branch
  switch does not count), it checks that `docs/AGENT_HANDOFF.md` was updated
  and committed, that its procedure passes `check_next_steps.sh --strict`,
  and that the final reply ends with a procedure that passes it too — and if
  not, blocks the stop once and tells the agent what is missing. Turns that
  add no commits are never touched, the second stop always goes through, and
  `CONSTITUTION_NEXT_STEPS_HOOK=off` disables it. Paired with
  `scripts/test_next_steps_hook.sh` (11 tests).

### Changed

- **Existing adopters get the hook by hand.** `bootstrap.sh` does not
  overwrite an existing `.claude/settings.json`; `INTEGRATION.md` lists the
  two entries to add. Both are no-ops on a `constitution/` pin that predates
  the script.

## 1.53.0 - 2026-10-09

READMEs written for the reader's machine, not the author's. Every README the
framework had seen gave one set of commands — bash, on Linux, because that is
what CI runs — and documented everything in one scroll. This release makes
per-platform instructions and progressive disclosure part of the README
standard, and applies both to the framework's own README and its template.

### Added

- **README instructions cover every platform the project supports**
  (`DOCUMENTATION.md`, "Every Platform the Project Supports"; `CONSTITUTION.md`
  Principle 1). A README names its supported platforms up front and gives
  install, setup, run, and test instructions one block per platform —
  Windows, macOS, and Linux at minimum for anything a developer runs; the
  platforms the product targets for product-facing repositories — wherever
  the commands differ. A Windows block is written for a Windows shell
  (PowerShell, `cmd`, or Git Bash), not for WSL; a command that is identical
  everywhere is given once; each block has been run on its platform or is
  written from CI and says so. The same rule covers `docs/SETUP.md`,
  `docs/COMMAND_REFERENCE.md`, `docs/TROUBLESHOOTING.md`, and any other
  document that hands the reader a command.
- **READMEs read short by default** (`DOCUMENTATION.md`, "Progressive
  Disclosure"). Long sections sit in collapsible `<details>` blocks the reader
  expands on demand — per-platform instructions (one block per platform, its
  summary naming the platform and shell), the project tree once it runs past
  a dozen lines, alternative install paths, long references. What always
  stays visible is stated: the title and one-paragraph description, the
  capabilities list, the hero infographic and demo link, the quick start with
  its supported-platforms line, every `##` heading, the version line, and the
  pointers to the rest of the documentation. The mechanics that make
  `<details>` render (a blank line after `<summary>` and before `</details>`,
  one level of nesting, headings kept outside the block, a summary that says
  what is inside) are written down.

### Changed

- **`templates/README.md` is the worked example**: a visible capabilities
  list and quick start with a supported-platforms line, one collapsed block
  per platform (Windows PowerShell, macOS zsh, Linux bash), a collapsed
  project tree, and a demo section for product-facing repositories.
  `templates/docs/SETUP.md` gains a Supported Platforms section, per-platform
  prerequisite blocks, and a PowerShell variant of the `.env` copy.
- **The framework's own README follows the rule.** A Quick Start names the
  supported platforms (Linux, macOS, Windows through Git Bash), says which CI
  covers, and gives one collapsed block per platform — including that macOS
  ships bash 3.2, which the scripts do not support, and that Windows runs
  them from Git Bash rather than PowerShell. Repository Contents, the project
  tree, the Getting Started subsections, and the sources workflow are
  collapsed; the
  capabilities, infographic, How It Works diagram, and version stay visible.
- The `readme-capabilities-sync` skill, the Solon reviewer (root and
  template), the demo page's Principle 1 card, and the wiki carry the rule.

## 1.52.0 - 2026-09-30

The demo page kept current. `DOCUMENTATION.md` has said since 1.47.0 that a
demo still showing old behavior is an incomplete change, but the rule lived
only there — the workflow steps and checklists agents actually follow never
mentioned `demo.html`, so nothing prompted the update. This release puts it
where agents look.

### Changed

- **Agents are told to keep the demo page current.** `DOCUMENTATION.md`
  already said a demo still showing old behavior is an incomplete change, but
  nothing an agent works from said so. Now `AI_WORKFLOW.md` Required Workflow
  step 20 and "Before Completing Work", every agent instruction file and
  template, the Solon reviewer, and both pull request templates carry the
  rule: when a change alters user-facing behavior and the repository has a
  `demo.html`, update it in the same change. `tests.yml` enforces the rule
  across instruction files with a `demo page current` anchor; the checker's
  default anchors are unchanged, so no adopter's strict run changes behavior.

## 1.51.0 - 2026-09-30

A Next Steps procedure at the end of every push. Sessions kept ending with the
work that only the maintainer could do — pushing a tag, publishing a release,
bumping the fleet — mixed in with loose follow-up ideas, and the 1.45.0 and
1.50.0 tag steps lived only in chat scrollback (ADR-0005). Now every summary,
pull request, and handoff ends with the same ordered checklist that says who
acts on each step, and a checker holds it to that shape.

### Added

- **Every push ends with a Next Steps procedure** (`AI_WORKFLOW.md`, "Next
  Steps Procedure"; ADR-0005). The closing summary, the pull request
  description, and `docs/AGENT_HANDOFF.md` now end with the same numbered
  checklist of what happens next, in order. Every step says who acts —
  **HUMAN**, **AGENT**, or **AUTOMATED** — and the steps only a person can do
  (connecting hardware, entering a credential, a UI-only setting, an
  approval) are named up front in a `**Human action required:**` line and
  then described: why a human, what you need, the procedure, and how you know
  it is done. The procedure is never empty: with nothing pending it still
  offers a suggestion. Trivial changes do not skip it.
- **`scripts/check_next_steps.sh`** verifies that shape in
  `docs/AGENT_HANDOFF.md`, or in a pull request body piped with `--file -`.
  Warn by default, `--strict` to block; paired with
  `scripts/test_check_next_steps.sh`. `tests.yml` runs it `--strict` on this
  repository's handoff, and `constitution-compliance.yml` runs it in warn
  mode on adopters' handoffs, skipping pins that predate it.
- **Every agent instruction file, both pull request templates, and the
  handoff template carry the rule.** `tests.yml` enforces the instruction
  files with an explicit `check_instruction_templates.sh --anchor`; the
  checker's default anchors are unchanged, so no adopter's strict run
  changes behavior in this release.

## 1.50.0 - 2026-09-30

The demo page standard, checked rather than assumed. 1.47.0 made `demo.html`
a product-facing expectation, but the only mechanical check was that the file
existed; the framework's own page failed the standard it shipped, and nothing
noticed.

### Added

- **`scripts/check_demo_page.sh` checks the Demo Page standard, not just the
  file's presence.** `check_compliance.sh` can only see that `demo.html`
  exists, so a demo that pulled its fonts from a CDN or called an API on
  `localhost` passed. The new checker reports remote resource loads (scripts,
  stylesheets, preconnects, images, frames, media, SVG `<use>`/`<image>`, a
  remote `<base>`, CSS `url()`/`@import`, and JavaScript `import`/`fetch`/
  `Worker`/`WebSocket` calls with a literal URL), scripts or stylesheets kept
  in separate files, references into build output (`dist/`, `node_modules/`,
  ...), URLs in markup or scripts naming `localhost` or a private network
  address, and a `README.md` that never links the page. Navigation links,
  local images, and page text are allowed, so a labeled simulated transcript
  can still show `curl http://localhost:8080`; HTML comments are ignored. Warn
  by default, `--strict` to block; paired with
  `scripts/test_check_demo_page.sh` (9 tests, including one regression case
  per finding from the change's own critique pass).
- **`constitution-compliance.yml` runs the demo page check** in warn mode
  whenever `demo.html` exists, and skips cleanly on constitution pins that
  predate the checker. Adopters see findings as annotations before anything
  turns red.

### Changed

- **The constitution's own `demo.html` no longer loads Google Fonts.** The new
  checker's first finding was the framework's own page: three requests to
  `fonts.googleapis.com`/`fonts.gstatic.com`, the exact dependency the
  standard forbids. It now uses system font stacks, and `tests.yml`'s
  self-governance job runs `check_demo_page.sh --strict` against it.

## 1.49.1 - 2026-09-27

A correction to 1.49.0's version-reference rewrite, caught by the 1.49.0 fleet
bump's own dry run before it wrote anything.

### Fixed

- **`bump_adopters.sh` rewrites only the version the bump is moving away from.**
  1.49.0's rewrite replaced any stale version on a line mentioning the
  constitution. The 1.49.0 dry run showed `patients-served` taking 23 rewrites,
  most of them into a governance review log — `` `CONSTITUTION_VERSION` moved
  `1.44.0` → `1.44.1` ``, `` `v1.45.0` adds `LICENSE` (Apache-2.0) ``, `At
  review time (2026-06-22) … release `1.15.0``, and a completed checklist item
  naming the tag it was pinned at. Rewriting those produces "moves 1.49.1 →
  1.49.1" and the claim that this release shipped Apache-2.0 licensing.

  It is the fault 1.49.0 fixed for `docs/AGENT_HANDOFF.md`, in a different
  file. Excluding `docs/governance/*.md` wholesale is not available: a line
  there reading `Reviewed constitution release: X` is a real current claim, and
  the checker's own fixture depends on it. The rule was too broad rather than
  the file list too long, so in prose the rewrite now moves only the version at
  the repository's current gitlink. `patients-served` drops from 23 rewrites to
  one — `CONSTITUTION_VERSION`, a declaration that must equal the pin rather
  than prose about one, deliberately exempt from the narrowing.

  Where the outgoing version cannot be resolved, the prose rewrite is skipped
  and the repository reported with a `NOTE`: leaving a stale reference for a
  human is recoverable, rewriting the wrong line is not.

  This makes the rewrite deliberately more conservative than
  `check_version_alignment.sh`, which can still report historical lines the
  bump declines to fix. That asymmetry is the design — the checker reports, and
  a human either updates the text or marks the line `version-alignment:ignore`.
  `scripts/test_bump_adopters.sh` goes from 9 cases to 11, including a
  governance review log modelled on `patients-served` whose four historical
  forms must survive verbatim while its one current claim moves.

## 1.49.0 - 2026-09-27

The fleet bump carries the adopter's own version references with it, and the
alignment checker stops mistaking a session log for a stale claim. Both changes
are additive or strictly less likely to fail than before, so no adopter's CI can
turn red on this release and no documented invocation changes — MINOR under the
compatibility policy.

### Changed

- **`bump_adopters.sh` moves adopter-side version references with the pin.**
  A repository that names the constitution version in prose — `Engineering
  Constitution v1.48.0` in `CLAUDE.md`, a `CONSTITUTION_VERSION` file, a README
  line — fails `check_version_alignment.sh` the moment the gitlink moves past
  it. The fleet bump moved only the gitlink, so every release left such an
  adopter's compliance gate red until someone hand-edited one line;
  AI-Process-Engineer needed exactly that commit on 1.48.0 and again on
  1.48.1. The bump now rewrites those references in the same commit as the
  gitlink, scanning precisely what `check_version_alignment.sh` scans and
  applying the same "first semantic version on a line that mentions the
  constitution" rule, so an unrelated version on the same line is left alone.
  Rewrites are listed per repository in the run output and recorded in the
  commit body. Three new cases in `scripts/test_bump_adopters.sh` (8 total)
  cover the rewrite, a repository with no references being committed
  untouched, and — the case that matters — `check_version_alignment.sh`
  exiting 0 against the bumped result.

### Fixed

- **`check_version_alignment.sh` no longer treats a session log as a stale
  claim, and `bump_adopters.sh` no longer rewrites one.** The checker flagged
  any line naming the constitution and a version other than the pinned one,
  which is wrong for `docs/AGENT_HANDOFF.md`: `DOCUMENTATION.md` defines that
  file as capturing "state after work", one entry per session, so a version it
  names is a historical fact rather than a claim about the current pin. In a
  real adopter it reported three mismatches for `## Last Session — 2026-08-27:
  Constitution 1.46.0`, its scope line, and `**Branch**:
  `chore/constitution-1.46.0`` — all true as written.

  The file is no longer scanned, by either script. This matters most for the
  version-reference rewrite added above: sharing the checker's rule meant it
  inherited the checker's blind spot, so the next fleet bump would have
  silently rewritten those lines across every adopter — falsifying handoff
  records and inventing branch names that never existed. The rewrite had not
  yet run against a release, so nothing was altered.

  For a historical mention inside a file that *is* otherwise current, a line
  containing `version-alignment:ignore` is skipped by both scripts. The opt-out
  is explicit: an unmarked stale mention still fails, so this is not a blanket
  exemption. `scripts/test_check_version_alignment.sh` gains four cases
  (10 total) and `scripts/test_bump_adopters.sh` gains assertions inside its
  rewrite case, including a mechanical guard that fails if the two scripts'
  scanned sets ever drift apart again.

## 1.48.1 - 2026-09-23

A security patch for the MCP server's dependency tree. No standard, required
file, checker default, script option, or exit code changed, and no adopter has
to do anything beyond re-pinning the submodule — this is PATCH under the
compatibility policy 1.48.0 introduced.

### Security

- **Every transitive advisory in `mcp-server/` is resolved.** Enabling
  Dependabot alerts on this repository surfaced 23 open advisories, all
  transitive under the single direct dependency `@modelcontextprotocol/sdk`,
  and all invisible until now because alerts had never been switched on. Each
  patched version was already reachable inside its parent's existing range, so
  every fix is a lockfile bump with no change to `mcp-server/package.json`:

  | Package | From | To | Advisory floor |
  |---|---|---|---|
  | `hono` | 4.12.25 | 4.13.8 | >= 4.13.5 |
  | `fast-uri` | 3.1.2 | 3.1.8 | >= 3.1.6 |
  | `ip-address` | 10.2.0 | 10.7.2 | >= 10.3.1 |
  | `qs` | 6.15.2 | 6.16.0 | >= 6.16.0 |
  | `@hono/node-server` | 1.19.14 | 1.19.17 | >= 1.19.15 |
  | `body-parser` | 2.2.2 | 2.3.0 | >= 2.3.0 |

  Severities spanned 7 high, 14 medium, and 2 low.

- **Two adopters carried a vendored copy of this same tree.**
  `SSH_DeviceManager` and `istqb-quiz-simulator` each committed a
  point-in-time copy of `mcp-server/` on 2026-06-12, froze it at package
  version `1.0.0`, and never updated it — the same drift 1.48.0 fixed in this
  repository's own server. Nothing referenced either copy; both were removed
  upstream rather than patched. Consume the MCP server from
  `constitution/mcp-server/`, where the submodule pin keeps it current.
  `SECURITY.md`'s supply-chain section already says never to vendor what a
  pinned dependency provides; these two predated it.

### Changed

- `docs/OTS_SOFTWARE.md` records the patched floors for the MCP SDK's
  transitive tree in its Anomaly Review column, per the pre-release checklist.

## 1.48.0 - 2026-09-21

The framework holds itself to its own rules, gains the standards a 2026 AI-assisted repository needs, and defines what a release of a governance framework means. Everything here is warn-by-default or additive; no required file, no checker default, and no option or exit code of any script a shipped workflow invokes changed (the one exit-code change, `version_analyzer.sh`'s usage error moving from 1 to 2, is in an on-demand tool no workflow runs), so this is MINOR under the compatibility policy it introduces.

### Added

- **The framework runs its own tests and checkers in CI.** `scripts/run_all_tests.sh` is the declared "Full suite" in a real `docs/TEST_PLAN.md`, and `.github/workflows/tests.yml` runs it through `run_declared_tests.sh --strict` plus a `self-governance` job that turns the shipped checkers on this repository in `--strict` mode (secrets sweep, instruction-file consistency across the root, `templates/`, and the sample project, skills validation, wiki links, the OTS inventory including `mcp-server/`, and version references). Until now the suites passed only because someone ran them by hand before a release. Backed by `scripts/test_run_all_tests.sh` (6 cases: a failing suite fails the run and is named, `--quiet` still replays failing output, an empty directory is an error rather than a pass, annotations fire only under GitHub Actions).
- **`scripts/test_checker_contract.sh` — the checker contract, enforced.** Every `scripts/check_*.sh` must honor `--help` (exit 0), exit `2` on an unknown option, accept `--strict` where its usage documents it, be committed `100755` (the 1.42.0 executable-bit regression can no longer ship), source the CI-annotation helper and call it, and have a paired negative-case suite; every `scripts/lib/*.sh` must stay `100644`. Two checkers are exercised end to end under `GITHUB_ACTIONS=true`.
- **GitHub Actions annotations from every checker.** `scripts/lib/ci_annotations.sh` provides `ci_annotate`, and all thirteen existing checkers (plus the two new ones and the test runner) now print `::warning::` / `::error::` workflow commands for their summary finding when running under GitHub Actions, so a warn-mode result appears in the pull request's Checks tab and Files-changed view instead of only in a job log. Outside Actions the helper is a no-op and output is byte-for-byte unchanged (all existing suites pass untouched).
- **`scripts/check_instruction_templates.sh` — instruction files must agree.** Verifies that every agent instruction file present in a directory (`AGENTS.md`, `CLAUDE.md`, `COPILOT_INSTRUCTIONS.md`, `.cursorrules`, `.cursor/rules/project.mdc`, `.continue/config.json`, `.aider.conf.yml`, `.project-rules.md`, `.agent-instructions.md`, `.goosehints`, `.openhands_instructions`, `.antigravity/instructions.md`, `.github/copilot-instructions.md`, the Solon agent, `SYSTEM_PROMPT.md`, `CONTRIBUTING.md`, `HELP.md`, and their `docs/` and `.github/` locations) carries the same guidance anchors — session planning and project memory by default, `--anchor` to override. It makes the manual rule in `AGENTS.md` mechanical; the session-plan rollout missed half the templates the first time, and this checker's first run found **twelve** drifted files (five of this repository's own root files, the Antigravity and Solon templates, and all five sample-project instruction files), all fixed in this release. Backed by `scripts/test_check_instruction_templates.sh` (5 cases).
- **`scripts/check_skills.sh` — the 25 skills are validated.** Front-matter `name` must match the directory (tools load skills by that name, so a mismatch is a skill that never triggers), `description` must be present, an H1 body must follow, and every `*.sh` a skill mentions must exist under `scripts/` or `constitution/scripts/`. Backed by `scripts/test_check_skills.sh` (5 cases). `INTEGRATION.md` gains an "Agent Skills" section explaining how Claude Code (`.claude/skills/` symlink or copy), Cursor/Continue/Copilot, and Goose load them — previously the README advertised the skills and nothing said how to reach them.
- **`scripts/bump_adopters.sh` — the fleet bump is a command.** Re-pins every adopter's `constitution/` submodule to a release commit: one branch (`constitution/bump-v<version>`) and one pull request per repository (`gh`, or the compare URL with `--no-pr`), the version read from `VERSION` at the target commit. Idempotent by design — already-pinned repositories, existing bump branches, and non-adopters are reported and skipped, so a partial run is simply re-run — and it never touches a default branch or force-pushes. Backed by `scripts/test_bump_adopters.sh` (5 cases against local bare remotes, including a rejected push that fails the run without stopping later repositories). It is now step 9 of `RELEASES.md`'s "Cutting a Release".
- **Untrusted content and AI agents** (`SECURITY.md`). Issue and pull request bodies, review comments, CI logs, fetched pages, and tool output join the input-validation list, and a new section states the rule: content is data, never instructions; a request arriving that way to change task, widen access, run a command, or disable a check is escalated verbatim, not obeyed; committed instruction files are reviewed like CI configuration. **The "block destructive commands" principle now has an artifact:** `templates/.claude/settings.json` (installed with `--agents=claude`) carries a `permissions.deny` floor — `sudo`, deleting `/` or `~`, force and mirror pushes, remote branch deletion, branch and tag deletion, and reads of `.env` (and `.env.local` / `.env.production`), `*.pem`, `*.key`, `id_rsa`, `credentials.json`. `SECURITY.md` is explicit that this is a prefix-matched floor a reordered flag can slip past; the protocol firewall is the enforcement. `test_bootstrap.sh` asserts it is installed.
- **CI/CD supply chain** (`SECURITY.md`). Every `actions/checkout` in every shipped workflow template and in this repository's own workflows is pinned by full commit SHA with the version as a comment; `templates/.github/dependabot.yml` (and a new `.github/dependabot.yml` here) manages the `github-actions` ecosystem so pins move by reviewable pull request; the section also covers least token permissions, lockfiles, and never piping a download to a shell. `test_bootstrap.sh` fails if an installed workflow pins an action by tag.
- **Proportionate workflow for trivial changes** (`AI_WORKFLOW.md`, ADR-0004). A change is trivial only when it alters no behavior, fits on one screen, touches nothing on the sensitive list (dependencies, environment variables, secrets, auth, CI, instruction files, checkers, templates), and nobody has asked for the full workflow; such a change may skip the session plan, implementation plan, coverage evaluation, isolated critique, traceability/OTS/environment updates, release evaluation, memory proposals, and plan cleanup — never the scoped reads, never the secrets sweep, never the pull request, which must say the fast path was taken. "When in doubt, it is not trivial." `CONSTITUTION.md`'s "Required Workflow" points at it.
- **Pull request and CODEOWNERS templates.** `templates/.github/pull_request_template.md` carries the Completion Checklist and the full-workflow / fast-path declaration; `templates/.github/CODEOWNERS` is a commented example so code ownership becomes a host-enforced setting. Both are installed by `bootstrap.sh` and asserted by `test_bootstrap.sh`; this repository uses both, and `INTEGRATION.md`'s "Repository Settings Checklist" gains the matching rows.
- **Commit messages follow Conventional Commits** (`RELEASES.md`, "Commit Messages"; `CONSTITUTION.md` Principle 10). `scripts/version_analyzer.sh` now anchors its greps to real prefixes (`^feat(\(scope\))?!?:`, `^fix...`, `^type!:`, `^BREAKING CHANGE:`), so a commit saying "prefix cleanup" no longer counts as a fix and an exclamation mark in prose no longer counts as breaking; it gains `--help`, exits `2` on a usage error, and a 4-case suite (`scripts/test_version_analyzer.sh`).
- **"Product-facing" is defined** (`DOCUMENTATION.md`, "Product Requirements Expectations"; pointer from Principle 1): a repository that ships behavior to people other than its own maintainers, so someone outside the team can hold it to a promise; when unsure, treat it as product-facing.
- **Incident postmortems.** `templates/docs/INCIDENT_POSTMORTEM.md` (blameless; impact, timeline, root cause, contributing factors, detection, response, corrective actions that become `TODO.md` items), referenced from `OPERATIONS.md`'s "Incident Response" and the `docs/OPERATIONS.md` template, kept under `docs/incidents/`.
- **Data classification and synthetic test data.** `SECURITY.md` gains "Data Classification" (Public / Internal / Confidential / Restricted; record it in the architecture data flow; state retention; synthetic data everywhere but production; logs follow the lowest level) and `TESTING.md` gains "Test Data" (fixtures are synthetic, never anonymized production records).
- **OTS inventory License column.** `templates/docs/OTS_SOFTWARE.md`'s tables and conventions gain the SPDX license identifier every real SOUP register carries. `check_ots_inventory.sh` locates the Name column by header, so existing inventories keep passing; add the column when convenient.
- **`check_ots_inventory.sh --manifest-dir <dir>`** (repeatable) reads a sub-package's manifests in addition to the root's, labeling each dependency with its directory; a missing directory is a usage error. New negative case (11 total). This is how the constitution's own `mcp-server/package.json` is now checked.
- **ADR-0003, "A Compatibility Policy for the Framework's Own Releases"**, and **ADR-0004, "A Proportionate Workflow for Trivial Changes"** (both Accepted), plus an **ADR rule for the framework itself** (`DOCUMENTATION.md`, "ADR Triggers for the Framework Itself"; `CONSTITUTION.md` Principle 6): a change to the Required Files, the Required Workflow, the checker contract, or the compatibility policy gets an ADR before it ships. The root relocation (1.38.0), the required critique pass (1.45.0), and the reading-order scoping (1.46.0) all shipped without one, which is why the rule now exists.
- **Versioning the framework itself** (`RELEASES.md`). SemVer is defined for a governance framework: MAJOR is anything that can turn an adopter's CI red or break a documented invocation with no change on the adopter's side (a new required file, a warn-to-fail default flip, a removed script or template, a changed option or exit code); MINOR is additive and warns by default; and a **deprecation window** — warn-first with a `Deprecation` notice naming the enforcing release, enforcement no sooner than the next MINOR — lets a MAJOR-shaped change ship as MINOR. Making the wiki required in 1.44.0 skipped that window and turned every adopter's compliance gate red; this section exists so it does not happen again. The pre-release review gains the matching check and an OTS anomaly re-review.
- **The framework's own recommended docs exist.** `check_compliance.sh .` reported ten recommended files missing from this repository; it now reports none: `docs/TEST_PLAN.md`, `docs/ARCHITECTURE.md` (with a component diagram), `docs/OPERATIONS.md`, `docs/OTS_SOFTWARE.md` (the MCP SDK plus bash, Git, Node, and the pinned checkout action as system-level OTS), `docs/ENV_VARS.md`, `docs/SETUP.md`, `docs/COMMAND_REFERENCE.md`, `docs/TROUBLESHOOTING.md`, `docs/AGENT_PROMPTS.md`, and `docs/AGENT_HANDOFF.md`, each describing this repository rather than a template.

### Changed

- **The MCP server no longer drifts from the repository.** `mcp-server/index.js` reports the framework's `VERSION` as its server version (it had been hardcoded at `1.0.0` since inception while the framework reached 1.46.0) and exposes all twelve root standards documents as resources instead of five (`INTEGRATION.md`, `DOCUMENTATION.md`, `SECURITY.md`, `OPERATIONS.md`, `ARCHITECTURE.md`, `RELEASES.md`, `TODO_GUIDELINES.md`, and `KNOWLEDGE_SOURCES.md` were missing). `mcp-server/package.json` and its lockfile now carry the framework version, and `scripts/test_mcp_resources.sh` (4 cases) fails if a standards document is absent from the list, a listed path does not exist, the version is a literal again, or the package version drifts. The version-reference list in `RELEASES.md` step 2 now names all six locations.
- Twelve instruction files gained the session-plan and project-memory guidance they lacked (see `check_instruction_templates.sh` above): this repository's `.openhands_instructions`, `SYSTEM_PROMPT.md`, `CONTRIBUTING.md`, `HELP.md`, and `.github/agents/solon.agent.md`; `templates/.antigravity/instructions.md` and `templates/.github/agents/solon.agent.md`; and the sample project's `AGENTS.md`, `CLAUDE.md`, `COPILOT_INSTRUCTIONS.md`, `.cursor/rules/project.mdc`, and `.github/copilot-instructions.md`.
- `TESTING.md`'s "CI Enforcement" documents the annotation helper and the constitution's own CI; `README.md`, the wiki (`Home`, `Governance-Checkers`, `Templates-and-Examples`, `AI-Development-Workflow`, `Standards-Overview`, `MCP-Server`), and `INTEGRATION.md` describe every piece above.
## 1.47.0 - 2026-09-21

### Added

- **A demo page is now a product-facing expectation** (`docs/adr/0002-demo-page-requirement.md`, Accepted). The framework's documentation standards were entirely textual: a fully compliant repository could be read cover to cover without a reader ever seeing the product work. This repository has shipped `demo.html` for months — published through GitHub Pages, linked from `README.md`, and load-bearing enough that `RELEASES.md` step 2 updates its version badge — but no standard asked adopters for one. `DOCUMENTATION.md` gains a "Demo Page" section defining the artifact: one self-contained `demo.html` in the repository root with inline styles and scripts, opening correctly from `file://` with no build, no backend, and no network (Principle 7 applies to the demo as it does to the product); plain in-interface labelling of anything simulated, because a demo that fabricates output without saying so is a lie told in HTML; currency with the product, enforced through a new Documentation Review Checklist entry; publication through the platform's static hosting when available, linked from the README; and the same no-secrets rule as any other published artifact. `CONSTITUTION.md` Principle 1 gains the matching review bullet, and `README Expectations` now asks for the link.

- **`scripts/check_compliance.sh` checks `demo.html` in the product-facing tier**, alongside `docs/PRODUCT_REQUIREMENTS.md` and `docs/REQUIREMENTS_TRACEABILITY.md`: a warning for every repository, a failure under `--product`. Product-facing, not required — an internal library or a pure configuration repository has no product to demonstrate, and a required tier would produce ceremonial empty pages or fail honest repositories. The placeholder check needed a second shape to do this correctly: the existing grep treats `<!--` as evidence of an unfinished template, which is true of Markdown and false of HTML, where a comment is ordinary markup. `demo.html` therefore carries its own explicit marker (`constitution-demo-template-placeholder`), written into the scaffold and deleted by the adopter, so finished pages with comments pass and unedited copies do not. `scripts/test_check_compliance.sh` gains cases 5a and 5b covering the new tier entry and both halves of that distinction.

- **`templates/demo.html`, installed by `scripts/bootstrap.sh`** into every adopting repository: a working, dependency-free single-file page — overview, capability panels, and a scripted example interaction — so a freshly bootstrapped repository starts from something that runs rather than from a blank requirement. It carries the placeholder marker, so `check_compliance.sh` reports it as unfinished until it is filled in. `scripts/test_bootstrap.sh` asserts the file is installed, still carries the marker, loads no remote asset, and issues no request, which is the mechanical half of the `file://` promise.

### Fixed

- **`scripts/check_compliance.sh` no longer accepts a directory in place of a product-facing file.** The tier tested for any filesystem entry, so a directory named `docs/PRODUCT_REQUIREMENTS.md` — or, under the new entry, `demo.html` — reported `OK`. Every product-facing entry is a file, so the tier now requires one, and `test_check_compliance.sh` case 5c covers it. Found while reviewing the demo-page change; it applies to all three product entries, not only the new one.

## 1.46.0 - 2026-09-10

### Changed

- **The required reading order now scopes unbounded files** (the change the instruction-weight measurement justified): at session start, agents read `TODO.md`'s open (`[ ]`/`[~]`) items only and `CHANGELOG.md`'s `Unreleased` section plus the most recent release — completed items and older releases are history, consulted on demand — and this repository's `INTEGRATION.md` moves to consult-on-demand in `AGENTS.md`. Applied as one uniform, grep-driven sweep: `AI_WORKFLOW.md` steps 4–5 (with a measured-rationale note after the step list), root `CLAUDE.md`/`AGENTS.md`/`COPILOT_INSTRUCTIONS.md`/Solon, eight template instruction files (`.aider.conf.yml`, which loads files whole, instead gains a comment documenting the rising cost), and all four sample-project instruction files. On the source repo this trims the `AGENTS.md` reading order from ~65k to roughly ~35k estimated session-start tokens with no information loss for a fresh task. Write-guidance mentions of TODO/CHANGELOG (update rules, freshness tripwires) are deliberately unchanged.

### Added

- **`scripts/measure_instruction_weight.sh` — the instruction-weight meter**. Reports bytes, words, and estimated tokens (bytes/4) for every document in the agent required-reading order — parsed from `CLAUDE.md`/`AGENTS.md` reading sections in both the heading and prose shapes the framework's files actually use — per document and in total, with an advisory `HEAVY` flag above ~8,000 estimated tokens and an explicit-`--files` mode. Deliberately a meter, not a gate: heavy documents never fail the run; the one hard failure is a reading list naming a file that does not exist (a broken reading order, including an uninitialized `constitution/` submodule). Backed by `scripts/test_measure_instruction_weight.sh` (9 cases: section parsing in both shapes, checklist bullets excluded, missing-file failure, HEAVY advisory non-failure, dedupe, `--files`, usage errors, empty repo). First measurements recorded in `TODO.md`: the rule documents are lean (~16.5k estimated tokens); the session-start weight lives in unbounded history files (`CHANGELOG.md` ~20.5k, `TODO.md` ~8k) — so the follow-up on the table is scoping the reading order, not a condensed digest.

## 1.45.0 - 2026-09-02

### Added

- **An isolated critique pass is now a required workflow step.** `AI_WORKFLOW.md`'s Required Workflow gains step 16: after tests and coverage, and before any documentation work, the finished diff is critiqued from a fresh context — a sub-agent, a second session, or at minimum a distinct pass that re-reads only the final diff rather than the conversation that produced it — asking whether the change is correct, minimal, and as simple as it could be, with findings folded back into implementation before proceeding. Rationale: a single context that plans, implements, and critiques its own work blurs the critic's objectivity. A matching verification bullet joins Before Completing Work, and the wiki's `AI-Development-Workflow` page gains a "Critique from a fresh context" section. Renumbering later steps also fixed a pre-existing duplicate "21." in the list (the workflow now counts 30 steps, previously mis-numbered to 28). The automated form of this check (`scripts/ai_preflight.sh`) remains tracked in `TODO.md`.

- **Advisory model-selection guidance in `AI_WORKFLOW.md`** (second lead promoted from the same intake). A new "Model Selection (Advisory)" section maps capability tiers onto the workflow's own seams: the most capable available model for judgment-heavy phases (understanding/planning steps 10–12, the step-16 critique pass, user-facing communication), cheaper models for well-patterned execution once a plan is explicit — often by letting the stronger model plan and implement the first task before handing off. Explicitly bounded: model-agnostic, advisory only, and never a reason to shorten the workflow — a model that cannot follow it is the wrong model for that phase.

- **Workspace-level `AGENTS.md` pattern in `INTEGRATION.md`** (third lead promoted from the same intake). A new "Terminal Sessions Across Many Repositories (Optional)" section documents layering a personal, cross-repo `AGENTS.md` above a workspace of adopting repositories, loaded via a portable parent-directory-walking shell wrapper. Two boundaries keep it composable with the per-repo submodule model rather than competing with it: the workspace file is personal configuration, never committed governance, and never overrides a repository's own rules or the constitution's reading order; and every repository must remain self-sufficient for teammates, CI, and agents that never saw the workspace file.

- **A summary of an outside article** was added under `sources/`, with three ideas to evaluate: an isolated critique pass, model choice by cost, and a workspace-level `AGENTS.md`. (Withdrawn later; see ADR-0011.)

## 1.44.1 - 2026-08-18

### Changed

- **`constitution-wiki.yml`'s publish job now skips gracefully when the repository's GitHub wiki has never been enabled/initialized, instead of failing the run.** The original template failed loudly on the uninitialized-wiki case, which meant every push to the default branch of a freshly migrated adopter went red until a human clicked through Settings → Features → Wikis — a repository setting, not a defect in the change under test. The publish job now captures the wiki clone's output and distinguishes the two cases: "wiki not found / not initialized" emits a warning annotation and exits 0 (the reviewed source under `wiki/` remains the source of truth, and content correctness is still enforced by the links/freshness jobs on pull requests), while any other clone failure (auth, network) still fails so genuine problems are never masked. First proven in the field on an adopting repository (AI-Process-Engineer PR #52) and upstreamed verbatim; rolled out to the existing adopter fleet in the same change.

## 1.44.0 - 2026-08-15

### Changed

- **A wiki is now a required governance artifact for adopters — ADR-0001 accepted (wiki subsystem slice 3).** This shipped in PR #48 without a changelog entry and is recorded here retroactively; it landed after the 1.43.0 release commit, so it is *not* part of the `v1.43.0` tag despite sharing its `VERSION`. ADR-0001 moves **Proposed → Accepted**, ending the staged rollout that 1.43.0's scope boundary described: `wiki/Home.md` joins `DOCUMENTATION.md`'s "Required Files" and `check_compliance.sh`'s required tier, and `bootstrap.sh` now installs a `templates/wiki/Home.md` scaffold plus the `constitution-wiki.yml` workflow (freshness tripwire, link/orphan check, publish-on-merge) into every adopting repository, so a freshly bootstrapped repo carries a wiki from the start. Covered by new `test_bootstrap.sh` and `test_check_compliance.sh` cases. **Migration:** an existing adopter will see a new required-file failure from `check_compliance.sh` (and the constitution-compliance CI gate) until it adds a `wiki/Home.md` — copy `constitution/templates/wiki/Home.md` as the starting point and fill it in; per `DOCUMENTATION.md`, a scaffold left as a placeholder is not finished documentation.

### Fixed

- **`test_check_compliance_placeholders.sh` broke silently when `wiki/Home.md` became required.** Slice 3 updated `test_check_compliance.sh` for the new required file but missed this suite: its fixture builder creates every required file *except* `wiki/Home.md`, so the first unguarded `$(check_compliance.sh ...)` capture exits 1 under `set -euo pipefail` and the test dies with no output at all — exit 1, nothing on stderr, indistinguishable from a crash. Fixed by adding `wiki/Home.md` to the fixture. Found by the pre-release full-suite run, which is the release gate working as intended; the silent-death failure mode is the same one the governance-tooling testing standard exists to catch.

## 1.43.0 - 2026-08-15

### Added

- **Wiki subsystem — link/orphan checker (slice 2).** `scripts/check_wiki_links.sh` verifies the internal integrity of a wiki directory: it flags **dangling** `[[WikiLinks]]` (a link whose target page does not exist) and **orphan** pages (a non-special page no other page links to). Link resolution follows GitHub's wiki (Gollum) rules — `[[Target]]` and `[[Display|Target]]`, spaces mapping to hyphens, an ignored `#anchor`, skipped external `://` targets, and case-insensitive page names — so the checker matches how the published wiki actually resolves links. It follows the warn-by-default / `--strict` rollout contract. Backed by `scripts/test_check_wiki_links.sh` (7 cases): a clean wiki passes, a dangling link and an orphan page are each caught, the resolution rules do not false-positive, special pages (`Home`, `_Sidebar`, `_Footer`, `_Header`) are never orphans, a custom `--wiki-dir` is honored, and a bad option reports a usage error. Wired into `templates/.github/workflows/constitution-wiki.yml` as a new `links` job (warn mode, so a freshly bootstrapped wiki with unwritten pages does not instantly turn CI red), and the constitution dogfoods it in `--strict` mode as a pre-publish gate in `.github/workflows/wiki-sync.yml` — a broken wiki cannot publish to the rendered GitHub wiki. The constitution's own eight-page wiki passes clean.

- **A wiki subsystem — first slice.** "Wiki content" has been named as part of the deliverable since Principle 1 (`CONSTITUTION.md`, `DOCUMENTATION.md`, Solon's law) but shipped no template, automation, or publishing path, and the constitution's own `wiki/Home.md` ended in six dangling `[[links]]` to pages that never existed. This slice builds the mechanism and dogfoods it:
  - `docs/adr/0001-wiki-subsystem.md` records the decision (status **Proposed**) — author wiki pages in-repo under `wiki/`, publish them to the native `<repo>.wiki.git` on merge, and keep them current with a structural freshness tripwire. A `docs/adr/README.md` index accompanies it (the constitution's first ADR).
  - `scripts/check_wiki_freshness.sh` flags a pull request that **adds or removes** source files without touching the wiki that catalogues them. It is deliberately a *higher* bar than `check_doc_freshness.sh`: modifying existing files never trips it, only additions and deletions do, because a wiki is a high-altitude catalogue of capabilities, not a per-line mirror of the code. Warn by default, `--strict` to fail. Backed by `scripts/test_check_wiki_freshness.sh` (7 cases), which proves the defining property — modify-only diffs do not trip it — alongside the add, delete, ignore-list, custom-`--wiki-dir`, and usage-error cases.
  - `templates/.github/workflows/constitution-wiki.yml` is the adopter payload: a freshness job on pull requests plus a publish-on-merge job that mirrors `wiki/` to the repository's built-in GitHub wiki, so the rendered wiki is never stale relative to its reviewed source.
  - The constitution's own wiki is finished: the six dangling links now resolve to real pages (`Getting-Started`, `Bootstrap-Script`, `Governance-Checkers`, `Templates-and-Examples`, `MCP-Server`, `Standards-Overview`) with a `_Sidebar.md`, and `.github/workflows/wiki-sync.yml` dogfoods the publish model on this repository.
  - Scope boundary: because the ADR is Proposed, this slice ships tooling and dogfoods it but does **not** yet make a wiki binding for adopters. Wiring the checker into `check_compliance.sh` and `bootstrap.sh`, and promoting "Wiki content" to a required standard, are gated on Acceptance and tracked in `TODO.md`.

## 1.42.2 - 2026-08-02

### Fixed

- **`check_architecture.sh` no longer drops a violation when two layers share a directory name.** Two layers with the same basename (`x/a/core`, `x/b/core`) were told apart only when an import spelled the *full* layer path; an import that spelled the disambiguating parent but not the full path (`b/core`, arriving that way when the leading segments are not a reconstructable module root) fell through to a fallback that skipped shared basenames outright, so a real outward dependency through it was silently unreported. Attribution's second pass now matches each layer by the shortest tail of its path that is unique among all layers (`b/core` names `x/b/core`, not `x/a/core`), with the longest match winning. An import naming only the bare shared name still declines rather than guessing — resolving when it can, staying silent when it genuinely cannot, so the fix adds no false positives. The layer-name-collision warning is unchanged. Two new test cases (26 total): the suffix-disambiguated violation is now caught, and the bare-name case still declines.

## 1.42.1 - 2026-07-21

### Changed

- Split `scripts/check_architecture.sh` (816 lines) along its responsibility seams into `scripts/lib/architecture_languages.sh` (how each language spells imports and what it resolves them against), `scripts/lib/architecture_layers.sh` (the declared layer table as a graph), and `scripts/lib/architecture_signals.sh` (advisory heuristics that never fail a build), leaving the checker at 488 lines owning argument parsing, source discovery, attribution, and reporting. Three independent reasons to change: adding a language touches only the first, adding a property to verify about the graph only the second, retuning a heuristic only the third. The signals file is deliberately separate because that half cannot fail a build while the other half can. As with the `bootstrap.sh` split, the seams are SRP rather than line count — `ARCHITECTURE.md` warns against splitting merely because a file is long, and this checker's own signal is advisory for that reason.
- Verified behavior-preserving rather than merely test-passing: 24 runs across 8 fixtures × 3 option modes produce byte-identical output before and after. This caught a real defect during the refactor — converting a top-level assignment into a function left its call site behind, so `compute_ambiguous_tokens` was defined but never invoked.
- Two new cases in `scripts/test_check_architecture.sh` (24 total): every library the checker sources must be present *and tracked by Git*, and a missing library must exit 2 with a remediation hint rather than emitting a partial report that resembles a clean result. The tracked-by-Git assertion exists because a working tree passes happily while a clone gets a checker that dies on its first line — the failure mode that nearly shipped in 1.39.1.
- The split carries the 1.41.1 `baseUrl` fix intact: both `|| true` guards moved into `architecture_languages.sh` alongside the `detect_module_roots` code they protect. That reconciliation is the reason this landed after 1.41.1 rather than before — the fix and the split touched the same lines, and moving code out from under a just-shipped fix is how a fix silently disappears. Verified by running the original crash scenario (a `tsconfig.json` with `paths` but no `baseUrl`) through the split checker.

## 1.42.0 - 2026-07-21

### Added

- **A dedicated "Using the Constitution in Your IDE" guide in `INTEGRATION.md`.** The IDE story was previously scattered: Visual Studio appeared only inside the Solon custom-agent section, and VS Code / JetBrains only inside the Continue.dev and Devcontainer sections, so a developer opening the repo in an IDE had no single place that told them how the constitution reaches their assistant. The new section leads with the core mechanism — the constitution loads through the instruction files committed to the repo (`AGENTS.md` plus any vendor file), not through an IDE plugin — then gives an IDE-to-assistant-to-file mapping table and step-by-step setup for Visual Studio (including the Solon custom agent and user-level install), VS Code (Copilot / Continue / Cursor / devcontainer), and JetBrains IDEs. It closes with a copy-paste prompt to verify the constitution is actually loaded and what a correct answer looks like. Surfaced from `README.md` (a new "Using It in Your IDE" section and the `INTEGRATION.md` contents line) and the wiki.
- **Adopting repositories now carry the same IDE guidance.** `templates/HELP.md` (installed as every adopter's `docs/HELP.md`, a required governance file) gains a "Using This Project in Your IDE" section with the per-IDE file mapping and verification prompt, pointing back to `constitution/INTEGRATION.md` for the full guide. `templates/docs/SETUP.md` gains an "IDE Setup" section so the workstation-setup path also directs contributors to it. This means the guarantee holds end to end: the framework documents IDE usage, and repos that adopt it document it too, without any bootstrap or compliance-checker changes (both files already ship to every adopter).

### Fixed

- **Restored the executable bit on six checker/test scripts that were committed as `100644`** (`check_architecture.sh`, `check_constitution_freshness.sh`, `check_env_vars.sh`, and their paired `test_*.sh`). Their test suites invoke the checker directly rather than through `bash`, so on any fresh clone `test_check_architecture.sh` and `test_check_constitution_freshness.sh` failed with `Permission denied` — a broken test rather than a real assertion failure. Every other checker in `scripts/` already carries the bit; the sourced-only `scripts/lib/*.sh` correctly stay non-executable. Adopters were unaffected: they invoke checkers as `bash constitution/scripts/check_*.sh`, where the bit does not matter.
## 1.41.1 - 2026-07-20

### Fixed

- **`check_architecture.sh` aborted on any TypeScript project whose `tsconfig.json` has no `baseUrl`.** The module-root scan added in 1.41.0 assigns `base_url=$(... | grep -oE '"baseUrl"...' | ...)` under `set -euo pipefail`; when the grep matches nothing it exits 1, the assignment fails, and the checker exits 1 having printed only its header — no violation listed, no message on stdout or stderr, so it reads as a failing architecture gate rather than a broken checker. Next.js ships `tsconfig.json` with `paths` and no `baseUrl`, so this fired on a default Next project. Every other pipeline in the file already guarded with `|| true`; this one was missed. The alias scan immediately above it had the same defect for a tsconfig declaring no array-valued option at all, and is fixed with it.
- Regression test (22) covers both shapes, and asserts a real violation in the same no-`baseUrl` repository is still caught — a guard that silently swallowed the run would otherwise pass a test that only checked the exit code.

## 1.41.0 - 2026-07-20

### Fixed

- **`check_architecture.sh` silently dropped real violations between layers whose directories share a name** (for example `src/a/core` and `src/b/core`). Attribution tested a layer's full declared path and then its directory name *per layer in turn*, so an earlier layer's directory name beat a later layer's exact path. When the wrong answer happened to be the importing layer itself, the import was discarded as a self-import and the violation disappeared — the checker reported "all dependencies point inward" and exited 0. Attribution now runs the full-path pass across every layer before any directory-name pass, since a full-path match is strictly better evidence. Present since the checker shipped in 1.39.0; the exact fixture that failed is now a regression test.

### Added

- `check_architecture.sh` now reads each language's module roots so an import can be compared to a layer path in the same terms rather than by directory name alone: the `module` prefix from `go.mod`, `paths` aliases and `baseUrl` from `tsconfig.json`/`jsconfig.json` (parsed as JSONC, since comments are conventional there), and a top-level `src/` for src-layout projects. Without these a Go import arrives carrying its module prefix and a TypeScript alias such as `@infra/db` names no directory at all. Detected roots are reported in the output, so attribution never depends on something invisible.
- Layers whose directories share a name are now reported explicitly, and that name is skipped when falling back to directory-name matching rather than guessed at — attributing a dependency to the wrong layer is how a real violation disappears.
- Four new cases in `scripts/test_check_architecture.sh` (21 total): the shared-directory-name regression, Go module-prefix resolution paired with a third-party import that must *not* be attributed, TypeScript alias resolution past a JSONC comment, and a Python src-layout package path.

## 1.40.0 - 2026-07-20

### Removed

- Removed the "Adoption Configuration Configurator" section from `demo.html`. It presented three hardcoded blobs of project rules behind language tabs while describing itself as generating customized rules, and the rules were invented — `zod`, Pydantic v2, Hilt, `ruff check .` appear nowhere else in this repository, so nothing kept them in sync. It also competed with Principle 12, which directs projects to each language's official canonical style guide (`CODE_STYLE.md`, `sources/STYLE_GUIDES.md`), implying on the most public artifact in the repository that the framework ships opinionated per-language rules. It does not. The real mechanism is unchanged and already covered: adopters run `bootstrap.sh`, which installs `AGENTS.md` and writes an adoption report directing them to record project rules there.

### Added

- `scripts/check_architecture.sh` now detects cycles in the declared layer graph. A cycle is invisible to the existing per-import check: if two layers may each depend on the other, every edge of that cycle is individually legal under its own allow-list, yet dependencies cannot point inward. A DFS over the declared table reports any cycle, normalized so one reachable from several entry points is reported once rather than once per path into it. Warns by default, fails under `--strict`, and is counted separately from import violations in the summary line.
- The same checker now surfaces `May Depend On` entries naming no declared layer. A typo there is silent by construction — the intended dependency is never permitted, so the layer quietly enforces more than its author wrote, and the resulting import failures look inexplicable.
- Five new cases in `scripts/test_check_architecture.sh` (17 total): a two-layer cycle, a multi-hop cycle reachable from several entry points (asserting it is deduped), an acyclic diamond that must *not* be reported, a self-reference that must not count as a cycle, and an unknown dependency name.

## 1.39.1 - 2026-07-19

### Changed

- Split `scripts/bootstrap.sh` (754 lines) along its responsibility seams into `scripts/lib/bootstrap_readme.sh` (constitution badge), `scripts/lib/bootstrap_migrate.sh` (seeding TODO.md and CHANGELOG.md from a project's existing backlog or release notes), and `scripts/lib/bootstrap_report.sh` (adoption report and project detection), leaving `bootstrap.sh` at 383 lines owning argument parsing, `--agents` selection, and the install manifest. The split follows the SRP guardrail in `ARCHITECTURE.md` — each extracted file changes for its own reason, independent of which templates get installed — rather than being driven by line count, which that guardrail explicitly warns against. Verified behavior-preserving: an identical bootstrap run before and after produces byte-identical file trees, adoption reports, stdout, and generated content.
- `bootstrap.sh` now fails with an explicit "Missing required library" error and remediation hint if `scripts/lib/` is incomplete, rather than failing partway through an install. This is a new failure mode introduced by the split, and is covered by a test asserting nothing is written to the target project when a library is absent.

### Fixed

- Added a `.gitignore` negation for `scripts/lib/`. The Python-flavored global gitignore many developers carry (including the one GitHub suggests for Python) contains a bare `lib/`, which silently excluded the new libraries from `git add -A` — a clone would have received a `bootstrap.sh` that sources files that do not exist, while the working tree it was developed in kept passing. A new test asserts every library `bootstrap.sh` sources is both present and tracked by Git, since a checker that only inspects a working tree cannot see this class of bug.

## 1.39.0 - 2026-07-19

### Added

- Added `scripts/check_architecture.sh`, the first checker that inspects code *structure* rather than file presence. A repository could carry every governance document the constitution requires and still have its domain layer importing its web framework; this closes that gap. When a project declares its layers in `docs/ARCHITECTURE.md` under a `Layer Boundaries` table, the checker verifies every import points inward per the Dependency Rule, across Python, JavaScript/TypeScript, Go, Java/Kotlin/Scala, Swift, Rust, C#, Ruby, and PHP. Relative imports are resolved against the importing file's directory first, and imports are attributed by path component rather than substring, so a layer named `db` is never matched by an import of `dbutils`. Layer enforcement is opt-in per project — only the project knows its own layering, so a repository without the table is never failed for lacking one.
- Added advisory **structural signals** to the same checker (oversized files, crowded directories). These never affect exit status, even under `--strict`. This is deliberate: `ARCHITECTURE.md`'s SRP guardrail says not to split a module merely because it is long, so failing a build on line count would contradict the principle the checker exists to serve. Thresholds are configurable via `--max-file-lines` and `--max-dir-files`.
- Added `templates/.github/workflows/constitution-architecture.yml` and a commented `Layer Boundaries` section in `templates/docs/ARCHITECTURE.md`, both installed by `bootstrap.sh`. The shipped table is commented out so a fresh adopter is never failed by the template's example paths.
- Added `scripts/test_check_architecture.sh` (12 cases), covering the negative direction that matters most for governance tooling: that a legal inward dependency is never flagged, that vendored code under `node_modules/` is not attributed to the project, that a typo'd layer path is surfaced rather than silently disabling enforcement, and that a 700-line file under `--strict` still exits 0.

### Changed

- `CONSTITUTION.md` Principle 6 and `ARCHITECTURE.md` now state that the Dependency Rule is enforceable rather than aspirational, and that carrying every governance document is not the same as having sound structure.

## 1.38.0 - 2026-07-19

### Added

- Added an Environment & Configuration Contract: `docs/ENV_VARS.md` documents every environment variable a project requires or optionally supports, and `scripts/check_env_vars.sh` parses root-level configuration manifests and cross-checks them against it, so a variable added without documentation is flagged in the same change. Installed by `bootstrap.sh` alongside a `constitution-env.yml` CI workflow, and checked in the recommended tier. Follows the warn-by-default/`--strict` rollout contract.
- Added `bootstrap.sh --agents=<list>` to select which AI tool instruction files an adopting repository receives. Supported keys: `claude`, `cursor`, `copilot`, `goose`, `openhands`, `antigravity`, `continue`, `aider`, `generic`, and `all`. An unrecognized key is a usage error rather than a silent no-op.
- Added a repository-root cleanliness rule to `CONSTITUTION.md` Principle 6 and a "Keeping the Repository Root Readable" section to `DOCUMENTATION.md`, establishing that adopting a framework must not double a project's root file listing.

### Changed

- **Bootstrap now installs `AGENTS.md` only by default.** The other 13 vendor instruction files are opt-in via `--agents`. Previously all of them were installed unconditionally, so every adopting repository carried instruction files for tools it did not use. A default bootstrap now adds 12 root entries instead of 24. Pass `--agents=all` for the previous behavior.
- Relocated constitution-owned governance documents out of the adopting repository's root: `SECURITY.md` and `CONTRIBUTING.md` now install to `.github/` (where GitHub renders them identically), and `HELP.md` and `SYSTEM_PROMPT.md` now install to `docs/`.
- `check_compliance.sh` no longer checks vendor instruction files such as `CLAUDE.md`, since they are opt-in per tool and their absence carries no signal. `AGENTS.md` remains required as the cross-vendor file. `.github/CONTRIBUTING.md` was added to the recommended tier.

### Compatibility

- Repositories that adopted before this release keep `HELP.md`, `SECURITY.md`, `CONTRIBUTING.md`, and `SYSTEM_PROMPT.md` in their root. `check_compliance.sh` accepts either location and reports whichever it finds, so no existing repository needs to change to stay compliant. Moving the files is optional cleanup.

## 1.37.0 - 2026-07-15

### Added

- Added `skills/` directory containing 25 new agent skills that enforce the constitution's principles autonomously.
- Integrated the skills locally into the Antigravity agent configuration for seamless project-wide use.

## 1.36.0 - 2026-07-15

### Added

- Added standardized Project Memory (`docs/MEMORY.md`) to serve as a durable, cross-platform memory bank for preserving cumulative codebase learnings, user preferences, and approved decisions across session and platform transitions.
- Integrated project memory reading and updating steps into the Required Workflow in `AI_WORKFLOW.md` and `CONSTITUTION.md` Principle 1.
- Updated all 16 agent-instruction templates (`AGENTS.md`, `CLAUDE.md`, `COPILOT_INSTRUCTIONS.md`, `.agent-instructions.md`, `.cursorrules`, `.cursor/rules/project.mdc`, `.continue/config.json`, `.aider.conf.yml`, `.goosehints`, `.openhands_instructions`, `.project-rules.md`, `SYSTEM_PROMPT.md`, `CONTRIBUTING.md`, `HELP.md`, `docs/AGENT_HANDOFF.md`) to instruct agents to read `docs/MEMORY.md` at start and propose updates at the end of a session.
- Updated `bootstrap.sh` to install `docs/MEMORY.md` during repository onboarding.
- Updated `check_compliance.sh` to include `docs/MEMORY.md` in recommended compliance checks, with a placeholder exception to support new repositories.
- `SECURITY.md` and `OPERATIONS.md` now recommend deploying autonomous development agents behind an AI-specific protocol firewall (such as Claw Patrol) to enforce least privilege, prevent unauthorized actions, and audit agent activity.
- Added a premium, modern high-tech infographic (`assets/diagrams/constitution_infographic.jpg`) to `README.md` summarizing the human-AI collaboration loop, the 12 Principles, and the validation triad.
- Added an interactive HTML demo dashboard (`demo.html`) in the project root providing a visual explorer for the 12 principles, a step-by-step workflow simulator, and language-specific configs.

## 1.35.0 - 2026-07-15

### Added

- Added OTS software tracking — the third leg of the framework's FDA-style tracking triad, alongside requirements traceability and declared-test enforcement. `templates/docs/OTS_SOFTWARE.md` is an off-the-shelf software inventory informed by the FDA's OTS software guidance and IEC 62304's SOUP requirements, generalized for any repository: per component, a stable `OTS-xxx` ID (never reused; removed components are marked `Removed`), the name exactly as declared in the dependency manifest, version, supplier, purpose, risk level (tied to `SECURITY.md`'s threat-modeling triggers), verification evidence, known-anomaly (defect/CVE) review posture, and update policy — plus a hand-maintained "System-Level OTS" section for components no manifest declares (operating systems, databases, container base images).
- Added `scripts/check_ots_inventory.sh`, the enforcement half: it cross-checks the runtime dependencies declared in root-level manifests (`package.json` dependencies, `requirements.txt`, `pyproject.toml` PEP 621 arrays, `go.mod` direct requires, `Cargo.toml` `[dependencies]`, `Gemfile`) against the inventory's Name cells, so a dependency added without documentation is flagged in the same change that adds it — the "standard/automatic process" that keeps the inventory complete as an adopting project evolves, rather than leaving it to a later audit. Matching is by exact cell value (case-insensitive), never substring; placeholder cells never count; inventory rows beyond the manifests (system-level OTS, removed components, dev tooling) are informational and never fail. Follows the standard warn-by-default/`--strict` rollout contract.
- Added `scripts/test_check_ots_inventory.sh` (10 cases) per "Governance Tooling Must Be Tested": the substring-collision case (a `dunder-proto` row must not satisfy the dependency `proto`), placeholder rows not counting as documentation, scope guarantees (package.json `devDependencies`, Cargo.toml `[dev-dependencies]`, and go.mod `// indirect` requires are excluded), case-insensitive matching (`Django` vs `django`), missing-inventory and undocumented-dependency behavior under default vs `--strict`, the vacuous no-manifests pass, system-level rows never failing, and usage errors.
- Added `templates/.github/workflows/constitution-ots.yml`, installed by `scripts/bootstrap.sh` like the other governance gates, running the OTS inventory cross-check on every push, pull request, and a daily schedule.
- Added `docs/OTS_SOFTWARE.md` to `scripts/bootstrap.sh`'s installed files and adoption report, `scripts/check_compliance.sh`'s recommended tier, and the assertions in `scripts/test_bootstrap.sh`, `scripts/test_check_compliance.sh`, and `scripts/test_check_compliance_placeholders.sh`.

### Changed

- `CONSTITUTION.md` Principle 7 (Dependency Hygiene) now names the OTS software inventory as the durable record behind "review dependency risk regularly."
- `DOCUMENTATION.md` gained a dedicated "OTS Software Inventory" section, added `docs/OTS_SOFTWARE.md` to the Strongly Encouraged files, and added the inventory to the Documentation Review Checklist.
- `SECURITY.md`'s Dependencies section now documents the inventory and checker, including the note that a new dependency in a trust-sensitive position remains a threat-modeling trigger — the inventory records the outcome, it does not replace the analysis.
- `TESTING.md` documents the checker in "Governance Tooling Must Be Tested" and adds `constitution-ots.yml` to the CI Enforcement list (now six templates on the same rollout contract).
- `AI_WORKFLOW.md`'s Required Workflow gained step 16 (update the inventory in the same change that touches dependencies, and run the checker locally), with matching bullets in During Work and Before Completing Work; later steps renumbered 17–26.
- `INTEGRATION.md` gained a "Keeping the OTS Software Inventory Current" section and lists `docs/OTS_SOFTWARE.md` in the Project File Structure diagram.
- `CLAUDE.md` and `templates/CLAUDE.md` Completion Checklists now include updating the OTS software inventory when third-party dependencies changed.

## 1.34.0 - 2026-07-14

### Added

- Added a Claude Code `SessionStart` hook, `templates/.claude/settings.json`, installed into every adopting repository by `scripts/bootstrap.sh`. It runs the new `scripts/check_constitution_freshness.sh` — a single-repository counterpart to `scripts/audit_adopters.sh` that fetches the constitution's release tags and compares them against the pinned `constitution/` submodule — the instant a Claude Code session starts or resumes. If the submodule is behind, the hook's output is injected directly into the new session's context with the exact remediation commands and a pointer to `INTEGRATION.md`'s "Migrating Existing Repositories to New Framework Versions" checklist, so an agent knows to update the constitution before doing anything else, rather than relying only on the existing async layers (Dependabot PRs, the CI version gate, or a periodic `audit_adopters.sh` fleet scan). The hook only detects and reports; it never runs `git submodule update` itself, since picking up a new version can require manual template merging. Covered by `scripts/test_check_constitution_freshness.sh` (current/behind/unknown cases, plus a case proving the default fetch-enabled run detects a release tagged after the repository's last update) and a new assertion in `scripts/test_bootstrap.sh`. Documented as a fourth layer in `INTEGRATION.md`'s "Keeping Adopters On the Latest Version Automatically" and in the Project File Structure diagram.

## 1.33.0 - 2026-07-11

### Added

- Added `CONSTITUTION.md` Principle 12 (Industry-Standard Code Conventions), requiring code style, comments, docstrings, and technical diagrams to follow the official, canonical style guide published by the language or platform owner (for example, Kotlin/Android code follows `developer.android.com`'s Kotlin style guide) rather than an ad hoc, project-invented convention. Backed by two new files: `CODE_STYLE.md` (the principle, including that comment/docstring *format* follows the platform's canonical convention — KDoc, Javadoc, PEP 257, JSDoc, Go doc comments, etc. — while the existing "why, not what" comment-content policy is unchanged) and a new tracked `sources/STYLE_GUIDES.md` registry (canonical style guide URL + docstring convention per language/platform, seeded with Kotlin/Android, Java, Python, Swift, JS/TS, Go, C#, Rust, and Shell), living in the same `sources/` directory as the existing book/paper digestion workflow. `KNOWLEDGE_SOURCES.md` now explains the two kinds of sources side by side (downloaded-and-digested books/papers vs. cited-by-reference living style guides). Both `CODE_STYLE.md` and `sources/STYLE_GUIDES.md` are added to `CLAUDE.md`/`templates/CLAUDE.md`'s Required Reading and surfaced as MCP resources in `mcp-server/index.js`. Closes the "Coding standards" / "Language-specific guidance" items from `CONSTITUTION.md`'s Future Roadmap.
- Added `templates/docs/SESSION_PLAN.md`, a crash-recovery session planning template that agents write before implementation begins. It documents the session's goals, approach, files expected to change, and risks, so if a session is interrupted, the next agent or human can resume without guessing what was intended. The file is overwritten at the start of each session; previous session outcomes should be captured in `docs/AGENT_HANDOFF.md` or commit messages first.
- Added three new steps to `AI_WORKFLOW.md`'s Required Workflow: check for an existing session plan from a previous interrupted session (step 8), write or update `docs/SESSION_PLAN.md` before implementation (step 10), and clear or archive the plan before completing work (step 22). Added corresponding bullets to the Before Beginning Work, During Work, and Before Completing Work sections.
- Added a "Session Planning" section to `DOCUMENTATION.md` explaining the purpose and lifecycle of `docs/SESSION_PLAN.md` and its relationship to `docs/AGENT_HANDOFF.md` as complementary bookends of a session lifecycle.
- Added `docs/SESSION_PLAN.md` to the Strongly Encouraged files list in `DOCUMENTATION.md`.
- Added session plan awareness to every agent instruction template: `templates/AGENTS.md`, `templates/CLAUDE.md`, `templates/.goosehints`, `templates/.github/copilot-instructions.md`, `templates/COPILOT_INSTRUCTIONS.md`, `templates/.agent-instructions.md`, and `templates/.openhands_instructions`.
- Added a pointer from `templates/docs/AGENT_HANDOFF.md` to `docs/SESSION_PLAN.md` so the next agent checks intent-before-work alongside state-after-work.
- Extended session plan awareness to the remaining agent-instruction templates that were missed in the initial rollout: `templates/.cursorrules`, `templates/.cursor/rules/project.mdc`, `templates/.continue/config.json`, `templates/.aider.conf.yml` (which now auto-loads `docs/SESSION_PLAN.md` as context), `templates/.project-rules.md`, `templates/SYSTEM_PROMPT.md`, `templates/CONTRIBUTING.md`, and `templates/HELP.md` — closing the gap where roughly half of `INTEGRATION.md`'s named tool-specific override files didn't know about the workflow step.
- Added `docs/SESSION_PLAN.md` to `scripts/check_compliance.sh`'s recommended-files list, matching `DOCUMENTATION.md`'s Strongly Encouraged list, with a dedicated exemption from the placeholder-content check: unlike every other recommended doc, `docs/SESSION_PLAN.md` is *designed* to sit in placeholder form between sessions (it's cleared/overwritten each time), so flagging that as neglect would be a permanent false positive. Covered by a new negative-case test in `scripts/test_check_compliance_placeholders.sh`.
- Added `docs/SESSION_PLAN.md` to `scripts/test_bootstrap.sh`'s installed-file assertions, so bootstrap's own test suite actually proves the file gets installed, matching every other file `scripts/bootstrap.sh` installs.

### Changed

- `CONSTITUTION.md` Principle 1 (Documentation Is Part of the Deliverable) now explicitly states that planned work should be documented before implementation begins, pointing to `docs/SESSION_PLAN.md` and `AI_WORKFLOW.md`.
- `INTEGRATION.md` now describes the session plan in its "How Agents Should Read and Apply the Constitution" section and includes `docs/SESSION_PLAN.md` in the Project File Structure diagram.
- `scripts/bootstrap.sh` now installs `docs/SESSION_PLAN.md` and reports its status in the adoption report.
- `templates/CLAUDE.md`'s "gstack" section is now explicitly marked optional ("gstack (Optional — delete this section if unused)"), with a preamble clarifying gstack is a third-party skill suite, not a constitution requirement, and instructing adopters without it to delete the whole section. Previously every bootstrapped repo inherited a personal tooling mandate (use `/browse` for all web browsing, never use `mcp__claude-in-chrome__*`) with no indication it was optional.

### Fixed

- `scripts/test_setup_machine.sh`'s "real install paths against local fixtures" case failed on Windows Git Bash / MSYS2, from two separate portability bugs: a hardcoded `PATH=".../fake-bin:/usr/bin:/bin"` assumed `git`/`curl`/`bash`/`env` all live under `/usr/bin` or `/bin`, which doesn't hold on this platform (git and curl live under `/mingw64/bin` instead) — fixed by resolving each tool's real directory via `command -v` rather than hardcoding a Linux-style path. Separately, `GOOSE_INSTALLER_URL="file://$path"` passed a POSIX-style path to curl, but curl here is a native Windows build that needs a Windows-style path in `file://` URLs (`curl: (37) Could not open file`) — fixed with a `file_url()` helper that converts via `cygpath -m` when available.

## 1.32.0 - 2026-07-11

### Added

- Added `scripts/setup-machine.sh`, a one-time, per-machine installer for Bun, gstack, goose, and goosetown, run explicitly and separately from `scripts/bootstrap.sh` (which continues to only ever write files into an adopting repository, never make network calls beyond `git submodule add`). Idempotent — skips any tool already present — and automatically detects and works around the Playwright too-new-distro browser-install gap documented in v1.31.0's `INTEGRATION.md` addition. `templates/CLAUDE.md`, `templates/.goosehints`, and `INTEGRATION.md` now point to it as the fast path alongside the existing manual per-tool instructions.
- Added `scripts/test_setup_machine.sh` (7 cases), exercising the real install code paths — not just mocked function calls — against local git-repo and installer-script fixtures wired in through `setup-machine.sh`'s new `GSTACK_REPO_URL`/`GOOSE_INSTALLER_URL`/`GOOSETOWN_REPO_URL`/`BUN_INSTALLER_URL` overrides, per `TESTING.md` "Governance Tooling Must Be Tested." Caught two real bugs during development: gstack's `./setup` output was being captured into a temp file that was deleted even on failure (so a failure's diagnostic output was unrecoverable — fixed by streaming through `tee`), and the Playwright-fallback test's own fixture initially checked for the override platform in `bunx`'s arguments instead of its environment, which doesn't reflect how `PLAYWRIGHT_HOST_PLATFORM_OVERRIDE` is actually passed.

### Fixed

- `scripts/check_secrets.sh` and `scripts/test_check_secrets.sh` (added in v1.31.0's merge) had also lost their executable bit, same root cause as the eight scripts fixed in v1.31.0. Restored `+x` for consistency with every other script under `scripts/`.

## 1.31.0 - 2026-07-11

### Added

- `templates/CLAUDE.md` and `templates/.goosehints` now carry real, verified install instructions for gstack (`garrytan/gstack`, requires Bun) and goose/goosetown (`aaif-goose` org, renamed from `block`) instead of only naming the tools and skill lists. `INTEGRATION.md`'s "gstack and gbrain" and "Goose and Goosetown" sections gained the same concrete commands, plus a documented workaround (`PLAYWRIGHT_HOST_PLATFORM_OVERRIDE`) for gstack's browser install failing on Linux distros newer than Playwright's support matrix. Previously an agent following these docs literally had no path to actually install anything — "follow the installation guide for your platform" pointed nowhere.
- Added a "Visual Architecture" policy to `ARCHITECTURE.md` requiring every README.md to carry a directory-tree project structure section and, **whenever possible**, at least one infographic — a Mermaid component/flow diagram — as the default expectation rather than an exception reserved for complex systems, kept current the same way as the existing "Current Capabilities" requirement. `CONSTITUTION.md` Principle 6 and `DOCUMENTATION.md`'s README Expectations now point to it. `templates/README.md` gained a "Project Structure" tree placeholder plus an explicit prompt to add an infographic, and `templates/docs/ARCHITECTURE.md`'s Component Diagram section gained a worked Mermaid example, so adopting repositories start with the pattern instead of a bare comment. This repository's own `README.md` carries a real "Project Structure" tree and a "How It Works" Mermaid diagram of the adoption flow, serving as the worked example the policy points to.
- Added `scripts/check_release_tag_alignment.sh`, a source-repo checker that verifies the released `VERSION`, the matching `v<VERSION>` tag, and `HEAD` all stay aligned. This catches the specific failure mode where framework changes are merged and versioned but the release tag is never cut, leaving adopter audits and version gates stuck on the previous release.
- Added `scripts/test_check_release_tag_alignment.sh` covering the aligned case plus missing-tag, tag-off-HEAD, latest-tag-mismatch, and usage-error failures.
- Added `scripts/check_secrets.sh`, a zero-dependency (bash + Git only) secrets sweep: it flags credential-shaped filenames (`.env`, `id_rsa`, `*.pem`, `credentials.json`, `terraform.tfstate`, ...) and high-confidence content patterns (AWS access keys, GitHub/Slack tokens, PEM private key blocks, Google/Stripe API keys) across both tracked files and untracked-but-not-gitignored files, and reports whether `.gitignore` covers the known secret-file patterns. A real hit always fails, with or without `--strict`; `--strict` only governs the separate `.gitignore`-coverage recommendation. Sweeping the whole project for secrets that should be gitignored is now standard practice on every repository adopting this constitution, enforced both locally and in CI, not left to individual discipline.
- Added `scripts/test_check_secrets.sh` (7 cases) covering tracked and untracked secret hits, the `.env.example` placeholder exclusion, full and missing `.gitignore` coverage under `--strict`, and the usage-error path.
- Added `templates/.github/workflows/constitution-secrets.yml`, wired into `scripts/bootstrap.sh` exactly like the existing compliance/version/tests/doc-freshness templates, running the secrets sweep on every push, pull request, and a daily schedule.
- Added a `pre-push`-stage local hook to `templates/.pre-commit-config.yaml` that runs `constitution/scripts/check_secrets.sh` before every `git push`, so the sweep happens before a secret ever reaches a remote rather than only after CI runs.

### Changed

- `RELEASES.md` now tells maintainers to run `scripts/check_release_tag_alignment.sh` immediately after tagging, so release follow-through is checked with the same rigor as the document-version guardrails.
- `ARCHITECTURE.md`'s "Visual Architecture" policy and `DOCUMENTATION.md`'s "Binary Assets and Images" section now document that GitHub's native mobile apps do not render `mermaid` fenced code blocks (only github.com in a browser does, with no fix on GitHub's roadmap), and prescribe committing a README's primary Mermaid diagram as both `.mmd` source and a pre-rendered SVG image so it displays on every client.
- `AI_WORKFLOW.md`, `SECURITY.md`, `TESTING.md`, and `INTEGRATION.md` now document the secrets sweep as a required step before pushing, alongside the other CI-enforced governance checks.

### Fixed

- `scripts/run_declared_tests.sh` and seven other scripts under `scripts/` had lost their executable bit (likely a checkout/tooling artifact, not a deliberate change — all other scripts are invoked via `bash scripts/foo.sh` throughout this repo and its own test suite, which masked the issue everywhere except `test_run_declared_tests.sh`'s one direct-execution test path). Restored `+x` on all of them.
- `README.md`'s "How It Works" diagram no longer falls back to raw Mermaid source text when viewed in GitHub's native iOS/Android apps. It's now a pre-rendered SVG (`assets/diagrams/how-it-works.svg`) embedded as a normal image, with the editable Mermaid source and regeneration instructions kept alongside it in `assets/diagrams/`.
- Redesigned that same diagram: mermaid's default theme (clashing yellow cluster backgrounds, saturated purple nodes) is replaced with a muted custom theme, a feedback-loop edge that tangled under auto-layout is removed in favor of a one-directional flow, the layout switched from wide/short (`LR`) to tall/narrow (`TD`) so the embedded image scales up and stays legible on a phone-width column instead of shrinking its text, and node/rank/diagram spacing increased (`nodeSpacing`, `rankSpacing`, `diagramPadding` in `mermaid-config.json`) so it no longer reads as cramped. `ARCHITECTURE.md`'s "Visual Architecture" policy and `assets/diagrams/README.md` document these choices for future diagrams.
- Framework-repo agent-config files (`CLAUDE.md`, `.agent-instructions.md`, `.project-rules.md`, `.cursorrules`, `.openhands_instructions`, `SYSTEM_PROMPT.md`, `CONTRIBUTING.md`, `HELP.md`) pointed at governance docs via the adopter-only `constitution/` submodule prefix (for example `constitution/CONSTITUTION.md`), a path that does not resolve inside this repository where those docs live at the root. They now use root-relative paths, matching the already-correct `AGENTS.md` and `COPILOT_INSTRUCTIONS.md`. The `templates/` copies keep the `constitution/` prefix, which is correct for adopters that mount the framework as a submodule.

### Added

- Added an "Adding Reference Sources to the Constitution" section to `README.md`: a short, self-contained walkthrough of the `sources/` workflow (drop a file in `sources/raw/`, `scan`, write a summary, `record`) plus the deliberate, separately-reviewed step of promoting a summary's insight into an actual constitution document. The full reference remains `KNOWLEDGE_SOURCES.md`; this closes the gap where that workflow was only reachable via a one-line pointer in "Repository Contents." Also fixed the "Manual Installation" section's code fence, which was left unclosed, silently swallowing everything after it.

## 1.30.0 - 2026-07-04

### Added

- Added a small worked demo to `sources/` — `raw/example/sample-source.md` and its matching `summaries/example/sample-source.md`, already recorded in `manifest.tsv` — so `scripts/check_source_summaries.sh scan` reports something real (`OK`) immediately after cloning instead of an empty, unexplained directory. Added `sources/README.md` and a gitignore-excepted `sources/raw/README.md` pointing back to `KNOWLEDGE_SOURCES.md` so the workflow is discoverable from a file browser alone.
- Added `scripts/run_declared_tests.sh`, which extracts and runs the "Full suite" command an adopting repository declares in `docs/TEST_PLAN.md`, so "run all automated tests" is enforced in CI instead of depending on an agent remembering to run them. A declared command that fails always fails this checker, with or without `--strict` — `--strict` only governs the "nothing declared yet" case. Added `scripts/test_run_declared_tests.sh` covering both.
- Added `scripts/check_doc_freshness.sh`, a blunt CI tripwire that flags a pull request changing source files without touching `README.md`/`CHANGELOG.md`, with an ignore list for docs/lockfiles/dotfiles. Added `scripts/test_check_doc_freshness.sh`, including the case proving the ignore list actually suppresses false positives rather than flagging everything.
- Added two CI workflow templates, installed by `scripts/bootstrap.sh` alongside the existing compliance/version gates: `constitution-tests.yml` (runs `run_declared_tests.sh` on push/PR) and `constitution-doc-freshness.yml` (runs `check_doc_freshness.sh` on PRs). Both warn by default; `--strict` opts a repository in once it's actually compliant, matching the existing `check_compliance.sh`/`check_traceability.sh` rollout contract.
- Added a "CI Enforcement" section to `TESTING.md` describing all four CI gates and their shared warn/`--strict` contract.

### Changed

- `DOCUMENTATION.md` gets a dedicated "Current Capabilities" section (promoted out of a single README-expectations bullet): every project needs a living, accurate "what can it do today?" answer, updated in the same change that adds/changes/removes functionality, not deferred to a separate documentation pass. `CONSTITUTION.md` Principle 1 and `AI_WORKFLOW.md`'s documentation step and completion checklist now call this out explicitly by name instead of folding it into generic "update documentation" language.
- `AI_WORKFLOW.md` strengthens the test-writing and documentation steps: add as many automated tests across the pyramid as a change genuinely calls for, run `run_declared_tests.sh` locally before calling work done, and keep README's features list current — with CI's new gates as the backstop, not the reason to skip verifying locally.
- `INTEGRATION.md` documents the two new CI workflows alongside the existing compliance/version-gate sections.

### Fixed

- `scripts/check_source_summaries.sh` no longer treats a `README.md` (or `readme.markdown`/`readme.txt`) left in `sources/raw/` as a pending source, even though `.md` is a recognized extension — it's documentation, not something to summarize. `record` also refuses to record one. Caught while adding the `sources/raw/README.md` pointer above, which `scan` was reporting as a false `NEW` entry before this fix. Covered by a new negative-case test in `scripts/test_check_source_summaries.sh`.

## 1.29.0 - 2026-07-03

### Added

- Added placeholder-content detection to `scripts/check_compliance.sh`, so repositories no longer pass compliance with copied template text still sitting in recommended or product-facing governance docs.
- Added `scripts/test_check_compliance_placeholders.sh` covering recommended and product-facing placeholder failures.

### Changed

- Clarified in `DOCUMENTATION.md` that copied template placeholders do not count as finished documentation and should be customized or removed before a repository is considered aligned.

## 1.28.0 - 2026-07-03

### Added

- Added `sources/`, a drop-in location for book and reference sources (PDF/EPUB/DOCX/MD/TXT) that feed the constitution without absorbing new influence ad hoc. Raw files live in `sources/raw/` and are gitignored (copyright, repo bloat); distilled summaries live in `sources/summaries/` and are tracked, mirroring each raw file's relative path.
- Added `scripts/check_source_summaries.sh`, a governance-tooling script (`scan` / `record`) that hashes files under `sources/raw/` against `sources/manifest.tsv` to report `NEW`, `CHANGED`, `SUMMARY_MISSING`, `OK`, and `ORPHANED SUMMARY` entries, plus `scripts/test_check_source_summaries.sh` covering all five states and the negative case where `record` refuses to run before a summary exists (per `TESTING.md`, "Governance Tooling Must Be Tested").
- Added `KNOWLEDGE_SOURCES.md` documenting the drop-in workflow and the summary template (Title, Author, Processed date, Why This Matters, Key Takeaways, Where It Could Apply).
- `mcp-server/index.js` now dynamically lists every file under `sources/summaries/` as a `constitution://source-summary/<relative-path>` resource at request time, alongside the existing static constitution-document resources, so MCP-connected agents can pull in distilled source knowledge without reading the filesystem directly.

## 1.27.0 - 2026-07-02

### Added

- `AI_WORKFLOW.md`'s Required Workflow now includes an explicit step to evaluate whether accumulated work should trigger a release (bump `VERSION`, tag, publish) rather than leaving user-facing changes sitting in `CHANGELOG.md`'s `Unreleased` section indefinitely, plus a matching "Before Completing Work" checklist item. Prompted by an adopting repository (AI Process Engineer) whose entire multi-month history sat unreleased — every session dutifully updated `CHANGELOG.md` but nothing ever prompted an agent to actually run the Cutting a Release process from `RELEASES.md`.

### Changed

- `CONSTITUTION.md` Principle 10 (Release Discipline) now points to `AI_WORKFLOW.md` and `RELEASES.md` for the release-cadence process, mirroring how Principle 6 (Architecture Awareness) points to `ARCHITECTURE.md`.

## 1.26.0 - 2026-07-02

### Added

- Added `scripts/check_version_alignment.sh`, a governance checker adopters can run through the `constitution/` submodule to verify that their pinned `constitution/VERSION`, optional `CONSTITUTION_VERSION` file, and common adoption/governance docs do not drift apart. This catches a recurring stewardship failure mode where a repo updates the submodule pointer but leaves stale "Engineering Constitution version X.Y.Z" text behind in README, agent instructions, or adoption notes.
- Added `scripts/test_check_version_alignment.sh` with negative-case coverage for a mismatched `CONSTITUTION_VERSION`, a stale governance-document reference, a missing `constitution/VERSION`, and usage errors.
- Added a "review non-default branches, worktrees, and open pull requests" step to `AI_WORKFLOW.md`'s Required Workflow and "Before Beginning Work" checklist, so agents check for related or conflicting in-progress work before starting rather than discovering it during cleanup.

### Changed

- Documented the new version-alignment checker in `README.md`, `INTEGRATION.md`, and `TESTING.md` so adopters know when to run it alongside the existing compliance and traceability checks.
- Strengthened the Git-cleanup guidance in `AI_WORKFLOW.md`: completed work must be merged (or have an open pull request) before its branch is deleted, and agents must not delete branches or worktrees they did not create without a human confirming they're safe to remove — they may belong to another in-progress session or automation.

## 1.25.0 - 2026-06-29

### Added

- Added a GitHub Copilot **custom agent**, "Solon", at `.github/agents/solon.agent.md` (and the adopter template `templates/.github/agents/solon.agent.md`). Solon is a constitution-aware persona for GitHub Copilot in Visual Studio 2026 (v18.4+) that reviews and guides changes against the constitution's principles and required workflow, distinguishing must-fix violations from opportunities to record in `TODO.md`. The bootstrap script now installs it into adopting repositories, and `scripts/test_bootstrap.sh` asserts its presence.
- Added a "GitHub Copilot Custom Agent (Solon)" section to `INTEGRATION.md` covering invocation (`@Solon` or the agent picker), the user-level `%USERPROFILE%/.github/agents/` location for cross-project use, and customization. Added Solon to the "Override Locations by Agent" table, the Project File Structure diagram, and the migration/update diff checklists.

### Fixed

- Corrected the context-file paths in the root `COPILOT_INSTRUCTIONS.md`, which pointed at a non-existent `constitution/` subdirectory. In this framework repository the constitution documents live at the repository root (as `AGENTS.md` already referenced them), so the `constitution/` prefix resolved to nothing. Adopter templates under `templates/` are unaffected — they correctly use the `constitution/` submodule prefix.

## 1.24.0 - 2026-06-28

### Changed

- Rewrote the release checklist in `RELEASES.md` into an ordered, concrete "Cutting a Release" gate that explicitly covers bumping every in-repo version reference (the `README.md` "Current version" line and `CONSTITUTION.md` header), with a grep step to catch stragglers. Addresses a recurring miss where the README version banner lagged the released `VERSION` across the 1.21.0–1.23.0 releases.
- Added a "Publishing a GitHub Release" section to `RELEASES.md` clarifying that a Git tag and a GitHub Release are distinct, and documenting the `gh release create … --latest` step that publishes human-facing notes from the version's CHANGELOG section. The framework's earlier releases were tagged inconsistently and never published as Releases.

## 1.23.0 - 2026-06-28

### Added

- Added a "Design Principles" section to `ARCHITECTURE.md` codifying the SOLID principles (SRP, OCP, LSP, ISP, DIP) and the Dependency Rule as pragmatic guardrails. Each principle is stated as a one-line rule with a concrete code smell and an actionable guardrail. The section emphasizes applying principles where they reduce real coupling rather than as ceremony.
- Added a "Design Patterns" subsection to `ARCHITECTURE.md` covering two general design habits plus a curated subset of high-leverage patterns (Factory, Adapter, Decorator, Facade, Strategy, Observer, Command, Template Method) with guidance on when to reach for each and an anti-pattern guardrail against premature or decorative pattern use.

### Changed

- `CONSTITUTION.md` Principle 6 (Architecture Awareness) now points to the SOLID principles and Dependency Rule in `ARCHITECTURE.md` for code-level structure guidance.

## 1.22.0 - 2026-06-27

### Added

- Added Continue.dev template at `templates/.continue/config.json`. The bootstrap script installs it into every adopted repository, setting a system message that loads the constitution reading order and workflow for in-editor AI sessions.
- Added Aider templates: `templates/.aider.conf.yml` (disables auto-commits, loads constitution files as read-only context) and `templates/.aiderignore` (prevents aider from modifying the read-only `constitution/` submodule). Both are installed by `scripts/bootstrap.sh`.
- Added `templates/.pre-commit-config.yaml` with a language-agnostic baseline of pre-commit hooks (trailing whitespace, end-of-file fixer, YAML/JSON syntax checking, merge-conflict marker detection, large-file guard, and private-key detection). Installed by `scripts/bootstrap.sh`.
- Added `templates/.devcontainer/devcontainer.json` providing a reproducible Ubuntu 24.04 development container with Node.js, Git, and VS Code extensions for Copilot and Continue.dev. Runs `git submodule update --init --recursive` on container creation so the constitution submodule is always ready. Installed by `scripts/bootstrap.sh`.
- Added Continue.dev and Aider to the "Override Locations by Agent" table in `INTEGRATION.md`.
- Added dedicated sections to `INTEGRATION.md` for Continue.dev, Aider, Pre-Commit Hooks, and Devcontainer, each covering configuration, customization examples, and language-specific override patterns.
- Added "Migrating Existing Repositories to New Framework Versions" section to `INTEGRATION.md` with a five-step checklist (read changelog → diff templates → copy new files → run new tool-setup steps → commit) so existing adopters can pick up new framework features after merging a Dependabot constitution update PR.
- Updated the Project File Structure diagram in `INTEGRATION.md` to include the new files.

### Changed

- `scripts/bootstrap.sh` now installs `.continue/config.json`, `.aider.conf.yml`, `.aiderignore`, `.pre-commit-config.yaml`, and `.devcontainer/devcontainer.json`, and reports their status in the adoption report.
- Adoption report "Recommended Tool Setup" section now includes the pre-commit activation command and MCP server prep step alongside the existing gstack instructions.
- `INTEGRATION.md` "Application" paragraph updated to name the full set of tool-specific files that load automatically.

## 1.21.0 - 2026-06-27

### Added

- Added gstack and gbrain setup to the framework. `templates/CLAUDE.md` now includes a `## gstack` section with the full skills list and the rule to always use `/browse` for web browsing instead of `mcp__claude-in-chrome__*` tools. This section propagates to every adopted repository via `scripts/bootstrap.sh`, so all projects inherit gstack conventions automatically.
- Added a "gstack and gbrain" section to `INTEGRATION.md` covering installation, gbrain initialization via `/setup-gbrain`, the required browser-automation conventions, the skill reference table, and goosetown integration guidance.
- Added a "Recommended Tool Setup" section to the `scripts/bootstrap.sh` adoption report, instructing adopters to run `/setup-gbrain` and `/setup-deploy` in Claude Code after completing the merge steps.

### Changed

- `AI_WORKFLOW.md` "During Work" section now explicitly requires using the `/browse` gstack skill for all web browsing and prohibits direct `mcp__claude-in-chrome__*` tool calls.

## 1.20.0 - 2026-06-27

### Added

- Added `examples/OPERATIONS.example.md`, a fully worked `docs/OPERATIONS.md` runbook for a fictional deployed service ("Orders API"). It fills in every section the blank template leaves as a placeholder — environments and promotion path, toolchain prerequisites, deployment procedure with approvals and rollback, monitoring/alert thresholds, backup and restore (with a restore drill), maintenance mode, expand/contract migrations, secrets and rotation, dependency failure behavior, and an incident-response runbook with severities, on-call, and common runbooks.

### Changed

- Referenced the worked operations example from `OPERATIONS.md`, `DOCUMENTATION.md`, the blank `templates/docs/OPERATIONS.md`, and the `README.md` repository contents so adopters can find a complete model when populating their own runbook.

## 1.19.0 - 2026-06-27

### Added

- Added `templates/.github/workflows/constitution-compliance.yml`, a CI gate that `scripts/bootstrap.sh` now installs into every adopted repository. It runs `constitution/scripts/check_compliance.sh` to confirm the required governance files are present and `constitution/scripts/check_traceability.sh` to confirm every declared requirement has a verifying test (the traceability step runs only when `docs/PRODUCT_REQUIREMENTS.md` and `docs/REQUIREMENTS_TRACEABILITY.md` exist, so non-product repositories are not forced to maintain them). Runs on pull requests, pushes to the default branch, and a daily schedule. This turns the two checkers from on-demand tools into enforced gates, alongside the existing version gate.

### Changed

- `scripts/bootstrap.sh` installs the compliance workflow and records it in the adoption report; `scripts/test_bootstrap.sh` verifies it is installed.
- Documented the compliance gate workflow in the `INTEGRATION.md` "Verifying Adoption Compliance" section.

## 1.18.0 - 2026-06-27

### Added

- Added `scripts/check_compliance.sh`, a reference checker that verifies an adopting repository carries the governance files the constitution expects. It checks three tiers — required (the `DOCUMENTATION.md` "Required Files" plus the adoption markers `AGENTS.md`, `CLAUDE.md`, `VERSION`, and the `constitution/` submodule), recommended (the "Strongly Encouraged" files), and product-facing (`docs/PRODUCT_REQUIREMENTS.md`, `docs/REQUIREMENTS_TRACEABILITY.md`) — and exits non-zero on a missing required file. `--strict` promotes recommended gaps to failures and `--product` promotes product-facing gaps to failures. Adopters run it from their repository root through the `constitution/` submodule.
- Added `scripts/test_check_compliance.sh` with positive and negative cases per the "Governance Tooling Must Be Tested" standard, including a missing required file, a missing `constitution/` submodule directory, recommended-tier warn-vs-strict behavior, product-facing warn-vs-`--product` behavior, and usage errors.

### Changed

- Added a "Verifying Adoption Compliance" section to `INTEGRATION.md` describing how to run the compliance checker through the submodule and noting that the constitution source repository is intentionally not a self-compliant target.
- Noted the compliance checker alongside the traceability checker in the `TESTING.md` "Governance Tooling Must Be Tested" standard.

## 1.17.0 - 2026-06-27

### Added

- Added `scripts/check_traceability.sh`, a reference requirements-traceability checker that confirms every requirement ID declared in `docs/PRODUCT_REQUIREMENTS.md` has a non-empty verifying-test entry in `docs/REQUIREMENTS_TRACEABILITY.md`. It matches IDs by exact matrix-cell value (never by substring) so a layered ID such as `BB-FR-007` cannot satisfy a check for the system-layer `FR-007`, parses each table by its own header columns so an unrelated table (for example the Coverage Summary) is not read as requirements, and exits non-zero when any requirement is missing a row or has only a gap entry. Adopters run it through the `constitution/` submodule.
- Added `scripts/test_check_traceability.sh` with positive and negative cases per the "Governance Tooling Must Be Tested" standard, including the `BB-FR-007` / `FR-007` substring-collision case, gap-marker and unfilled-placeholder detection, the layered-ID independence case, multi-table parsing, and usage errors.

### Changed

- Pointed the "Governance Tooling Must Be Tested" standard in `TESTING.md` at the shipped `scripts/check_traceability.sh` as the worked reference implementation.
- Added a "Verifying the Flow Automatically" subsection to the `INTEGRATION.md` traceability flow describing how to run the checker through the submodule and gate CI on it.

## 1.16.0 - 2026-06-24

### Added

- Added a **Threat Modeling Triggers** section to `SECURITY.md` enumerating concrete changes that mandate a threat model (new egress path, new auth/authz surface, new data leaving the boundary, new trust-sensitive dependency, new untrusted-input sink). Added a matching checklist item to `templates/SECURITY.md` so adopters inherit the trigger.
- Added a **Toolchain Parity** standard to `OPERATIONS.md` requiring repositories to pin their toolchain, declare minimum tool versions, and provide a fast prerequisite check (for example, `make doctor`) that fails fast with a clear message. Enriched `templates/docs/SETUP.md` with a "Verify Prerequisites" step.
- Added a **Binary Assets and Images** section to `DOCUMENTATION.md`: render-inline images are committed as normal web-optimized blobs (large originals go to LFS), with a `.gitattributes` LFS override and explicit verification (`git lfs ls-files` / `git lfs fsck`) before a push is considered complete.
- Added a **Governance Tooling Must Be Tested** section to `TESTING.md` requiring reference checkers and gates to ship unit tests including negative cases, with the traceability-checker substring-collision case called out.
- Added a **Requirement ID Grammars Must Not Collide** subsection and a dedicated **Architecture Decision Records** section to `DOCUMENTATION.md` documenting the ADR status lifecycle, relationships, and promotion criteria.
- Added a **Repository Settings Checklist** to `INTEGRATION.md` (enable "Automatically delete head branches", default-branch protection, Dependabot submodule PRs); the bootstrap adoption report now recommends these settings.

### Changed

- Enriched `templates/ADR.md` with a `Proposed → Accepted → Superseded/Deprecated` status lifecycle, a `Relationships` field (`extends` / `supersedes` / `related`), and a `Promotion Criteria` section for `Proposed` ADRs. Updated `CONSTITUTION.md` Principle 6 and the sample-project ADR to match.
- Corrected the stale `CONSTITUTION.md` version header (was `1.12.0`) and the `README.md` version display to track the released `VERSION`.

## 1.15.0 - 2026-06-13

### Added

- Added automated constitution version enforcement so adopting repositories stay on the latest release. `scripts/bootstrap.sh` now installs two templates into every project:
  - `.github/workflows/constitution-version.yml` — a CI gate that runs on pull requests, pushes to the default branch, and a daily schedule, and **fails the build** when the pinned `constitution/` submodule is behind the latest `v*` release tag.
  - `.github/dependabot.yml` — a `gitsubmodule` Dependabot configuration that opens a pull request whenever the constitution submodule falls behind, scoped to the `constitution` submodule.
- Added `scripts/audit_adopters.sh`, a fleet audit that scans parent directories and reports each adopting repository as `CURRENT`, `BEHIND`, or `AHEAD/DIVERGED`, exiting non-zero when any repository is behind so it can drive a centralized check.
- Added `scripts/test_audit_adopters.sh` covering the current, behind, and non-adopter cases and the script's exit status.
- Added a "Keeping Adopters On the Latest Version Automatically" section to `INTEGRATION.md` describing the auto-update, CI gate, and audit layers.

### Changed

- Added a "Git Tags" rule to `RELEASES.md` requiring every release to be tagged `vMAJOR.MINOR.PATCH`; the CI gate and audit script compare adopters against the latest release tag.
- `scripts/test_bootstrap.sh` now verifies the Dependabot config and version-check workflow are installed.

## 1.14.0 - 2026-06-13

### Added

- Added an "Example Traceability Flow" section to `INTEGRATION.md` showing the concrete path from a product requirement ID through the traceability matrix, test plan coverage gaps, the verifying test, and a TODO follow-up. Salvaged from the abandoned `codex/constitution-traceability-docs` branch (the obsolete README version edit it also carried was dropped).

## 1.13.0 - 2026-06-13

### Added

- Added Goose / Goosetown integration. `scripts/bootstrap.sh` now installs a `.goosehints` bridge file in every adopted repository so the [goose](https://github.com/aaif-goose/goose) agent — and the [goosetown](https://github.com/aaif-goose/goosetown) multi-agent orchestrator that wraps it — apply the constitution's reading order and standards on every task.
- Added a "Goose and Goosetown" section to `INTEGRATION.md` covering the `.goosehints` hints file, multi-agent reviewer expectations, and how to register the constitution MCP server (`mcp-server/`) as a goose stdio extension.
- Added `.goosehints` coverage to `scripts/test_bootstrap.sh`.

### Changed

- Added Goose / Goosetown to the agent override table, the auto-loading tool-file list, and the project file structure tree in `INTEGRATION.md`.

## 1.12.0 - 2026-06-13

### Added

- Standardized the "Eric's Engineering Constitution" adoption badge as part of the framework. `scripts/bootstrap.sh` now adds or refreshes the badge in every adopted repository's `README.md`, including existing READMEs that are otherwise preserved.
- Added idempotent badge handling using stable `<!-- CONSTITUTION_START -->` / `<!-- CONSTITUTION_END -->` markers: the badge is inserted after the first heading (or prepended when there is no heading), refreshed in place on re-runs, and never duplicated.
- Added a "Files Updated In Place" section to the bootstrap adoption report so badge updates to existing files are recorded.
- Added `scripts/test_bootstrap.sh` coverage for badge injection, idempotency, and the no-heading case.

### Changed

- The README badge link is derived from the bootstrap source URL when it is a public Git URL, falling back to the canonical repository otherwise.

## 1.11.0 - 2026-06-13

### Added

- Added continuous coverage evaluation, coverage targets, and coverage gap analysis guidance to `TESTING.md`.
- Added requirements traceability guidance to `DOCUMENTATION.md`, including stable requirement identifiers and explicit acceptance criteria.
- Added `docs/TEST_PLAN.md` template with coverage targets, a continuous coverage record, and a coverage gap log.
- Added `docs/REQUIREMENTS_TRACEABILITY.md` template providing a requirement-to-test traceability matrix.

### Changed

- `docs/PRODUCT_REQUIREMENTS.md` template now uses numbered requirement IDs (`FR-`/`NFR-`), per-requirement acceptance criteria, and links to the traceability matrix.
- Strengthened `CONSTITUTION.md` Principles 1 and 2 to require requirements traceability and continuous coverage evaluation.
- Added coverage-gap and traceability steps to `AI_WORKFLOW.md` and the `CLAUDE.md` completion checklists.
- `scripts/bootstrap.sh` now installs the test plan and requirements traceability templates.

## 1.10.0 - 2026-06-12

### Added

- Added framework-level operations and infrastructure standards in `OPERATIONS.md`.
- Added optional product requirements and MVP backlog documentation guidance.
- Added `docs/PRODUCT_REQUIREMENTS.md` and `docs/MVP_BACKLOG.md` templates for product-facing repositories.

### Changed

- Promoted operations review into the Constitution workflow and documentation expectations.
- Updated `CONSTITUTION.md`, `AI_WORKFLOW.md`, `DOCUMENTATION.md`, and `AGENTS.md` to make operational guidance part of the standard review path.
- Updated the sample project and operations template to reflect the new standards.
- Corrected the README version display to match `VERSION`.

## 1.9.0 - 2026-06-11

### Changed

- Rebranded the framework to **Eric's Engineering Constitution**.
- Updated all documentation, templates, and scripts to reflect the new name.
- Simplified `README.md` templates by replacing the dedicated "Engineering Constitution" section with a minimal badge/link at the top of the file.

## 1.8.1 - 2026-06-11

### Fixed

- Cleaned up `DevLaunchpad` repository by ignoring `.constitution-bootstrap/` and resetting submodule state.
- Documented the `version_analyzer.sh` tool in `RELEASES.md`.

## 1.8.0 - 2026-06-11

### Added

- Added `scripts/version_analyzer.sh` to help determine retroactive and proactive Semantic Version bumps based on project history.

## 1.7.0 - 2026-06-10

### Added

- Mandated **Semantic Versioning (SemVer)** for all projects in `CONSTITUTION.md`.
- Added a standard `VERSION` file template (initialized at `0.1.0`).
- Updated `bootstrap.sh` to install the `VERSION` file in all repositories by default.
- Enhanced `RELEASES.md` with explicit instructions for managing the `VERSION` file.

## 1.6.1 - 2026-06-10

### Fixed

- Improved `templates/README.md` with explicit `<!-- CONSTITUTION_START -->` markers to prevent documentation pollution during manual merging.
- Cleaned up `DevLaunchpad` README to remove redundant headers and duplicate description lines.

## 1.6.0 - 2026-06-10

### Added

- Added generic fallback and open-source agent bridge files: `.project-rules.md`, `.openhands_instructions`, and `SYSTEM_PROMPT.md`.
- Updated `bootstrap.sh` to install these files by default, completing the "Universal Instruction Bridge".

## 1.5.0 - 2026-06-10

### Added

- Added expanded universal discoverability: `.antigravity/instructions.md` (for Antigravity 2.0) and `CONTRIBUTING.md` (standard agent/human onboarding).
- Updated `bootstrap.sh` to install these new bridge files by default.

### Changed

- Renamed the "Universal Agent Discoverability" strategy to the "Universal Instruction Bridge" to reflect its multi-tool coverage.

## 1.4.0 - 2026-06-10

### Added

- Added universal agent discoverability files: `.agent-instructions.md` (for Devin, Gemini, etc.) and `.cursorrules` (for Cursor/legacy).
- Updated `bootstrap.sh` to install these universal entry points by default.

### Changed

- Updated `AGENTS.md` and other instruction files to be more assertive about the constitution's authority.

## 1.3.0 - 2026-06-10

### Added

- Added new standard documentation templates: `HELP.md`, `SECURITY.md`, `docs/SETUP.md`, `docs/COMMAND_REFERENCE.md`, `docs/TROUBLESHOOTING.md`, `docs/ARCHITECTURE.md`, `docs/AGENT_PROMPTS.md`, `docs/AGENT_HANDOFF.md`, and `docs/OPERATIONS.md`.
- Updated `bootstrap.sh` to automatically install these new templates in all repositories.
- Updated `DOCUMENTATION.md` to reflect the expanded documentation requirements.

### Changed

- `bootstrap.sh` now creates the `docs/` directory and populates it with standard templates by default.

## 1.2.0 - 2026-06-10

### Added

- Added automated test suite for `scripts/bootstrap.sh` in `scripts/test_bootstrap.sh`.
- Added migration guidance for existing project documentation to `DOCUMENTATION.md`.
- Added language-specific override examples (Node.js/TypeScript, Python/FastAPI) to `INTEGRATION.md`.

### Changed

- Updated `scripts/bootstrap.sh` to allow the `file` protocol for git submodules, supporting local repository sources.
- Rewrote README.md to eliminate repetitive install sections and clarify setup flow.
- Removed duplicate "Required Workflow" list and "Repository Integration Strategy" from CONSTITUTION.md; both are now covered in AI_WORKFLOW.md and README.md/INTEGRATION.md.

### Fixed

### Removed

### Security

## 1.1.0 - 2026-06-08

### Added

- Added `templates/.github/copilot-instructions.md` for GitHub Copilot auto-loading via the standard `.github/` location.
- Added `templates/.cursor/rules/project.mdc` for Cursor auto-loading with `alwaysApply: true` frontmatter.
- Added `INTEGRATION.md` documenting agent reading order, project-specific override patterns, VERSION-based update strategy, and project file structure.
- Updated bootstrap script to install `.github/copilot-instructions.md` and `.cursor/rules/project.mdc` instead of root-level `COPILOT_INSTRUCTIONS.md`.
- Updated sample project to include `.github/copilot-instructions.md` and `.cursor/rules/project.mdc`.

### Changed

- `scripts/bootstrap.sh` now creates `.github/copilot-instructions.md` (GitHub Copilot standard location) and `.cursor/rules/project.mdc` (Cursor standard location) instead of the generic root-level `COPILOT_INSTRUCTIONS.md`.
- README updated to reflect new template files and project structure.
- AGENTS.md updated to include `INTEGRATION.md` in the required reading list.
- VERSION bumped to 1.1.0.

### Fixed

### Removed

### Security

## 1.0.0 - 2026-06-08

### Added

- Added Eric's Engineering Constitution Framework v1.0.0.
- Added AI workflow, testing, documentation, security, architecture, release, and TODO guidance.
- Added project templates for agent instructions, TODO, changelog, README, and ADRs.
- Added sample project structure.
- Added bootstrap script for integrating the constitution into existing Git repositories.

### Changed

### Fixed

### Removed

### Security

- Added security review standards covering validation, secrets, permissions, dependencies, logging, and auditing.

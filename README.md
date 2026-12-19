# Eric's Engineering Constitution

Eric's Engineering Constitution is a reusable framework for AI-assisted software development standards. It is the single source of truth for how humans and AI agents should work across your software repositories.

Each project includes this repository as a `constitution/` Git submodule alongside a small set of local project files, giving every project:

- Shared engineering principles
- Standard AI-agent workflow instructions
- Baseline templates for README, TODO, CHANGELOG, AGENTS, Claude, Copilot, and ADR files
- A standardized "Eric's Engineering Constitution" adoption badge in the README
- A bootstrap script that installs those files into an existing Git repository

[![Eric's Engineering Constitution Framework](assets/diagrams/constitution-infographic.svg)](https://esanacore.github.io/engineering-constitution/demo.html)
*Click the infographic above or open [the interactive demo](https://esanacore.github.io/engineering-constitution/demo.html) to explore it. For consulting and stakeholder conversations, present the [pitch deck](pitch-deck.html) — Eric as AI-native FDE / harness expert (fullscreen slides; print to PDF).*

<p align="center"><a href="docs/drawings/README.md"><img src="docs/drawings/plate.svg" alt="The Engineering Constitution drawn as an apparatus, in the manner of an antique patent plate" width="460"></a></p>

*The framework's plate: the constitution drawn as a machine, with a numbered [key](docs/drawings/README.md). Plates are optional for adopters (`DOCUMENTATION.md`, "Drawings"). It is a decorative plate, not a patent.*

## Quick Start

**Supported platforms:** Linux, macOS, and Windows (through Git Bash). Every
script here is bash, so the one thing each platform needs is **bash 4 or
later** and **Git 2.x**; expand your platform below for how to get them. CI
runs the full suite on Ubuntu only; the suites are kept portable to Windows
Git Bash (see `docs/TROUBLESHOOTING.md`), and macOS is not covered by CI.

<details>
<summary>Linux (bash)</summary>

bash 4+ is standard. Install Git if it is missing:

```bash
sudo apt install git     # Debian, Ubuntu
sudo dnf install git     # Fedora
bash --version | head -n 1 && git --version
```

</details>

<details>
<summary>macOS (zsh)</summary>

macOS ships `/bin/bash` 3.2, which these scripts do not support (they use
associative arrays and `${var,,}` case conversion, both bash 4). Install a current bash with Homebrew and let it
shadow the system one:

```bash
brew install bash git
bash --version | head -n 1     # must report 4.x or 5.x, not 3.2
```

If it still reports 3.2, Homebrew's `bin` is not first on your `PATH`; run
`eval "$(brew shellenv)"` (or add it to `~/.zprofile`) and open a new shell.

</details>

<details>
<summary>Windows (Git Bash)</summary>

Install Git for Windows, which includes Git Bash (bash 5.x), from
PowerShell:

```powershell
winget install --id Git.Git -e
```

Then open a **Git Bash** window and run every command on this page there —
the scripts are bash, not PowerShell or `cmd`. Git Bash spells Windows paths
as `/c/Users/you/project`. WSL also works; inside it, follow the Linux block.

```bash
bash --version | head -n 1 && git --version
```

</details>

Then, from a bash shell on any platform, bootstrap a project — the command is
the same everywhere:

```bash
git clone https://github.com/esanacore/engineering-constitution.git
cd engineering-constitution
./scripts/bootstrap.sh /path/to/project <repository-url>
```

"Getting Started" below covers publishing your own copy, choosing which AI
tool instruction files to install, and manual installation.

## Repository Contents

Start with `CONSTITUTION.md` (the principles), `AI_WORKFLOW.md` (the agent
workflow), and `INTEGRATION.md` (adopting it in a project). The roadmap is
`TODO.md`, the release history is `CHANGELOG.md`, the release process is
`RELEASES.md`, and contribution rules are in `CONTRIBUTING.md`.

<details>
<summary>Every document, directory, and script, and what it is for</summary>

- `CONSTITUTION.md`: Authoritative engineering principles.
- `AI_WORKFLOW.md`: Step-by-step AI agent workflow.
- `INTEGRATION.md`: Submodule workflow, agent reading order, **how to use the constitution in your IDE (Visual Studio, VS Code, JetBrains)**, project-specific overrides, and VERSION update strategy.
- `TESTING.md`: Testing expectations and reporting standards, including guided manual trials for hardware, firmware, and anything only a person at the device can judge.
- `DOCUMENTATION.md`: Documentation requirements and checklists.
- `SECURITY.md`: Security review standards.
- `OPERATIONS.md`: Operations and infrastructure standards.
- `ARCHITECTURE.md`: Architecture and ADR expectations.
- `RELEASES.md`: Release and changelog standards.
- `TODO_GUIDELINES.md`: TODO.md structure and maintenance rules.
- `KNOWLEDGE_SOURCES.md`: How to drop in book/reference sources and turn them into agent-consumable summaries via `sources/`.
- `skills/`: 28 built-in agent skills — validated by `scripts/check_skills.sh`; see `INTEGRATION.md`'s "Agent Skills" for how each tool loads them.
- [Guided product discovery](docs/PRODUCT_DISCOVERY.md): optional interviews, contributor read-back, revision-bound review, and comparative pilot records. Bootstrap with `--product-discovery`; try the [synthetic walkthrough](examples/product-discovery/README.md). Structural checks do not certify product quality or human approval.
- `templates/`: Files to copy into projects.
- `templates/docs/PRODUCT_REQUIREMENTS.md`: Optional product requirements template.
- `templates/docs/MVP_BACKLOG.md`: Optional milestone backlog template for early-stage products.
- `templates/docs/SESSION_PLAN.md`: Session planning template for crash-recovery documentation.
- `templates/docs/sessions/`: The session log's index (`README.md`) and per-session `TEMPLATE.md`, installed into every adopter. Each session leaves a summary there — request, conversational context, decisions and reasoning, discoveries, outcome — and each session searches it before planning (see `DOCUMENTATION.md` "Session Summaries" and `docs/adr/0007-session-summaries.md`).
- `templates/docs/OTS_SOFTWARE.md`: OTS software inventory template (FDA OTS / IEC 62304 SOUP-informed third-party dependency register).
- `templates/wiki/Home.md`: Wiki landing-page scaffold installed into every adopter as the required `wiki/Home.md` (see `docs/adr/0001-wiki-subsystem.md`).
- `templates/docs/INCIDENT_POSTMORTEM.md`: Blameless postmortem template, copied per incident into `docs/incidents/`.
- `templates/docs/MANUAL_TRIAL.md`: Step list and report for a guided manual trial, copied per trial into `docs/trials/` by repositories that need one (see `TESTING.md` "Guided Manual Trials" and `docs/adr/0009-guided-manual-trials.md`).
- `templates/.github/pull_request_template.md` and `templates/.github/CODEOWNERS`: Installed by bootstrap so every pull request carries the Completion Checklist and the trivial-change declaration, and code ownership is a host-enforced setting rather than a memory.
- `templates/demo.html`: Single-file demo-page scaffold installed into every adopter; product-facing repositories fill it in and publish it (see `DOCUMENTATION.md` "Demo Page" and `docs/adr/0002-demo-page-requirement.md`).
- `templates/docs/drawings/`: Optional plate scaffold (`plate.svg`: paper, hand-drawn line filter, and a starting figure to replace) and its key (`README.md`), installed only by `bootstrap.sh --drawings` (see `DOCUMENTATION.md` "Drawings" and `docs/adr/0010-optional-drawings-and-project-visuals.md`).
- `pitch-deck.html`: Self-contained consulting pitch deck (fullscreen; print to PDF) — positions Eric as an AI-native forward-deployed engineer and harness expert, with the constitution as the system he installs on engagement.
- `examples/sample-project/`: Example project layout.
- `examples/OPERATIONS.example.md`: Fully worked `docs/OPERATIONS.md` runbook for a deployed service.
- `scripts/bootstrap.sh`: Script to initialize an existing repository. Owns argument parsing, the `--agents` vendor selection, and the install manifest; the concerns that change for their own reasons live in `scripts/lib/` and are sourced at startup.
- `scripts/lib/`: Libraries sourced by the two largest scripts, one file per concern. For `bootstrap.sh`: `bootstrap_readme.sh` (constitution badge), `bootstrap_migrate.sh` (seeding TODO.md/CHANGELOG.md from a project's existing backlog or release notes), `bootstrap_report.sh` (the adoption report and project detection), `bootstrap_dependabot.sh` (one Dependabot entry per dependency manifest at the root). For `check_architecture.sh`: `architecture_languages.sh` (how each language spells imports and what it resolves them against), `architecture_layers.sh` (the declared layer table as a graph), `architecture_signals.sh` (advisory structural heuristics that never fail a build). Sourced, never executed directly.
- `scripts/run_all_tests.sh`: The framework's own "Full suite" — runs every `scripts/test_*.sh` and names each failing suite; run in CI by `.github/workflows/tests.yml` alongside a `self-governance` job that turns the shipped checkers on this repository.
- `scripts/check_instruction_templates.sh`: Reference checker that verifies every agent instruction file present (`AGENTS.md`, `CLAUDE.md`, `.cursorrules`, the Solon agent, ...) carries the same guidance anchors, so a rule added to one vendor file is not silently missing from another.
- `scripts/check_demo_page.sh`: Reference checker that verifies `demo.html` meets the mechanical half of `DOCUMENTATION.md`'s "Demo Page" standard — no remote resource loads, scripts and styles inline, no build-output references, no localhost/private-network URLs, linked from `README.md`.
- `scripts/check_drawings.sh`: Reference checker for the mechanical half of `DOCUMENTATION.md`'s "Drawings" standard. A project with CAD links a drawing set that exists, is complete, is tracked by Git, and states its revision, once its dimensions are determined. A plate is optional; one that exists is filled in, says it is not a patent, loads nothing from the network, and matches its key. Warn by default, `--strict` to enforce.
- `scripts/project_facts.sh`: Reads what a project records about itself (layers, services, requirements, dependencies, workflows, CAD), each fact with its file and line, and with `--output` draws the first three as Mermaid diagrams. Used by the `project-visuals` skill.
- `scripts/check_visual_sources.sh`: Reference checker for `DOCUMENTATION.md`'s "Project Visuals" standard: everything shown in `docs/visuals/` names a project file that exists, and generated pages are current. Visuals are optional. Warn by default, `--strict` to enforce.
- `scripts/check_next_steps.sh`: Reference checker that verifies a handoff (default `docs/AGENT_HANDOFF.md`) or a pull request body (`--file -`) ends with a well-formed Next Steps procedure — numbered checklist, every step tagged HUMAN/AGENT/AUTOMATED, every human-only step named up front and described (`AI_WORKFLOW.md`, "Next Steps Procedure"; ADR-0005).
- `scripts/check_readme.sh`: Reference checker for the mechanical half of `DOCUMENTATION.md`'s README standard — fenced command blocks come with a supported-platforms statement and mention Windows and macOS (as supported or unsupported); `<details>` blocks have the blank lines the renderer needs, are not nested or left open, say what is inside, and hold no headings; a PowerShell or cmd Windows block uses no POSIX shell commands (a Git Bash block is a bash block). `--file` points it at `docs/SETUP.md` and friends.
- `scripts/next_steps_hook.sh`: Claude Code `SessionStart`/`Stop` hook (registered in `templates/.claude/settings.json` and this repository's `.claude/settings.json`). When a session that made commits tries to end without updating `docs/AGENT_HANDOFF.md`, with a malformed Next Steps procedure, or with a final reply that has no Next Steps section, it blocks the stop once and tells the agent what is missing.
- `scripts/check_session_summaries.sh`: Reference checker for the session log — every `docs/sessions/YYYY-MM-DD-<slug>.md` carries a title, a matching `**Date:**`, a non-empty `**Topics:**` line, and non-empty Request/Context/Decisions/Discoveries/Outcome/Open Questions sections, has no unanswered template prompt, and is linked from the index; `--base <ref>` also notes a diff that carries no summary. Warn by default, `--strict` to enforce.
- `scripts/find_sessions.sh`: Search helper for the session log — `find_sessions.sh <keyword>...` prints the summaries that mention every term (title and Topics matches first, then newest), so an agent can read what was asked, decided, and learned last time before planning.
- `scripts/build_session_index.sh`: Rebuilds the session log's index table (`docs/sessions/README.md`, "## Index") from the entries — date, title, and Topics line, newest first — so the index is generated, not hand-kept. `--check` fails when it is stale. Tested by `scripts/test_build_session_index.sh`.
- `scripts/check_skills.sh`: Reference checker that validates every `skills/*/SKILL.md` (front-matter name matches its directory, description present, referenced scripts exist).
- `scripts/test_checker_contract.sh`: Meta-test holding every `check_*.sh` to the shared checker contract (`--help`, exit `2` on a bad option, `--strict` where documented, executable bit, a paired negative-case suite, CI annotations). Every checker sources `scripts/lib/ci_annotations.sh` and emits `::warning::` / `::error::` under GitHub Actions.
- `scripts/bump_adopters.sh`: Fleet bump for step 9 of cutting a release — re-pins every adopter's `constitution/` submodule to the release commit, one branch and pull request per repository, idempotently.
- `scripts/add_instruction_rule.sh`: Adds one rule to every agent instruction file of a repository, after a whole list item, and names any file it could not place the rule in.
- `scripts/check_traceability.sh`: Reference checker that verifies every requirement ID has a verifying-test entry in the traceability matrix.
- `scripts/check_ots_inventory.sh`: Reference checker that cross-checks the dependencies declared in root-level manifests against the OTS software inventory (`docs/OTS_SOFTWARE.md`), so a dependency added without documentation is flagged in the same change.
- `scripts/check_compliance.sh`: Reference checker that verifies an adopting repository carries the expected governance files.
- `scripts/check_architecture.sh`: Reference checker that verifies source-code dependencies point inward per the Dependency Rule, using the layer table a project declares in `docs/ARCHITECTURE.md`. The one checker that inspects code structure rather than file presence — a repository can be fully compliant and still have its domain layer importing its database. Also reports advisory structural signals (oversized files, crowded directories) that never fail a build.
- `scripts/check_version_alignment.sh`: Reference checker that verifies adopter-facing Constitution version references match the pinned `constitution/VERSION`.
- `scripts/check_release_tag_alignment.sh`: Source-repo checker that verifies `VERSION`, the matching `v<VERSION>` tag, and `HEAD` stay aligned after a release.
- `scripts/check_constitution_freshness.sh`: Single-repository freshness check (the `audit_adopters.sh` companion for one repository instead of a fleet), run by the `.claude/settings.json` SessionStart hook so a Claude Code session flags a stale `constitution/` submodule immediately instead of waiting on CI or Dependabot.
- `scripts/run_declared_tests.sh`: Runs the test command an adopting repository declares in `docs/TEST_PLAN.md`, enforcing it in CI.
- `scripts/check_doc_freshness.sh`: Blunt CI tripwire that flags a pull request changing source files without touching README.md/CHANGELOG.md.
- `scripts/check_wiki_freshness.sh`: CI tripwire that flags a pull request adding or removing source files without touching the wiki that catalogues them — a higher bar than doc-freshness (modifications alone never trip it). See `docs/adr/0001-wiki-subsystem.md`.
- `scripts/check_wiki_links.sh`: Reference checker that verifies a wiki directory's internal integrity — flagging dangling `[[WikiLinks]]` (targets with no page) and orphan pages (linked by nothing). Resolves links by GitHub wiki rules; warns by default, `--strict` to fail.
- `scripts/measure_instruction_weight.sh`: On-demand meter (not a gate) that reports bytes, words, and estimated tokens for every document in the agent required-reading order — per document and in total, with an advisory `HEAVY` flag above ~8,000 estimated tokens. A reading bullet that scopes its read ("open items" for `TODO.md`; "the `Unreleased` section and the most recent release" for `CHANGELOG.md`) is measured as instructed, and a conditional one ("when the task touches …"; "read on demand") counts as 0, with the whole-file figure alongside and both totals at the end. The one hard failure is a reading list naming a file that does not exist. Motivated by `sources/summaries/articles/the-harness-is-the-thing.md`: instruction weight has a per-session cost, and it should be measured rather than trimmed by taste.
- `scripts/check_secrets.sh`: Sweeps tracked and untracked-but-not-gitignored files for secrets that should never reach a remote (credential-shaped filenames, high-confidence content patterns), and checks .gitignore coverage.
- `scripts/setup-machine.sh`: One-time, per-machine installer for the AI-agent toolchain the templates point at (Bun, gstack, goose, goosetown). Not invoked by `bootstrap.sh` — a machine is provisioned once, explicitly; a repository is bootstrapped by writing files only. Idempotent, skips anything already installed.
- `.github/workflows/release-tag-alignment.yml`: Source-repo release guard that runs `scripts/check_release_tag_alignment.sh` on every pushed `v*` tag, and can be re-run manually for a chosen ref.
- `.github/workflows/tests.yml`: Source-repo CI — the full test suite plus the self-governance checkers on every pull request and push to `main`.
- `docs/adr/`: The framework's own ADRs: 0001 (wiki subsystem), 0002 (compatibility policy — what "breaking" means for a governance framework), 0003 (the proportionate workflow for trivial changes). Changes to the Required Files, Required Workflow, checker contract, or compatibility policy require one (`DOCUMENTATION.md`, "ADR Triggers for the Framework Itself").

</details>

## Project Structure

<details>
<summary>Full project structure</summary>

```text
engineering-constitution/
├── CONSTITUTION.md                       ← Authoritative engineering principles (start here)
├── AI_WORKFLOW.md                        ← Required step-by-step AI agent workflow
├── INTEGRATION.md                        ← Submodule workflow, agent reading order, multi-tool setup
├── TESTING.md                            ← Testing expectations, coverage, CI enforcement
├── DOCUMENTATION.md                      ← Documentation requirements and README/CHANGELOG standards
├── SECURITY.md                           ← Security review standards
├── OPERATIONS.md                         ← Operations and infrastructure standards
├── ARCHITECTURE.md                       ← Architecture, ADR, and visual-diagram expectations
├── RELEASES.md                           ← Versioning, changelog, and release-cutting standards
├── TODO_GUIDELINES.md                    ← TODO.md structure and maintenance rules
├── KNOWLEDGE_SOURCES.md                  ← How to drop in reference sources under sources/
├── VERSION                               ← Single source of truth for the framework's version
├── README.md / TODO.md / CHANGELOG.md    ← This repository's own governance docs
├── AGENTS.md, CLAUDE.md, COPILOT_INSTRUCTIONS.md, ...  ← This repo's own agent instructions
│
├── templates/                            ← Files scripts/bootstrap.sh copies into adopting projects
│   ├── docs/                             ← docs/ templates (ARCHITECTURE, SETUP, TEST_PLAN, SESSION_PLAN, sessions/, ADR, ...)
│   ├── .claude/settings.json             ← Claude Code hooks (freshness at start, Next Steps + session summary at stop) + permissions deny list
│   └── .github/
│       ├── workflows/                    ← CI gate templates (version, compliance, tests, doc-freshness, wiki, ...), SHA-pinned
│       ├── agents/                       ← Solon, the Copilot custom agent
│       └── pull_request_template.md, CODEOWNERS, dependabot.yml
│
├── docs/                                 ← This repo's own governance docs (TEST_PLAN, ARCHITECTURE, OPERATIONS, ...)
│   ├── adr/                              ← Architecture Decision Records for the framework itself
│   └── sessions/                         ← The session log: one summary per session, plus its index and template
├── .github/                              ← This repo's own CI (tests, release-tag-alignment, wiki-sync), PR template, CODEOWNERS
├── scripts/                              ← bootstrap.sh plus every checker, auditor, and its tests
│   └── lib/                              ← Concern-scoped libraries sourced by bootstrap.sh
├── examples/                             ← A worked sample-project layout + OPERATIONS.example.md
├── sources/                              ← Book/reference sources distilled into agent-consumable summaries
├── skills/                               ← 28 built-in agent skills, including optional product discovery
├── mcp-server/                           ← MCP server exposing constitution docs/sources as resources
└── wiki/                                 ← This repo's own wiki (Home + Getting Started, Bootstrap Script, Governance Checkers, ...)
```

</details>

`INTEGRATION.md`'s "Project File Structure" section shows the mirror image of this: what an **adopting** project looks like once it pulls this repository in as a `constitution/` submodule.

## How It Works

![How It Works: engineering-constitution adoption flow](assets/diagrams/how-it-works.svg)

Every adopting project pulls this repository in as a read-only `constitution/` submodule, layers a small set of local files on top (agent entry points, tool-specific rule files, CI workflows), and lets AI agents and CI gates enforce the same standards documented here — see `INTEGRATION.md` for the full reading order and multi-tool setup.

Diagram source: `assets/diagrams/how-it-works.mmd` (see `assets/diagrams/README.md` to regenerate the SVG after editing it). It's a pre-rendered image rather than a live `mermaid` code block because GitHub's native mobile apps don't render Mermaid — only github.com in a browser does.

## Using It in Your IDE

You do not install anything "for the constitution." Open a bootstrapped
repository in **Visual Studio**, **VS Code**, or a **JetBrains IDE** and your
AI coding assistant (GitHub Copilot, Continue.dev, Cursor, …) automatically
reads the instruction files committed to the repo — chiefly `AGENTS.md`, plus
any tool-specific file such as `.github/copilot-instructions.md` — which point
it at the `constitution/` submodule. Visual Studio users also get **Solon**, a
constitution-aware GitHub Copilot custom agent.

See `INTEGRATION.md`, "Using the Constitution in Your IDE," for the per-IDE
setup steps and a one-line prompt to verify the constitution is actually loaded.
Adopting repositories carry the same guidance in their own `docs/HELP.md`.

## Version

Current version: 1.58.0

See `VERSION`.

## Getting Started

### Step 1: Publish This Repository

Publish this repository somewhere your projects can access it:

```bash
cd /path/to/engineering-constitution
git remote add origin <repository-url>
git push -u origin main
```

Use that `<repository-url>` in the bootstrap commands below.

### Step 2: Bootstrap a Project

Run the bootstrap script to set up the constitution in any Git repository:

```bash
./scripts/bootstrap.sh /path/to/project <repository-url>
```

The target project must already be a Git repository. Pass `--force` to overwrite previously generated files:

```bash
./scripts/bootstrap.sh --force /path/to/project <repository-url>
```

#### Choosing AI Tool Instruction Files

<details>
<summary>Which files each `--agents` key installs</summary>

By default, bootstrap installs **one** agent instruction file: `AGENTS.md`, the
cross-vendor standard that most tools read directly. Tools that hardcode their
own filename are opt-in, so an adopting repository does not carry instruction
files for tools nobody on the project uses:

```bash
# Just AGENTS.md (default)
./scripts/bootstrap.sh /path/to/project <repository-url>

# Add Claude Code and Cursor support
./scripts/bootstrap.sh --agents=claude,cursor /path/to/project <repository-url>

# Every vendor file (the pre-1.38.0 behavior)
./scripts/bootstrap.sh --agents=all /path/to/project <repository-url>
```

Supported keys: `claude`, `cursor`, `copilot`, `goose`, `openhands`,
`antigravity`, `continue`, `aider`, `generic`, `all`. Run
`./scripts/bootstrap.sh --help` for the files each one installs.

A default bootstrap adds 12 root entries instead of 24.

</details>

#### New Repository

<details>
<summary>Bootstrapping a brand-new repository</summary>

```bash
mkdir my-project
cd my-project
git init
cd /path/to/engineering-constitution
./scripts/bootstrap.sh /path/to/my-project <repository-url>
```

Customize the generated files (`README.md`, `TODO.md`, `CHANGELOG.md`, `docs/adr/0001-record-architecture-decisions.md`), then commit:

```bash
cd /path/to/my-project
git add .
git commit -m "Add Eric's engineering constitution"
```

</details>

#### Existing Repository

<details>
<summary>Bootstrapping an existing repository and merging the report</summary>

```bash
./scripts/bootstrap.sh /path/to/existing-project <repository-url>
```

The script adds the `constitution` submodule, creates missing governance files, and writes an adoption report to `.constitution-bootstrap/adoption-report.md`. Existing files are never overwritten by default — template copies are placed in `.constitution-bootstrap/templates/` for manual merging.

After running it:

1. Review `.constitution-bootstrap/adoption-report.md` for detected project context and recommended merge steps.
2. Merge any relevant template content into skipped files.
3. Customize generated placeholders.
4. Commit `.gitmodules`, the `constitution` submodule reference, generated files, and any merged changes.

</details>

### Adoption Badge

<details>
<summary>How the badge is added and refreshed</summary>

Every repository the bootstrap script touches gets a standardized adoption badge in its `README.md`:

```markdown
<!-- CONSTITUTION_START -->
[![Eric's Engineering Constitution](https://img.shields.io/badge/Eric's%20Engineering%20Constitution-Adopted-blue)](https://github.com/esanacore/engineering-constitution)
<!-- CONSTITUTION_END -->
```

The badge is managed between the `CONSTITUTION_START` / `CONSTITUTION_END` markers, so it is added to existing READMEs (after the first heading), refreshed in place when the constitution is updated, and never duplicated on re-runs. The badge link points at the bootstrap source when it is a public Git URL and falls back to the canonical repository otherwise.

</details>

### Manual Installation

<details>
<summary>Installing without the bootstrap script</summary>

If you prefer not to use the bootstrap script:

```bash
git submodule add <repository-url> constitution
cp constitution/templates/AGENTS.md AGENTS.md
cp constitution/templates/CLAUDE.md CLAUDE.md
# ...and so on for the other template files; see scripts/bootstrap.sh for the full list
```

</details>

## Adding Reference Sources to the Constitution

<details>
<summary>The five-step sources workflow</summary>

The constitution deliberately draws on named authoritative sources (see
`ARCHITECTURE.md`'s citations of *Clean Architecture* and *Design Patterns*)
rather than absorbing influence ad hoc. `sources/` is the drop-in location for
new books, papers, or long-form articles that could inform a future change,
and `KNOWLEDGE_SOURCES.md` is the full reference for this workflow — this is
the short version, for working in your own clone of this repository:

1. Drop the file (PDF/EPUB/DOCX/MD/TXT) into `sources/raw/` — gitignored, so
   it's never committed.
2. Run `bash scripts/check_source_summaries.sh scan` to see what's `NEW` or
   `CHANGED` and needs a summary.
3. Read the source and write a distilled summary at the mirrored path under
   `sources/summaries/`, following the template in `KNOWLEDGE_SOURCES.md`
   (Why This Matters, Key Takeaways, Where It Could Apply).
4. Mark it processed: `bash scripts/check_source_summaries.sh record
   <relative-path>`. This refuses to run until the summary actually exists.
5. **Promote the insight, if warranted.** Writing a summary does not itself
   change any constitution document — that's intentional, so influence is
   evaluated deliberately instead of absorbed automatically. If a summary's
   "Where It Could Apply" section points to a real gap, make a separate,
   normal edit to the relevant document (`CONSTITUTION.md`, `ARCHITECTURE.md`,
   `TESTING.md`, etc.), then update `CHANGELOG.md` and `TODO.md` per this
   repository's own Completion Checklist and cut a release per `RELEASES.md`
   once user-facing changes accumulate.

</details>

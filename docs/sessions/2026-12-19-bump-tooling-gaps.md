# Session: Fix the two bump-tooling gaps

- **Date:** 2026-12-19
- **Agent:** Claude Code (Claude Opus 5.5)
- **Branch / PR:** `feat/bump-tooling-gaps` (#127), then `fix/rule-helper-tabs-and-links`
- **Topics:** bump_adopters.sh, regenerate, manifest, patients-served, add_instruction_rule.sh, instruction files, instruction_files.sh, instruction_rule.awk, fleet bump, drawings rule
- **Related:** [Guided manual trials and 1.58.0](2026-12-18-guided-manual-trials.md), [Release 1.57.0](2026-12-13-release-1-57-0.md)

## Request

After the 1.58.0 rollout the maintainer asked for the two bump-tooling gaps
to be fixed: manifest regeneration in `bump_adopters.sh`, and a tested
helper that adds a rule to the instruction files.

## Context

- `patients-served` keeps a manifest of checksums. Every bump that rewrote
  its version references left the manifest stale until someone ran its
  generator by hand (1.57.0 and 1.58.0).
- The 1.56.0 and 1.57.0 rollouts each used a throwaway script to add a rule.
  The 1.57.0 one skipped files silently and split a wrapped sentence.

## Decisions

- **Agent:** the regenerate command is named on the maintainer's fleet list,
  not in the adopter. The bump runs with the maintainer's access, so it
  should run only commands they wrote down. Rejected: a script at a fixed
  path in each adopter, and guessing from file names.
- **Agent:** only tracked files the command changes are committed. New files
  are named and left out, so a cache directory cannot reach an adopter.
- **Agent:** the rule helper never guesses. No matching list item means
  `MANUAL` and exit status 1, because silent skipping was the old failure.
- **Agent:** it does not edit `.github/agents/`, `.aider.conf.yml`, or
  `.continue/config.json`, which hold prose, comments, and JSON.
- **Agent:** plain awk and bash, as in the other scripts; no new dependency.

## Discoveries

- Replaying the 1.57.0 drawings rule on 29 adopters as they stood before it:
  157 of 174 edited files came out byte-identical to what was merged. Of
  the other 17, nine had the rule at a different place in the file, two
  differed only by the version number, one only by a label, and five were
  files the 1.57.0 rollout had missed.
- Five files in three adopters still lack the drawings rule today
  (`TODO.md`).
- The first version of the helper dropped a file's final newline. The tests
  caught it, along with a line-ending case.

## Outcome

- `scripts/bump_adopters.sh` supports `regenerate: <command>`, with two new
  test cases. On a local copy of `patients-served` the bump refreshed both
  manifest files and that repository's strict validation passed.
- `scripts/add_instruction_rule.sh`, `scripts/lib/instruction_rule.awk`, and
  an 11-case suite. The file list moved to
  `scripts/lib/instruction_files.sh`, shared with
  `check_instruction_templates.sh`.
- Merged as #127. Review then found two defects in the helper: items
  indented with tabs could be split from their children, and `--dry-run`
  reported a link as `MANUAL` when a real run would not. Both are fixed on
  `fix/rule-helper-tabs-and-links`, with tests that fail on the old code.
- With the maintainer's approval, `patients-served` has its `regenerate:`
  command on the fleet list. Pull requests that added the drawings rule to
  the five files were opened and then closed unmerged, because the
  maintainer decided the plate is optional.

## Open Questions

- Should the next rollout that adds a rule run the helper from
  `bump_adopters.sh` itself, so the pin and the rule share one commit?

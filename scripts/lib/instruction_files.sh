# shellcheck shell=bash
# The agent instruction files the constitution knows about, relative to a
# repository root. Sourced by check_instruction_templates.sh (which checks
# that they agree) and add_instruction_rule.sh (which adds a rule to them), so
# the two cannot disagree about which files exist.

# shellcheck disable=SC2034  # used by the scripts that source this file
instruction_files=(
  AGENTS.md
  CLAUDE.md
  COPILOT_INSTRUCTIONS.md
  .cursorrules
  .cursor/rules/project.mdc
  .continue/config.json
  .aider.conf.yml
  .project-rules.md
  .agent-instructions.md
  .goosehints
  .openhands_instructions
  .antigravity/instructions.md
  .github/copilot-instructions.md
  .github/agents/solon.agent.md
  SYSTEM_PROMPT.md
  docs/SYSTEM_PROMPT.md
  CONTRIBUTING.md
  .github/CONTRIBUTING.md
  HELP.md
  docs/HELP.md
)

#!/usr/bin/env bash
set -euo pipefail

# Add one rule to every agent instruction file of a repository.
#
# Why it exists: a new standard usually adds a line to AGENTS.md, CLAUDE.md,
# and up to 18 other files, in every adopter. The 1.56.0 and 1.57.0 rollouts
# each used a throwaway script; the second one silently skipped files it
# should have edited, and split a sentence by inserting inside a wrapped
# bullet. This one works on whole list items and names every file it could
# not place the rule in.
#
# Exit status:
#   0  every instruction file found carries the rule
#   1  at least one file needs the rule added by hand
#   2  usage or input error

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/instruction_files.sh
. "$script_dir/lib/instruction_files.sh"

usage() {
  cat <<'USAGE'
Usage:
  add_instruction_rule.sh --rule <text> --after <phrase> [options] [directory]

Description:
  Add a rule, as one list item, to each agent instruction file in a
  repository (the files check_instruction_templates.sh knows about). The rule
  goes after the whole list item that contains <phrase>, including its
  wrapped lines and nested items. It takes that item's marker and indent; a
  numbered list is renumbered from there on.

  A file that already carries the rule is left alone, so a second run changes
  nothing. A file with no matching item is never guessed at: it is reported
  as MANUAL, and the exit status is 1.

Arguments:
  directory         Repository root. Default: current directory.

Required:
  --rule <text>     The rule, on one line, without a list marker or label.
  --after <phrase>  Insert after the list item containing this phrase.
                    Repeatable: the first phrase found in a file is used, so
                    give a fallback for files that lack the usual neighbor.
                    Case and line wrapping are ignored.

Options:
  --label <text>    Label for files whose items read "**Label**: text".
                    Without it, such a file is reported as MANUAL.
  --marker <text>   Phrase that means the rule is already there. Default: the
                    rule up to its first " — ", or the whole rule.
  --dry-run         Report what would change and write nothing.
  -h, --help        Show this help.

Per-file outcomes:
  ADDED    the rule was inserted (or would be, with --dry-run)
  PRESENT  the file already carries the rule
  MANUAL   add it by hand; the reason is given. Always the outcome for
           .github/agents/*, .aider.conf.yml, and .continue/config.json when
           they lack the rule: they hold prose, comments, and JSON, not lists.

Example:
  bash scripts/add_instruction_rule.sh \
    --label "Drawings" \
    --rule 'Keep the drawings current — update the plate with the change.' \
    --after "Keep the demo page current" --after "Next Steps procedure" \
    ../my-project
USAGE
}

rule=""; label=""; marker=""; after=""; dir=""; dry_run=false
need() { [ "$1" -ge 2 ] || { echo "$2 requires a value" >&2; exit 2; }; }
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --rule) need "$#" "$1"; rule=$2; shift 2 ;;
    --rule=*) rule=${1#--rule=}; shift ;;
    --label) need "$#" "$1"; label=$2; shift 2 ;;
    --label=*) label=${1#--label=}; shift ;;
    --marker) need "$#" "$1"; marker=$2; shift 2 ;;
    --marker=*) marker=${1#--marker=}; shift ;;
    --after) need "$#" "$1"; after="$after$2"$'\n'; shift 2 ;;
    --after=*) after="$after${1#--after=}"$'\n'; shift ;;
    --dry-run) dry_run=true; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) [ -z "$dir" ] || { echo "Unexpected extra argument: $1" >&2; exit 2; }; dir=$1; shift ;;
  esac
done

[ -n "$rule" ] || { echo "--rule is required" >&2; usage >&2; exit 2; }
[ -n "$(printf '%s' "$after" | tr -d '[:space:]')" ] || { echo "--after is required" >&2; usage >&2; exit 2; }
case "$rule" in
  *$'\n'*) echo "--rule must be one line" >&2; exit 2 ;;
  '- '*|'* '*|'+ '*) echo "--rule must not start with a list marker" >&2; exit 2 ;;
esac
marker=${marker:-${rule%% — *}}
dir=${dir:-.}
[ -d "$dir" ] || { echo "Directory not found: $dir" >&2; exit 2; }
dir=$(CDPATH= cd -- "$dir" && pwd)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# place <file>: write the new text to $tmp/new and the outcome to $tmp/status.
place() {
  local final_newline=0
  [ -n "$(tail -c 1 "$1")" ] || final_newline=1
  RULE=$rule LABEL=$label MARKER=$marker AFTER=$after \
    awk -v status="$tmp/status" -v final_newline="$final_newline" -f "$script_dir/lib/instruction_rule.awk" "$1" > "$tmp/new"
}

# carries_rule <file>: for files that are not lists. Comment signs at the start
# of a line and line wrapping are ignored.
carries_rule() {
  # Captured rather than piped into `grep -q`, which can stop reading early
  # and fail the pipeline under pipefail although it found a match.
  local text wanted
  text=$(sed -E 's/^[[:space:]]*#+[[:space:]]?//' "$1" | tr '\r\n\t' '   ' | tr -s ' ' | tr '[:upper:]' '[:lower:]')
  wanted=$(printf '%s' "$marker" | tr -s ' \t' ' ' | tr '[:upper:]' '[:lower:]')
  case "$text" in *"$wanted"*) return 0 ;; *) return 1 ;; esac
}

echo "Adding a rule to the instruction files under $dir"
echo "Rule: $marker"
[ "$dry_run" = "false" ] || echo "DRY RUN: nothing will be written."
echo

found=0; added=0; present=0; manual=0
report_manual() { echo "  MANUAL   $1: $2"; manual=$((manual + 1)); }
report_present() { echo "  PRESENT  $1"; present=$((present + 1)); }

links=(); edited=()
for rel in "${instruction_files[@]}"; do
  file="$dir/$rel"
  [ -f "$file" ] || continue
  found=$((found + 1))
  # A link is judged after the files: its target is usually one of them.
  if [ -L "$file" ]; then links+=("$rel"); continue; fi

  case "$rel" in
    .github/agents/*|.aider.conf.yml|.continue/config.json)
      if carries_rule "$file"; then report_present "$rel"; else report_manual "$rel" "not a list of rules"; fi
      continue ;;
  esac

  : > "$tmp/status"
  place "$file" || { echo "Could not process $file" >&2; exit 2; }
  read -r outcome at renumbered < "$tmp/status" || true
  case "$outcome" in
    PRESENT) report_present "$rel" ;;
    ADDED)
      note=""
      [ "$renumbered" = "0" ] || note=" ($renumbered later item(s) renumbered; check text that cites them by number)"
      # Written through the existing file, which keeps its mode.
      [ "$dry_run" = "true" ] || cat "$tmp/new" > "$file"
      echo "  ADDED    $rel:$at$note"; added=$((added + 1)); edited+=("$file") ;;
    NO_PLACE) report_manual "$rel" "no list item contains an --after phrase" ;;
    NO_LABEL) report_manual "$rel" "its items carry labels; pass --label" ;;
    *) echo "Could not process $file" >&2; exit 2 ;;
  esac
done

for rel in ${links[@]+"${links[@]}"}; do
  through=false
  for file in ${edited[@]+"${edited[@]}"}; do [ ! "$dir/$rel" -ef "$file" ] || through=true; done
  # With --dry-run the target does not carry the rule yet, but it would.
  if [ "$through" = "true" ] || carries_rule "$dir/$rel"; then report_present "$rel"
  else report_manual "$rel" "a symbolic link; add the rule to its target"; fi
done

echo
[ "$found" -gt 0 ] || { echo "No instruction files found under $dir; nothing to do."; exit 0; }
echo "Summary: $added added, $present already present, $manual to do by hand."
[ "$manual" -eq 0 ] || exit 1

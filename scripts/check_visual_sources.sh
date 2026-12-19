#!/usr/bin/env bash
set -euo pipefail

# GitHub Actions annotations (a no-op everywhere else); see scripts/lib/ci_annotations.sh.
if [ -f "$(dirname -- "$0")/lib/ci_annotations.sh" ]; then
  # shellcheck source=lib/ci_annotations.sh
  . "$(dirname -- "$0")/lib/ci_annotations.sh"
else
  ci_annotate() { :; }
fi

# Verify that the optional project visuals in docs/visuals/ are backed by
# project files (DOCUMENTATION.md, "Project Visuals"; ADR-0010). A diagram
# drawn from memory looks exactly like one drawn from data; a Sources table
# that a script can follow is what tells them apart.
#
# What is checked, for every docs/visuals/*.md that shows a visual:
#   sources    The page has no Sources table.
#   missing    A source names a file that does not exist.
#   text       A source names text that its file does not contain.
#   shown      A row names something the visual does not show.
#   unsourced  A flowchart node has no row in the Sources table.
#   image      The page links a local image that does not exist.
#   stale      A page written by project_facts.sh no longer matches the files.
#
# Whether the arrows are right, and whether the picture answers the reader's
# question, stays with human review.
#
# Exit status:
#   0  no findings (or, without --strict, findings were warnings), or no visuals
#   1  at least one finding and --strict was passed
#   2  usage or input error

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

usage() {
  cat <<'USAGE'
Usage:
  check_visual_sources.sh [--strict] [project-root]

Description:
  Check that every visual in <project-root>/docs/visuals is backed by project
  files. Visuals are optional; with none there is nothing to verify. Each
  page that shows one carries a "Sources" table:

    | Shown  | Source                              |
    | ------ | ----------------------------------- |
    | domain | `docs/ARCHITECTURE.md` `src/domain` |
    | export | planned                             |

  Shown is the first line of what the visual says. Source is a file, from the
  repository root, and optionally text that file must contain. Something not
  built yet has the source "planned". Every node of a Mermaid flowchart needs
  a row; for other Mermaid diagrams and for images, the rows given are
  checked. A page written by project_facts.sh must also be current.

Arguments:
  project-root   Repository root. Default: current directory.

Options:
  --strict    Treat findings as failures instead of warnings.
  -h, --help  Show this help.
USAGE
}

strict=false; root=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --strict) strict=true; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) [ -z "$root" ] || { echo "Unexpected extra argument: $1" >&2; exit 2; }; root=$1; shift ;;
  esac
done
root=${root:-.}
[ -d "$root" ] || { echo "Project root not found or not a directory: $root" >&2; exit 2; }
root=$(CDPATH= cd -- "$root" && pwd)
dir="$root/docs/visuals"
[ -d "$dir" ] || { echo "No docs/visuals at the repository root; nothing to verify."; exit 0; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tab=$(printf '\t')

echo "Project visuals check: docs/visuals"
echo
findings=0; pages=0
report() { echo "  PROBLEM  $rel: $1: $2"; findings=$((findings + 1)); }

for file in "$dir"/*.md; do
  [ -f "$file" ] || continue
  rel=${file#"$root"/}
  awk -f "$script_dir/lib/visual_sources.awk" "$file" > "$tmp/records"
  grep -qE "^(MERMAID|IMAGE)" "$tmp/records" || continue
  pages=$((pages + 1)); before=$findings

  # Everything the page's visuals say. A picture made of pixels says nothing.
  readable=true
  sed -n "s/^TEXT$tab//p" "$tmp/records" > "$tmp/says"
  while IFS= read -r target; do
    [ -n "$target" ] || continue
    case "$target" in http://*|https://*|//*) report image "loads from the network: $target"; readable=false; continue ;; esac
    target=${target%%#*}
    if [ ! -f "$dir/$target" ]; then report image "missing: $target"; readable=false; continue; fi
    case "$target" in *.svg|*.SVG) cat "$dir/$target" >> "$tmp/says" ;; *) readable=false ;; esac
  done < <(sed -n "s/^IMAGE$tab//p" "$tmp/records")

  if ! grep -q "^ROW" "$tmp/records"; then
    report sources "no Sources table says where this comes from"
    continue
  fi

  : > "$tmp/shown"
  while IFS= read -r record; do
    record=${record#ROW"$tab"}
    shown=${record%%"$tab"*}; record=${record#*"$tab"}
    source=${record%%"$tab"*}; text=${record#*"$tab"}
    printf '%s\n' "$shown" >> "$tmp/shown"
    if [ "$readable" = "true" ] && ! grep -qF -- "$(printf '%s' "$shown" | sed 's/"/#quot;/g')" "$tmp/says" && ! grep -qF -- "$shown" "$tmp/says"; then
      report shown "\"$shown\" is in the Sources table but not in the visual"
    fi
    [ "$source" != "planned" ] || continue
    source=$(printf '%s' "$source" | sed -E 's/:[0-9]+$//')
    case "$source" in
      ''|/*|*..*) report missing "\"$shown\" has no usable source (a path from the repository root, or planned)"; continue ;;
    esac
    if [ ! -e "$root/$source" ]; then report missing "\"$shown\" comes from $source, which does not exist"
    elif [ -n "$text" ] && ! { [ -f "$root/$source" ] && grep -qF -- "$text" "$root/$source"; }; then
      report text "\"$shown\" comes from $source, which does not contain \"$text\""
    fi
  done < <(grep "^ROW" "$tmp/records")

  while IFS= read -r name; do
    [ -n "$name" ] || continue
    grep -qxF -- "$name" "$tmp/shown" || report unsourced "\"$name\" is drawn but has no row in the Sources table"
  done < <(sed -n "s/^LABEL$tab//p" "$tmp/records" | LC_ALL=C sort)

  if grep -q "^GENERATED" "$tmp/records" && ! "$script_dir/project_facts.sh" --check "$rel" "$root" >/dev/null 2>&1; then
    report stale "the project's files have changed; run project_facts.sh --output $rel"
  fi
  [ "$findings" -gt "$before" ] || echo "  OK       $rel"
done

echo
if [ "$pages" -eq 0 ]; then echo "No visuals in docs/visuals; nothing to verify."; exit 0; fi
if [ "$findings" -eq 0 ]; then echo "$pages page(s) of visuals backed by project files."; exit 0; fi
echo "$findings finding(s) against DOCUMENTATION.md's \"Project Visuals\" standard."
if [ "$strict" = "true" ]; then
  echo "FAIL: visuals are not backed by project files (--strict)."
  ci_annotate error "check_visual_sources.sh: $findings finding(s) in docs/visuals"
  exit 1
fi
echo "WARN: visuals are not backed by project files (pass --strict to enforce)."
ci_annotate warning "check_visual_sources.sh: $findings finding(s) in docs/visuals (pass --strict to enforce)"
exit 0

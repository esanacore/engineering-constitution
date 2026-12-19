#!/usr/bin/env bash
set -euo pipefail

# Read what a project already records about itself, so a picture of it can be
# drawn from data rather than from memory. Used by skills/project-visuals.
#
# Reads only files the constitution already asks for or that tools already
# use: the Layer Boundaries table, compose files, the traceability matrix, the
# OTS inventory, workflows, CAD files, and the tracked top-level directories.
# It infers nothing: what is not written down is not reported.
#
# Exit status:
#   0  facts printed, or the page was written or is current
#   1  --check: the page is missing or out of date; or nothing to draw
#   2  usage or input error

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/architecture_layers.sh
. "$script_dir/lib/architecture_layers.sh"

usage() {
  cat <<'USAGE'
Usage:
  project_facts.sh [project-root]
  project_facts.sh --mermaid [project-root]
  project_facts.sh --output <file> [project-root]
  project_facts.sh --check <file> [project-root]

Description:
  Print facts a project records about itself, one per line and separated by
  tabs: kind, name, detail, source (path:line).

    layer        a row of the Layer Boundaries table in docs/ARCHITECTURE.md
    layer-dep    one layer that another may depend on
    layer-missing  a declared layer whose path does not exist
    service      a service in a compose file (root or one directory down)
    service-dep  a depends_on entry
    requirement  a row of docs/REQUIREMENTS_TRACEABILITY.md, with its status
    ots          a row of docs/OTS_SOFTWARE.md
    workflow     a GitHub Actions workflow
    cad          a CAD file
    part         a top-level directory, with its number of files

  With --mermaid, print a Markdown page with Mermaid diagrams of the layers,
  the services, and the requirements by status, each with a Sources table
  that check_visual_sources.sh can verify. Facts with no diagram of their own
  are left for a person or an agent to use.

Options:
  --mermaid        Print the page of diagrams instead of the facts.
  --output <file>  Write that page to <file> (relative to the project root).
  --check <file>   Exit 1 if <file> differs from what would be written now.
  -h, --help       Show this help.
USAGE
}

mode=facts; page=""; root=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --mermaid) mode=mermaid; shift ;;
    --output|--check)
      [ "$#" -ge 2 ] || { echo "$1 requires a value" >&2; exit 2; }
      mode=${1#--}; page=$2; shift 2 ;;
    --output=*|--check=*) mode=${1%%=*}; mode=${mode#--}; page=${1#*=}; shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) [ -z "$root" ] || { echo "Unexpected extra argument: $1" >&2; exit 2; }; root=$1; shift ;;
  esac
done
root=${root:-.}
[ -d "$root" ] || { echo "Project root not found or not a directory: $root" >&2; exit 2; }
cd -- "$root"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Files of this project only: not the constitution, not vendored code.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -c core.quotePath=false ls-files --cached --others --exclude-standard
else
  find . -name .git -prune -o -type f -print | sed 's|^\./||'
fi | grep -vE '(^|/)(constitution|node_modules|vendor|\.venv|dist|build)(/|$)' | LC_ALL=C sort -u > "$tmp/files" || true

# Cells of a Markdown table row: c[1..n], trimmed, without backticks or bold.
cells='function cells(row,  i) {
  sub(/^[ \t]*\|/, "", row); sub(/\|[ \t]*$/, "", row); n = split(row, c, "|")
  for (i = 1; i <= n; i++) { gsub(/`|\*\*/, "", c[i]); gsub(/^[ \t]+|[ \t]+$/, "", c[i]) }
  return n
}'

# A document with HTML comments and fenced code blanked out, line for line:
# what they hold is an example, not a fact.
facts_only() {
  awk '
    { sub(/\r$/, "") }
    # A fence ends at a line of the same marks, at least as many, and no more.
    function marks(s) { sub(/^[ \t]*/, "", s); match(s, /^(`+|~+)/); return RLENGTH < 3 ? "" : substr(s, 1, RLENGTH) }
    { mark = marks($0) }
    fence != "" { if (index(mark, fence) == 1 && $0 ~ /^[ \t]*(`+|~+)[ \t]*$/) fence = ""; print ""; next }
    !comment && mark != "" { fence = mark; print ""; next }
    {
      out = ""; rest = $0
      while (rest != "") {
        if (comment) { at = index(rest, "-->"); if (!at) break; rest = substr(rest, at + 3); comment = 0 }
        else { at = index(rest, "<!--"); if (!at) { out = out rest; break }
          head = substr(rest, 1, at - 1); ticks = out head
          # Inside inline code it is text, not a comment.
          if (gsub(/`/, "", ticks) % 2) { out = out head "<!--"; rest = substr(rest, at + 4); continue }
          out = out head; rest = substr(rest, at + 4); comment = 1 }
      }
      print out
    }' "$1"
}

layer_facts() {
  [ -f docs/ARCHITECTURE.md ] || return 0
  architecture_doc="$tmp/architecture.md"
  facts_only docs/ARCHITECTURE.md > "$architecture_doc"
  layer_records=$(parse_layer_table)
  [ -n "$layer_records" ] || return 0
  printf '%s\n' "$layer_records" > "$tmp/layers"
  awk -v doc=docs/ARCHITECTURE.md "$cells"'
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    # First the rows the architecture checker reads, then their line numbers.
    FNR == NR { split($0, r, "|"); name[++count] = trim(r[1]); path[count] = trim(r[2]); deps[count] = r[3]; known[name[count]] = 1; if (tolower(name[count]) == "none") count--; next }
    tolower($0) ~ /^#+[ \t]*layer boundaries[ \t]*$/ { intable = 1; next }
    intable && /^#+[ \t]/ { intable = 0 }
    intable && /^[ \t]*\|/ { cells($0); if (!(c[1] in at)) at[c[1]] = FNR }
    END {
      for (i = 1; i <= count; i++) {
        printf "layer\t%s\t%s\t%s:%d\n", name[i], path[i], doc, at[name[i]]
        m = split(deps[i], d, ",")
        for (j = 1; j <= m; j++) {
          x = trim(d[j])
          if (x in known && x != name[i]) printf "layer-dep\t%s\t%s\t%s:%d\n", name[i], x, doc, at[name[i]]
        }
      }
    }' "$tmp/layers" "$architecture_doc" > "$tmp/layer-facts"
  cat "$tmp/layer-facts"
  while IFS=$'\t' read -r kind name path source; do
    [ "$kind" = "layer" ] && [ ! -e "$path" ] || continue
    printf 'layer-missing\t%s\t%s\t%s\n' "$name" "$path" "$source"
  done < "$tmp/layer-facts"
}

service_facts() {
  { grep -E '^([^/]+/)?(docker-)?compose([.-][^/]*)?\.ya?ml$' "$tmp/files" || true; } | while IFS= read -r file; do
    awk -v file="$file" '
      function unquote(s) { sub(/[ \t]+#.*$/, "", s); gsub(/["\047\r]/, "", s); gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
      function dep(x) { x = unquote(x); sub(/[ \t]*:.*$/, "", x); if (x != "") printf "service-dep\t%s\t%s\t%s:%d\n", service, x, file, FNR }
      # The names in [a, b] or {a: {...}, b: {...}}, whatever is nested in them.
      function flow(s,  i, ch, depth, name) {
        for (i = 1; i <= length(s); i++) {
          ch = substr(s, i, 1)
          if (ch ~ /[]}]/) depth--
          if (depth == 1 && ch == "," || !depth) { dep(name); name = "" }
          else if (depth == 1) name = name ch
          if (ch ~ /[[{]/) depth++
        }
      }
      function open(s) { return gsub(/[[{]/, "", s) - gsub(/[]}]/, "", s) }
      { sub(/\r$/, "") }
      /^[ \t]*(#|$)/ { next }
      # A flow value may run over several lines.
      pending != "" { sub(/[ \t]+#.*$/, ""); pending = pending " " $0; if (open(pending) <= 0) { flow(pending); pending = "" } next }
      { match($0, /^ */); ind = RLENGTH }
      ind == 0 { inside = ($0 ~ /^services:/); level = 0; service = ""; waiting = 0; next }
      !inside { next }
      !level { level = ind }
      ind == level {
        service = $0; sub(/:.*/, "", service); service = unquote(service); waiting = 0
        printf "service\t%s\t%s\t%s:%d\n", service, file, file, FNR; next
      }
      waiting && ind < key || waiting && ind == key && $0 !~ /^ *-/ { waiting = 0 }
      !waiting && $0 ~ /^ *depends_on:/ {
        rest = $0; sub(/^ *depends_on:/, "", rest); rest = unquote(rest)
        if (rest ~ /^[[{]/) { if (open(rest) > 0) pending = rest; else flow(rest) }
        else { waiting = 1; key = ind; item = 0 }
        next
      }
      waiting && /^ *-/ { x = $0; sub(/^ *-/, "", x); dep(x); next }
      waiting { if (!item) item = ind; if (ind == item) { x = $0; sub(/:.*/, "", x); dep(x) } }
    ' "$file"
  done
}

table_facts() { # table_facts <kind> <file> <id pattern> <column heading for the detail>
  [ -f "$2" ] || return 0
  facts_only "$2" > "$tmp/table.md"
  awk -v kind="$1" -v file="$2" -v id="$3" -v want="$4" "$cells"'
    # A blank line or a note may split a table, so only a heading or another
    # header row ends it.
    /^#/ { col = 0 }
    !/^[ \t]*\|/ { next }
    {
      cells($0)
      if (c[1] !~ id) {
        if (c[1] !~ /^:?-+:?$/) { col = 0; for (i = 1; i <= n; i++) if (tolower(c[i]) == want) col = i }
        next
      }
      if (!col || c[col] == "" || c[col] ~ /[<>]/ || c[2] ~ /^</ || seen[c[1]]++) next
      printf "%s\t%s\t%s\t%s:%d\n", kind, c[1], c[col], file, FNR
    }' "$tmp/table.md"
}

{
  layer_facts
  service_facts
  table_facts requirement docs/REQUIREMENTS_TRACEABILITY.md '^[A-Z][A-Z0-9-]*-[0-9]+$' status
  table_facts ots docs/OTS_SOFTWARE.md '^OTS-[0-9]+$' name
  sed -n 's|^\.github/workflows/\([^/]*\)\.ya\{0,1\}ml$|workflow	\1	GitHub Actions	&:1|p' "$tmp/files"
  { grep -iE '\.(scad|step|stp|stl|3mf|fcstd|f3d|sldprt|sldasm|ipt|iam|kicad_pcb|kicad_sch)$' "$tmp/files" || true; } \
    | awk '{ n = $0; sub(/.*\//, "", n); e = n; sub(/.*\./, "", e); printf "cad\t%s\t%s\t%s:1\n", n, tolower(e), $0 }'
  awk -F/ 'NF > 1 && $1 !~ /^\./ { files[$1]++ } END { for (d in files) printf "part\t%s\t%d file(s)\t%s:0\n", d, files[d], d }' "$tmp/files" | LC_ALL=C sort
} > "$tmp/facts"

if [ "$mode" = "facts" ]; then
  if [ ! -s "$tmp/facts" ]; then echo "No facts found under $(pwd)." >&2; exit 1; fi
  # A directory has no line number.
  sed 's/:0$//' "$tmp/facts"
  exit 0
fi

awk -F'\t' '
  function label(s) { gsub(/"/, "#quot;", s); return s }
  function path_of(s) { sub(/:[0-9]+$/, "", s); return s }
  function sources() { print "```\n\n**Sources**\n\n| Shown | Source |\n| --- | --- |" }
  # The plain part of a status: "Verified (bench, 2026-10-01)" is "Verified".
  function plain(s) { sub(/[ \t]*([(;:,.]|—|–| - ).*$/, "", s); return s == "" ? "Other" : s }
  $1 == "layer" { layer[++layers] = $2; detail[layers] = $3; lid[$2] = "L" layers; lsrc[layers] = path_of($4) }
  $1 == "layer-missing" { gone[$2] = 1; missing = 1 }
  $1 == "layer-dep" { ldep[++ldeps] = $2 "\t" $3 }
  $1 == "service" { if (!($3 in fileno)) { fileno[$3] = ++composes; compose[composes] = $3 } svc[++svcs] = $2; sfile[svcs] = $3; sid[$3, $2] = "S" svcs }
  $1 == "service-dep" { sdep[++sdeps] = $2 "\t" $3 "\t" path_of($4) }
  $1 == "requirement" { k = plain($3); if (!(k in total)) order[++statuses] = k; total[k]++; rsrc = path_of($4) }
  END {
    if (!layers && !svcs && !statuses) exit 3
    print "# Project Visuals\n"
    print "<!-- Generated by constitution project_facts.sh from the files named under Sources. Do not edit: change those files and run it again with --output. -->\n"
    print "Drawn from the project'"'"'s own files, named under each diagram."
    if (layers) {
      print "\n## Layers\n\nAn arrow points from a layer to one it may depend on." (missing ? " A dashed layer is declared, but its path does not exist." : "") "\n\n```mermaid\nflowchart TD"
      for (i = layers; i >= 1; i--) printf "  L%d[\"%s<br/>%s%s\"]%s\n", i, label(layer[i]), label(detail[i]), (layer[i] in gone) ? "<br/>not in the repository" : "", (layer[i] in gone) ? ":::missing" : ""
      if (missing) print "  classDef missing stroke-dasharray: 5 5"
      for (i = 1; i <= ldeps; i++) { split(ldep[i], p, "\t"); printf "  %s --> %s\n", lid[p[1]], lid[p[2]] }
      sources()
      for (i = 1; i <= layers; i++) printf "| %s | `%s` `%s` |\n", layer[i], lsrc[i], detail[i]
    }
    for (f = 1; f <= composes; f++) {
      printf "\n## Services in `%s`\n\nAn arrow points from a service to one it waits for.\n\n```mermaid\nflowchart LR\n", compose[f]
      for (i = 1; i <= svcs; i++) if (sfile[i] == compose[f]) printf "  S%d[\"%s\"]\n", i, label(svc[i])
      for (i = 1; i <= sdeps; i++) { split(sdep[i], p, "\t"); if (p[3] == compose[f] && (p[3] SUBSEP p[2]) in sid) printf "  %s --> %s\n", sid[p[3], p[1]], sid[p[3], p[2]] }
      sources()
      for (i = 1; i <= svcs; i++) if (sfile[i] == compose[f]) printf "| %s | `%s` `%s` |\n", svc[i], compose[f], svc[i]
    }
    if (statuses) {
      print "\n## Requirements by status\n\n```mermaid\npie showData"
      for (i = 1; i <= statuses; i++) printf "  \"%s\" : %d\n", label(order[i]), total[order[i]]
      sources()
      for (i = 1; i <= statuses; i++) printf "| %s | `%s` `%s` |\n", order[i], rsrc, order[i]
    }
  }' "$tmp/facts" > "$tmp/page" || {
    echo "Nothing to draw: no Layer Boundaries table, compose file, or requirement with a status. Run without --mermaid for the other facts." >&2; exit 1; }

case "$mode" in
  mermaid) cat "$tmp/page" ;;
  output) mkdir -p "$(dirname -- "$page")"; cat "$tmp/page" > "$page"; echo "Wrote $page" ;;
  check)
    [ -f "$page" ] || { echo "$page does not exist; write it with --output $page" >&2; exit 1; }
    if tr -d '\r' < "$page" | cmp -s - "$tmp/page"; then echo "$page is current."
    else echo "$page is out of date; run project_facts.sh --output $page" >&2; exit 1; fi ;;
esac

#!/usr/bin/env bash
set -euo pipefail

# Tests for scripts/check_visual_sources.sh: each way a picture can claim a
# source it does not have must be reported.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
checker="$script_dir/check_visual_sources.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $1"; exit 1; }

make_repo() { # make_repo <name> <page>
  root="$tmp/$1"; mkdir -p "$root/docs/visuals" "$root/src"
  echo 'def export(): pass' > "$root/src/api.py"
  printf '%s\n' "$2" > "$root/docs/visuals/flow.md"
}
expect() { # expect <finding> <description>: reported in warn mode; --strict fails
  local status=0 out
  out=$("$checker" "$root") || status=$?
  [ "$status" -eq 0 ] || { echo "$out"; fail "$2: warn mode exited $status"; }
  grep -qF -- "$1" <<< "$out" || { echo "$out"; fail "$2: expected '$1'"; }
  status=0; "$checker" --strict "$root" >/dev/null || status=$?
  [ "$status" -eq 1 ] || fail "$2: --strict exited $status, expected 1"
}
clean() { local out; out=$("$checker" --strict "$root") || { echo "$out"; fail "$1"; }; }
fence='```'
page() { # page <diagram> <rows>
  printf '%s\n' "# Flow" "" "${fence}mermaid" "$1" "$fence" "" "**Sources**" "" "| Shown | Source |" "| --- | --- |" "$2"
}
good_rows='| API | `src/api.py` `def export` |
| Store | `src` |
| Export | planned |'

echo "Test 1: nothing to verify without docs/visuals, or without a visual in it"
mkdir -p "$tmp/none"; "$checker" --strict "$tmp/none" | grep 'nothing to verify' >/dev/null || fail "no docs/visuals"
make_repo prose "# Notes only"; "$checker" --strict "$root" | grep 'nothing to verify' >/dev/null || fail "a page with no visual"
echo "PASS"

echo "Test 2: a backed flowchart passes, in the node shapes and arrows people use"
make_repo good "$(page 'flowchart LR
  %% Ghost["not drawn"]
  subgraph Server
    A["API<br/>HTTP"] -->|reads| B[(Store)]
  end
  A -- sends --> C{{"Export"}}:::later
  A & C -.-> B
  classDef later stroke-dasharray: 5 5' "$good_rows")"
clean "a backed flowchart failed"
make_repo bare "$(page 'graph TD; API-->Store; Store==>Export' "$good_rows")"
clean "a flowchart of bare names failed"
make_repo example "$(printf '%s\n' '````markdown' "${fence}mermaid" 'flowchart LR' '  A[Ghost]' "$fence" '````' ''; page 'flowchart LR
  A[API]' '| API | `src/api.py` |')"
clean "an example of a diagram was read as a visual"
make_repo unquoted "$(page 'flowchart LR
  A[API Gateway] --> B[Main Database]' '| API Gateway | `src/api.py` |
| Main Database | `src` |')"
clean "unquoted labels with spaces failed"
echo "PASS"

echo "Test 3: no Sources table"
make_repo nosources "$(printf '%s\n' "${fence}mermaid" 'flowchart LR' '  A[API]' "$fence")"
expect "sources: no Sources table" "no Sources table"
echo "PASS"

echo "Test 4: a source that does not exist, escapes the repository, or lacks the text"
make_repo missing "$(page 'flowchart LR
  A[API]' '| API | `src/gone.py` |')"
expect 'missing: "API" comes from src/gone.py' "missing file"
make_repo escape "$(page 'flowchart LR
  A[API]' '| API | `../escape/src/api.py` |')"
expect 'has no usable source' "path outside the repository"
make_repo text "$(page 'flowchart LR
  A[API]' '| API | `src/api.py` `def import` |')"
expect 'does not contain "def import"' "missing text"
echo "PASS"

echo "Test 5: drawn without a row, and a row for something not drawn"
make_repo unsourced "$(page 'flowchart LR
  A[API] --> Q[Queue]' '| API | `src/api.py` |')"
expect 'unsourced: "Queue" is drawn' "unsourced node"
make_repo unbare "$(page 'flowchart LR
  A[API] --> Queue' '| API | `src/api.py` |')"
expect 'unsourced: "Queue" is drawn' "unsourced bare node"
make_repo inline "$(page 'graph TD; API-->Queue' '| API | `src/api.py` |')"
expect 'unsourced: "Queue" is drawn' "node on the declaration line"
make_repo header "$(page 'flowchart LR API --> Queue' '| Queue | `src/api.py` |')"
expect 'unsourced: "API" is drawn' "bare node after the direction"
make_repo blocks "$(printf '%s\n' "${fence}mermaid" 'flowchart LR' '  A["API"]' "$fence" ""; page 'flowchart LR
  A --> Store' '| API | `src/api.py` |
| Store | `src` |')"
expect 'unsourced: "A" is drawn' "an id named in another diagram"
make_repo notshown "$(page 'flowchart LR
  A[API]' '| API | `src/api.py` |
| Cache | `src/api.py` |')"
expect 'shown: "Cache"' "row for something not drawn"
echo "PASS"

echo "Test 6: images: a missing file, a remote one, and an SVG whose text is read"
svg_page() { printf '%s\n' "![Flow]($1)" "" "## Sources" "" "| Shown | Source |" "| --- | --- |" "| $2 | \`src/api.py\` |"; }
make_repo noimage "$(svg_page flow.svg API)"; expect "image: missing: flow.svg" "missing image"
make_repo remote "$(svg_page https://example.com/a.svg API)"; expect "image: loads from the network" "remote image"
make_repo svg "$(svg_page flow.svg API)"; echo '<svg><text>API</text></svg>' > "$root/docs/visuals/flow.svg"; clean "a backed SVG failed"
make_repo svgbad "$(svg_page flow.svg Cache)"; echo '<svg><text>API</text></svg>' > "$root/docs/visuals/flow.svg"; expect 'shown: "Cache"' "row the SVG does not show"
echo "PASS"

echo "Test 7: a generated page goes stale when its files change"
make_repo stale ""
printf '| Requirement ID | Status |\n| --- | --- |\n| FR-001 | Verified |\n| FR-002 | Verified |\n' > "$root/docs/REQUIREMENTS_TRACEABILITY.md"
"$script_dir/project_facts.sh" --output docs/visuals/flow.md "$root" >/dev/null
clean "a fresh generated page failed"
echo '| FR-003 | Verified |' >> "$root/docs/REQUIREMENTS_TRACEABILITY.md"
expect "stale: the project's files have changed" "stale generated page"
echo "PASS"

echo "Test 8: usage errors exit 2, --help exits 0, and findings are annotated"
for args in "--nope" "$tmp/does-not-exist" "$tmp/good extra"; do
  status=0
  # shellcheck disable=SC2086
  "$checker" $args >/dev/null 2>&1 || status=$?
  [ "$status" -eq 2 ] || fail "'$args' exited $status, expected 2"
done
"$checker" --help >/dev/null
out=$(GITHUB_ACTIONS=true "$checker" "$tmp/missing"); grep -q '^::warning' <<< "$out" || fail "no annotation in warn mode"
out=$(GITHUB_ACTIONS=true "$checker" --strict "$tmp/missing") || true; grep -q '^::error' <<< "$out" || fail "no annotation under --strict"
echo "PASS"
echo
echo "All check_visual_sources tests passed."

#!/usr/bin/env bash
set -euo pipefail

# Tests for scripts/project_facts.sh. A fact that is wrong, or a row dropped
# without a word, would put a false picture in a project's documents.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
facts="$script_dir/project_facts.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $1"; exit 1; }
has() { grep -qF -- "$(printf '%b' "$2")" <<< "$1" || { echo "$1"; fail "expected: $2"; }; }
lacks() { if grep -qF -- "$(printf '%b' "$2")" <<< "$1"; then echo "$1"; fail "did not expect: $2"; fi; }

p="$tmp/project"
mkdir -p "$p/docs" "$p/src/domain" "$p/src/app" "$p/.github/workflows" "$p/constitution/docs" "$p/deploy" "$p/hardware"
cat > "$p/docs/ARCHITECTURE.md" <<'DOC'
# Architecture

| Layer | Path | May Depend On |
| --- | --- | --- |
| decoy | src/decoy | -- |

## Layer Boundaries

| Layer | Path | May Depend On |
| --- | --- | --- |
| domain | src/domain | -- |
| app | src/app | domain |
| cli | src/cli | domain, app |
DOC
cat > "$p/docs/REQUIREMENTS_TRACEABILITY.md" <<'DOC'
# Requirements

## Functional

| Requirement ID | Level | Description | Status |
| --- | --- | --- | --- |
| `FR-001` | MUST | First | Verified |
| FR-002 | MUST | Second | Verified (bench, 2026-10-01) |

A note in the middle of the table.

| FR-003 | MUST | Third | Not Started |
| FR-XXX | MUST | <placeholder> | Verified |

## Gaps

| Gap | Reason |
| --- | --- |
| GAP-001 | Not a requirement |
DOC
cat > "$p/docs/OTS_SOFTWARE.md" <<'DOC'
| ID | Name | Version |
| --- | --- | --- |
| OTS-001 | express | 5 |
| OTS-002 | <name> | 1 |
DOC
cat > "$p/compose.yml" <<'DOC'
# depends_on: [decoy]
services:
  web:
    image: web
    depends_on:
      - api   # the API
      - "db"
    ports:
      - "80:80"
  api:
    depends_on:
      db:
        condition: service_healthy
      cache: {condition: service_started}
    environment:
      MODE: x
  worker:
    depends_on: [db, cache]
  db:
    image: postgres
  cache:
    image: redis
volumes:
  data:
DOC
: > "$p/.github/workflows/ci.yml"; : > "$p/hardware/case.STEP"; : > "$p/src/domain/a.py"; : > "$p/src/app/b.py"
printf 'services:\n  fake:\n' > "$p/constitution/compose.yml"

echo "Test 1: layers come from the Layer Boundaries table only, with line numbers"
out=$("$facts" "$p")
has "$out" 'layer\tdomain\tsrc/domain\tdocs/ARCHITECTURE.md:11'
has "$out" 'layer-dep\tcli\tapp\tdocs/ARCHITECTURE.md:13'
has "$out" 'layer-missing\tcli\tsrc/cli\tdocs/ARCHITECTURE.md:13'
lacks "$out" 'layer-missing\tapp'
lacks "$out" 'decoy'
[ "$(grep -c '^layer-dep' <<< "$out")" -eq 3 ] || { echo "$out"; fail "expected 3 layer dependencies"; }
echo "PASS"

echo "Test 2: services and every form of depends_on"
for pair in 'web\tapi' 'web\tdb' 'api\tdb' 'api\tcache' 'worker\tdb' 'worker\tcache'; do has "$out" "service-dep\t$pair\tcompose.yml:"; done
[ "$(grep -c '^service-dep' <<< "$out")" -eq 6 ] || { echo "$out"; fail "expected 6 service dependencies"; }
[ "$(grep -c '^service	' <<< "$out")" -eq 5 ] || { echo "$out"; fail "expected 5 services"; }
lacks "$out" 'fake'
echo "PASS"

echo "Test 3: requirement rows after a note are kept; placeholders and other tables are not"
has "$out" 'requirement\tFR-001\tVerified\tdocs/REQUIREMENTS_TRACEABILITY.md:7'
has "$out" 'requirement\tFR-003\tNot Started'
lacks "$out" 'FR-XXX'; lacks "$out" 'GAP-001'
echo "PASS"

echo "Test 4: inventory, workflows, CAD, and top-level directories"
has "$out" 'ots\tOTS-001\texpress'; lacks "$out" 'OTS-002'
has "$out" 'workflow\tci\tGitHub Actions\t.github/workflows/ci.yml:1'
has "$out" 'cad\tcase.STEP\tstep\thardware/case.STEP:1'
has "$out" 'part\tsrc\t2 file(s)\tsrc'; lacks "$out" 'part\tconstitution'
echo "PASS"

echo "Test 5: the page draws those facts, and the source checker accepts it"
page=$("$facts" --mermaid "$p")
has "$page" '  L2["app<br/>src/app"]'; has "$page" '  L3 --> L1'
has "$page" 'cli<br/>src/cli<br/>not in the repository"]:::missing'
has "$page" '  S1 --> S2'; has "$page" '  "Verified" : 2'; has "$page" '  "Not Started" : 1'
"$facts" --output docs/visuals/project.md "$p" >/dev/null
"$facts" --check docs/visuals/project.md "$p" >/dev/null || fail "a fresh page was called out of date"
checked=$("$script_dir/check_visual_sources.sh" --strict "$p") || { echo "$checked"; fail "the generated page failed the source check"; }
echo "PASS"

echo "Test 6: --check fails when the project moves on, or the page is missing"
sed -i.bak 's/| Third | Not Started |/| Third | Verified |/' "$p/docs/REQUIREMENTS_TRACEABILITY.md"
if "$facts" --check docs/visuals/project.md "$p" >/dev/null 2>&1; then fail "a stale page was called current"; fi
if "$facts" --check docs/visuals/none.md "$p" >/dev/null 2>&1; then fail "a missing page was called current"; fi
echo "PASS"

echo "Test 7: a project with no data says so and draws nothing"
mkdir -p "$tmp/empty" "$tmp/plain/src"; : > "$tmp/plain/src/a"
if "$facts" "$tmp/empty" >/dev/null 2>&1; then fail "an empty project reported facts"; fi
out=$("$facts" "$tmp/plain"); has "$out" 'part\tsrc'
status=0; out=$("$facts" --output docs/v.md "$tmp/plain" 2>&1) || status=$?
[ "$status" -eq 1 ] || fail "nothing to draw exited $status"; has "$out" 'Nothing to draw'
[ ! -e "$tmp/plain/docs/v.md" ] || fail "an empty page was written"
echo "PASS"

echo "Test 8: examples in comments and code are not facts"
mkdir -p "$tmp/fresh/docs"
printf '## Layer Boundaries\n\n<!-- For example:\n\n| Layer | Path | May Depend On |\n| --- | --- | --- |\n| ghost | src/ghost | -- |\n-->\n\n```markdown\n| Layer | Path | May Depend On |\n| --- | --- | --- |\n| fenced | src/f | -- |\n```\n\n````markdown\n```\n```\n| Layer | Path | May Depend On |\n| --- | --- | --- |\n| nested | src/n | -- |\n````\n' > "$tmp/fresh/docs/ARCHITECTURE.md"
printf 'Write `<!--` to start a comment.\n\n| ID | Status |\n| --- | --- |\n<!-- | FR-001 | Verified | -->\n| FR-002 | Verified | <!-- a note -->\n' > "$tmp/fresh/docs/REQUIREMENTS_TRACEABILITY.md"
out=$("$facts" "$tmp/fresh"); lacks "$out" 'ghost'; lacks "$out" 'fenced'; lacks "$out" 'nested'; lacks "$out" 'FR-001'
has "$out" 'requirement\tFR-002\tVerified\tdocs/REQUIREMENTS_TRACEABILITY.md:6'
echo "PASS"

echo "Test 9: Windows line endings, quoted names, and flow syntax in compose files"
mkdir -p "$tmp/flow/docs"
printf 'services:\r\n  "web":\r\n    depends_on: {db: {condition: service_healthy, restart: true}, "api": {}}\r\n\r\n  api:\r\n    depends_on: [\r\n      db,  # store\r\n      cache\r\n    ]\r\n    image: a\r\n  db:\r\n    depends_on:\r\n      - cache:\r\n  cache:\r\n    image: c\r\n' > "$tmp/flow/compose.yaml"
out=$("$facts" "$tmp/flow")
for pair in 'web\tdb' 'web\tapi' 'api\tdb' 'api\tcache' 'db\tcache'; do has "$out" "service-dep\t$pair\tcompose.yaml:"; done
[ "$(grep -c '^service-dep' <<< "$out")" -eq 5 ] || { echo "$out"; fail "expected 5 service dependencies"; }
[ "$(grep -c '^service	' <<< "$out")" -eq 4 ] || { echo "$out"; fail "expected 4 services"; }
"$facts" --output docs/visuals/project.md "$tmp/flow" >/dev/null
checked=$("$script_dir/check_visual_sources.sh" --strict "$tmp/flow") || { echo "$checked"; fail "quoted service names failed the source check"; }
echo "PASS"

echo "Test 10: usage errors exit 2, and --help exits 0"
for args in "--nope" "--output" "$tmp/does-not-exist" "$p extra"; do
  status=0
  # shellcheck disable=SC2086
  "$facts" $args >/dev/null 2>&1 || status=$?
  [ "$status" -eq 2 ] || fail "'$args' exited $status, expected 2"
done
"$facts" --help >/dev/null
echo "PASS"
echo
echo "All project_facts tests passed."

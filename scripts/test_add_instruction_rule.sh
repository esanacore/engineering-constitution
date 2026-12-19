#!/usr/bin/env bash
set -euo pipefail

# Tests for scripts/add_instruction_rule.sh and lib/instruction_rule.awk.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
add="$script_dir/add_instruction_rule.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*"; exit 1; }

rule='New rule — do the new thing.'
run() { # run <dir> [extra options]; sets out and status
  local d=$1; shift
  status=0; out=$("$add" --rule "$rule" --after "Anchor rule" "$@" "$d" 2>&1) || status=$?
}
# expect <case> <file>: compare the file with standard input.
expect() { diff -u - "$2" || fail "$1"; }
fixture() { mkdir -p "$tmp/$1"; cat > "$tmp/$1/AGENTS.md"; }

echo "Test 1: a bullet goes after the anchor, and a second run changes nothing"
fixture bullet <<'MD'
# Agents

- First.
- Anchor rule — keep it.
- Last.

After the list.
MD
run "$tmp/bullet"; [ "$status" -eq 0 ] || { echo "$out"; fail "exit $status"; }
grep -q 'ADDED    AGENTS.md:5' <<< "$out" || { echo "$out"; fail "line not reported"; }
expect "bullet" "$tmp/bullet/AGENTS.md" <<'MD'
# Agents

- First.
- Anchor rule — keep it.
- New rule — do the new thing.
- Last.

After the list.
MD
cp "$tmp/bullet/AGENTS.md" "$tmp/once"
run "$tmp/bullet"; [ "$status" -eq 0 ] || fail "second run exit $status"
grep -q 'PRESENT  AGENTS.md' <<< "$out" || { echo "$out"; fail "not recognised as present"; }
cmp -s "$tmp/once" "$tmp/bullet/AGENTS.md" || fail "a second run changed the file"
echo "PASS"

echo "Test 2: never inside a wrapped bullet, a lazy continuation, or nested items"
fixture wrapped <<'MD'
- Something long, and then the anchor
  rule wraps over
  three lines.
- Last.
MD
run "$tmp/wrapped"
expect "wrapped" "$tmp/wrapped/AGENTS.md" <<'MD'
- Something long, and then the anchor
  rule wraps over
  three lines.
- New rule — do the new thing.
- Last.
MD
fixture lazy <<'MD'
* Anchor rule that wraps
with no indent at all.
* Last.
MD
run "$tmp/lazy"
expect "lazy" "$tmp/lazy/AGENTS.md" <<'MD'
* Anchor rule that wraps
with no indent at all.
* New rule — do the new thing.
* Last.
MD
fixture nested <<'MD'
- Anchor rule:
  - child one
  - child two

  A closing paragraph of the same item.
- Last.
MD
run "$tmp/nested"
expect "nested" "$tmp/nested/AGENTS.md" <<'MD'
- Anchor rule:
  - child one
  - child two

  A closing paragraph of the same item.
- New rule — do the new thing.
- Last.
MD
mkdir -p "$tmp/tabs"; printf '1. Anchor rule:\n\t- tab child\n\t\twrapped\n2. Second:\n\t- child\n-\tOther.\n' > "$tmp/tabs/AGENTS.md"
run "$tmp/tabs"
printf '1. Anchor rule:\n\t- tab child\n\t\twrapped\n2. %s\n3. Second:\n\t- child\n-\tOther.\n' "$rule" | diff - "$tmp/tabs/AGENTS.md" || fail "tab-indented children were split from their parent"
# 99 to 100 moves the text after a tab by a whole tab stop; 9 to 10 by one column.
mkdir -p "$tmp/tabwide" "$tmp/tabnine"
printf '98. Anchor rule.\n99.\tSecond:\n\t- child\n\t\t- grandchild\n' > "$tmp/tabwide/AGENTS.md"; run "$tmp/tabwide"
printf '98. Anchor rule.\n99. %s\n100.\tSecond:\n        - child\n            - grandchild\n' "$rule" | diff - "$tmp/tabwide/AGENTS.md" || fail "renumbering split tab-indented children from their parent"
printf '8. Anchor rule.\n9. Second:\n\t-\tchild\n\t\twrapped\n' > "$tmp/tabnine/AGENTS.md"; run "$tmp/tabnine"
printf '8. Anchor rule.\n9. %s\n10. Second:\n     -   child\n         wrapped\n' "$rule" | diff - "$tmp/tabnine/AGENTS.md" || fail "renumbering moved a tabbed child by the wrong width"
# Code inside an item keeps its own tabs: an indented block, and a fence.
mkdir -p "$tmp/tabcode"
printf '8. Anchor rule.\n9. Code:\n\n       -\tfoo\n\n   ```\n   a:\n   \tb\n   ```\n       -\tbar\n' > "$tmp/tabcode/AGENTS.md"; run "$tmp/tabcode"
printf '8. Anchor rule.\n9. %s\n10. Code:\n\n        -\tfoo\n\n    ```\n    a:\n    \tb\n    ```\n        -\tbar\n' "$rule" | diff - "$tmp/tabcode/AGENTS.md" || fail "renumbering changed code inside an item"
mkdir -p "$tmp/tabitem"; printf -- '- Parent.\n\t-\tAnchor rule.\n\t-\tLast child.\n' > "$tmp/tabitem/AGENTS.md"
run "$tmp/tabitem"
[ "$(sed -n 3p "$tmp/tabitem/AGENTS.md")" = "$(printf '\t-\t%s' "$rule")" ] || { cat -A "$tmp/tabitem/AGENTS.md"; fail "a tab-indented item was not copied in style"; }
echo "PASS"

echo "Test 3: a numbered list is renumbered, with nested text moved when the number widens"
fixture numbered <<'MD'
8. Anchor rule.
9. Ninth:
   - nested
10. Tenth.

1. Another list.
MD
run "$tmp/numbered"
grep -q '2 later item(s) renumbered' <<< "$out" || { echo "$out"; fail "renumbering not reported"; }
expect "numbered" "$tmp/numbered/AGENTS.md" <<'MD'
8. Anchor rule.
9. New rule — do the new thing.
10. Ninth:
    - nested
11. Tenth.

1. Another list.
MD
fixture ones <<'MD'
1. Anchor rule.
1. Same number on purpose.
MD
run "$tmp/ones"
expect "ones" "$tmp/ones/AGENTS.md" <<'MD'
1. Anchor rule.
1. New rule — do the new thing.
1. Same number on purpose.
MD
echo "PASS"

echo "Test 4: labelled lists get the label, or are left for a person without one"
fixture label <<'MD'
1. **Anchor**: Anchor rule.
2. **Last**: last.
MD
cp "$tmp/label/AGENTS.md" "$tmp/once"
run "$tmp/label"
[ "$status" -eq 1 ] || fail "a missing label exited $status, expected 1"
grep -q 'MANUAL   AGENTS.md: its items carry labels' <<< "$out" || { echo "$out"; fail "missing label not reported"; }
cmp -s "$tmp/once" "$tmp/label/AGENTS.md" || fail "a MANUAL file was changed"
run "$tmp/label" --label New
expect "label" "$tmp/label/AGENTS.md" <<'MD'
1. **Anchor**: Anchor rule.
2. **New**: New rule — do the new thing.
3. **Last**: last.
MD
echo "PASS"

echo "Test 5: a file with no anchor is named and fails the run; the others are still done"
fixture noplace <<'MD'
- Nothing relevant.

A paragraph that mentions the anchor rule is not a list item.

```
- Anchor rule in an example.
```
<!--
- Anchor rule in a comment.
-->
MD
printf -- '- Anchor rule.\n' > "$tmp/noplace/CLAUDE.md"
cp "$tmp/noplace/AGENTS.md" "$tmp/once"
run "$tmp/noplace"
[ "$status" -eq 1 ] || fail "exit $status, expected 1"
grep -q 'MANUAL   AGENTS.md: no list item' <<< "$out" || { echo "$out"; fail "unplaced file not named"; }
grep -q 'ADDED    CLAUDE.md' <<< "$out" || { echo "$out"; fail "the other file was not processed"; }
grep -q 'Summary: 1 added, 0 already present, 1 to do by hand' <<< "$out" || { echo "$out"; fail "summary wrong"; }
cmp -s "$tmp/once" "$tmp/noplace/AGENTS.md" || fail "a MANUAL file was changed"
echo "PASS"

echo "Test 6: --after phrases are tried in order, with a fallback"
fixture order <<'MD'
- Fallback neighbor.
- Anchor rule.
MD
run "$tmp/order" --after "Fallback neighbor"
[ "$(sed -n 3p "$tmp/order/AGENTS.md")" = "- $rule" ] || fail "the first phrase did not win"
fixture fallback <<'MD'
- Fallback neighbor.
- Last.
MD
run "$tmp/fallback" --after "Fallback neighbor"
[ "$(sed -n 2p "$tmp/fallback/AGENTS.md")" = "- $rule" ] || fail "the fallback was not used"
echo "PASS"

echo "Test 7: files that are not lists are never edited"
mkdir -p "$tmp/special/.github/agents" "$tmp/special/.continue"
printf 'Prose.\n- Anchor rule\n  wrapped.\n' > "$tmp/special/.github/agents/solon.agent.md"
printf '{ "systemMessage": "Anchor rule." }\n' > "$tmp/special/.continue/config.json"
printf '# New\n# rule: do the new thing.\nread: []\n' > "$tmp/special/.aider.conf.yml"
cp -R "$tmp/special" "$tmp/special-before"
run "$tmp/special"
[ "$status" -eq 1 ] || fail "exit $status, expected 1"
grep -q 'MANUAL   .github/agents/solon.agent.md' <<< "$out" || { echo "$out"; fail "agent file not reported"; }
grep -q 'MANUAL   .continue/config.json' <<< "$out" || fail "JSON file not reported"
grep -q 'PRESENT  .aider.conf.yml' <<< "$out" || { echo "$out"; fail "rule wrapped in comments not recognised"; }
mkdir -p "$tmp/long"; { echo "# New rule"; seq 1 60000 | sed 's/^/# filler /'; } > "$tmp/long/.aider.conf.yml"
long=$("$add" --rule "$rule" --after x "$tmp/long") || { echo "$long"; fail "a match early in a long file was missed"; }
diff -r "$tmp/special-before" "$tmp/special" || fail "a special file was edited"
echo "PASS"

echo "Test 8: --dry-run writes nothing; line endings, loose lists, and links are kept"
fixture keep <<'MD'
- First.

- Anchor rule.

- Last.
MD
cp "$tmp/keep/AGENTS.md" "$tmp/once"
ln -s AGENTS.md "$tmp/keep/CLAUDE.md"
run "$tmp/keep" --dry-run
grep -q 'ADDED    AGENTS.md' <<< "$out" || { echo "$out"; fail "dry run did not report"; }
grep -q 'PRESENT  CLAUDE.md' <<< "$out" || { echo "$out"; fail "dry run judged a link by its target before the edit"; }
[ "$status" -eq 0 ] || fail "dry run exited $status where the real run exits 0"
cmp -s "$tmp/once" "$tmp/keep/AGENTS.md" || fail "dry run wrote to the file"
run "$tmp/keep"; [ "$status" -eq 0 ] || { echo "$out"; fail "exit $status"; }
grep -q 'PRESENT  CLAUDE.md' <<< "$out" || { echo "$out"; fail "link to an edited file not seen as present"; }
[ -L "$tmp/keep/CLAUDE.md" ] || fail "the link was replaced by a file"
expect "loose" "$tmp/keep/AGENTS.md" <<'MD'
- First.

- Anchor rule.

- New rule — do the new thing.

- Last.
MD
mkdir -p "$tmp/crlf"; printf -- '- Anchor rule.\r\n- Last.' > "$tmp/crlf/AGENTS.md"
run "$tmp/crlf"
printf -- '- Anchor rule.\r\n- %s\r\n- Last.' "$rule" | cmp - "$tmp/crlf/AGENTS.md" || fail "CRLF or the missing final newline was not kept"
echo "PASS"

echo "Test 9: special characters in the rule are copied as they are"
fixture special-chars <<'MD'
- Anchor rule.
MD
odd='Keep `a\nb` & "c" — 100% of $HOME \\ literal.'
"$add" --rule "$odd" --after "Anchor rule" "$tmp/special-chars" >/dev/null
[ "$(sed -n 2p "$tmp/special-chars/AGENTS.md")" = "- $odd" ] || { cat "$tmp/special-chars/AGENTS.md"; fail "rule text altered"; }
echo "PASS"

echo "Test 10: the shipped templates take a rule in every list file"
cp -R "$repo_root/templates" "$tmp/templates"
status=0; out=$("$add" --rule "$rule" --label New --after "Keep the demo page current" "$tmp/templates") || status=$?
[ "$(grep -c 'MANUAL' <<< "$out")" -eq 3 ] || { echo "$out"; fail "expected only the three non-list files by hand"; }
agreed=$("$script_dir/check_instruction_templates.sh" --anchor "New rule" "$tmp/templates")
grep -q '; 3 with missing anchors' <<< "$agreed" || { echo "$agreed"; fail "the checker disagrees"; }
echo "PASS"

echo "Test 11: usage errors exit 2"
for args in "" "--rule x" "--after x" "--bogus" "--rule" "--rule x --after y $tmp/missing"; do
  status=0; # shellcheck disable=SC2086
  "$add" $args >/dev/null 2>&1 || status=$?
  [ "$status" -eq 2 ] || fail "'$args' exited $status, expected 2"
done
status=0; "$add" --rule "- marked" --after y "$tmp" >/dev/null 2>&1 || status=$?
[ "$status" -eq 2 ] || fail "a rule with a list marker exited $status, expected 2"
help=$("$add" --help); grep -q '^Usage:' <<< "$help" || fail "--help printed no usage"
echo "PASS"

echo "ALL TESTS PASSED"

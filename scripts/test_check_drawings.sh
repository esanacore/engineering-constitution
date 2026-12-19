#!/usr/bin/env bash
set -euo pipefail

# Negative-case tests for scripts/check_drawings.sh.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
checker="$script_dir/check_drawings.sh"
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*"; exit 1; }

good_plate='<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 216 300">
<defs><pattern id="hatch" width="1" height="1"><line x1="0" y1="0" x2="0" y2="1"/></pattern></defs>
<rect width="216" height="300" fill="url(#hatch)"/>
<text x="10" y="10">10</text><text x="20" y="10"> 12 </text><text x="30" y="10">14</text>
<text x="108" y="288">A decorative plate. It is not a patent or a patent application.</text>
</svg>'

good_key='# Drawings

![Plate](plate.svg)

## Key

| No. | Part |
| --- | --- |
| 10 | The first part |
| 12 | The second part |
| 14 | The third part |'

make_repo() {
  # make_repo <dir> [plate] [key] [README]
  mkdir -p "$1/docs/drawings"
  printf '%s\n' "${2:-$good_plate}" > "$1/docs/drawings/plate.svg"
  printf '%s\n' "${3:-$good_key}" > "$1/docs/drawings/README.md"
  printf '%s\n' "${4:-# Project

See [the drawings](docs/drawings/README.md).}" > "$1/README.md"
}

# expect_finding <dir> <grep pattern> <description>: warn mode reports it and
# exits 0; --strict exits 1.
expect_finding() {
  local status=0 out
  out=$("$checker" "$1") || status=$?
  [ "$status" -eq 0 ] || { echo "$out"; fail "$3: warn mode exited $status"; }
  grep -qF -- "$2" <<< "$out" || { echo "$out"; fail "$3: expected '$2'"; }
  status=0; "$checker" --strict "$1" >/dev/null || status=$?
  [ "$status" -eq 1 ] || fail "$3: --strict exited $status, expected 1"
}

echo "Test 1: a filled-in plate with a matching key, linked from README.md, passes under --strict"
make_repo "$tmp/clean"
out=$("$checker" --strict "$tmp/clean") || { echo "$out"; fail "clean drawings failed --strict"; }
grep -q 'meets the mechanical Drawings checks' <<< "$out" || { echo "$out"; fail "expected the OK summary"; }
grep -q 'PROBLEM' <<< "$out" && { echo "$out"; fail "clean drawings reported a problem"; }
echo "PASS"

echo "Test 2: a repository without docs/drawings has nothing to verify"
mkdir -p "$tmp/none"
out=$("$checker" --strict "$tmp/none") || fail "no docs/drawings should exit 0"
grep -q 'nothing to verify' <<< "$out" || { echo "$out"; fail "expected the nothing-to-verify note"; }
echo "PASS"

echo "Test 3: a key whose plate is missing, and a plate that is not SVG"
make_repo "$tmp/noplate"; rm "$tmp/noplate/docs/drawings/plate.svg"
expect_finding "$tmp/noplate" "plate: docs/drawings/plate.svg is missing, but" "key without its plate"
# A plate is optional: no plate and no key for one is not a finding.
make_repo "$tmp/noneeded" "" "# Drawings

A wiring sketch lives here."; rm "$tmp/noneeded/docs/drawings/plate.svg"
"$checker" --strict "$tmp/noneeded" >/dev/null || fail "a repository with no plate failed --strict"
make_repo "$tmp/notsvg" "just some text that is not a patent drawing"
expect_finding "$tmp/notsvg" "plate: docs/drawings/plate.svg is not an SVG document" "non-SVG plate"
echo "PASS"

echo "Test 4: the shipped template copied but not filled in"
mkdir -p "$tmp/template/docs/drawings"
cp "$repo_root/templates/docs/drawings/plate.svg" "$tmp/template/docs/drawings/plate.svg"
cp "$repo_root/templates/docs/drawings/README.md" "$tmp/template/docs/drawings/README.md"
printf 'See docs/drawings/README.md\n' > "$tmp/template/README.md"
expect_finding "$tmp/template" "placeholder: the plate is still the shipped template" "unfilled template"
echo "PASS"

echo "Test 5: a plate that does not say it is not a patent"
make_repo "$tmp/nodisc" "${good_plate//It is not a patent or a patent application./}"
expect_finding "$tmp/nodisc" "disclaimer: the plate does not say it is not a patent" "missing disclaimer"
echo "PASS"

echo "Test 6: remote loads are findings; xmlns declarations and local references are not"
make_repo "$tmp/font" "${good_plate/<defs>/<defs><style>@font-face { font-family: X; src: url(https://fonts.example.com/x.woff2); }</style>}"
expect_finding "$tmp/font" "remote: the plate loads from the network" "remote font"
make_repo "$tmp/image" "${good_plate/<rect/<image href=\"https://example.com/photo.png\" width=\"10\" height=\"10\"/><rect}"
expect_finding "$tmp/image" "remote: the plate loads from the network" "remote image"
make_repo "$tmp/xlink" "${good_plate/<rect/<image xlink:href=\"//cdn.example.com/photo.png\" width=\"10\" height=\"10\"/><rect}"
expect_finding "$tmp/xlink" "remote: the plate loads from the network" "protocol-relative xlink:href"
out=$("$checker" --strict "$tmp/clean") || { echo "$out"; fail "xmlns and url(#id) must not count as remote loads"; }
echo "PASS"

echo "Test 7: the key must exist, list three numerals, and match the plate"
make_repo "$tmp/nokey"; rm "$tmp/nokey/docs/drawings/README.md"
expect_finding "$tmp/nokey" "key: docs/drawings/README.md is missing" "missing key"
make_repo "$tmp/shortkey" "" '# Drawings

## Key

| No. | Part |
| --- | --- |
| 10 | Only one |'
expect_finding "$tmp/shortkey" "lists 1 reference numeral(s)" "short key"
make_repo "$tmp/prose" "" '# Drawings

10 is the first part, 12 the second, 14 the third. No table.'
expect_finding "$tmp/prose" "lists 0 reference numeral(s)" "key written as prose"
make_repo "$tmp/nohead" "" "$(grep -v '^## Key$' <<< "$good_key")"
expect_finding "$tmp/nohead" "lists 0 reference numeral(s)" "numbered table with no Key heading"
make_repo "$tmp/extra" "" "$good_key
| 99 | A part the plate never shows |"
expect_finding "$tmp/extra" "key: the key lists 99 but the plate does not show it" "numeral missing from the plate"
out=$("$checker" "$tmp/extra")
grep -q 'the key lists 10 ' <<< "$out" && { echo "$out"; fail "a numeral the plate shows was reported missing"; }
# 1 must not be satisfied by 10, 12, or 14 on the plate.
make_repo "$tmp/prefix" "" "$good_key
| 1 | A part numbered with a prefix of the others |"
expect_finding "$tmp/prefix" "key: the key lists 1 but the plate does not show it" "numeral that is only a prefix"
echo "PASS"

echo "Test 8: README.md must point at docs/drawings/"
make_repo "$tmp/unlinked" "" "" "# Project

No pointer here."
expect_finding "$tmp/unlinked" "readme: README.md does not point at docs/drawings/" "unlinked drawings"
make_repo "$tmp/noreadme"; rm "$tmp/noreadme/README.md"
expect_finding "$tmp/noreadme" "readme: no README.md to point at docs/drawings/ from" "no README.md"
echo "PASS"

echo "Test 9: CAD calls for a drawing set that exists and has a revision"
make_repo "$tmp/cad"
mkdir -p "$tmp/cad/hardware"; : > "$tmp/cad/hardware/case.scad"
expect_finding "$tmp/cad" "physical: CAD found (hardware/case.scad)" "CAD without a drawing set"
# CAD with no docs/drawings at all is reported too, and only for that.
mkdir -p "$tmp/cadonly"; : > "$tmp/cadonly/case.stl"
expect_finding "$tmp/cadonly" "physical: CAD found (case.stl)" "CAD without docs/drawings"
out=$("$checker" "$tmp/cadonly"); grep -q '^1 finding(s)' <<< "$out" || { echo "$out"; fail "expected one finding"; }
for reason in "**Status:** dimensions not determined, the hinge is still changing" "Status: no made parts"; do
  make_repo "$tmp/early" "" "$good_key

## Drawing set

$reason"
  : > "$tmp/early/case.stl"
  out=$("$checker" --strict "$tmp/early") || { echo "$out"; fail "'$reason' was not accepted"; }
done
# The reason counts only in that section, and does not excuse a broken link.
make_repo "$tmp/early2" "" "$good_key

Status: dimensions not determined"; : > "$tmp/early2/case.stl"
expect_finding "$tmp/early2" "physical: CAD found" "a status outside the section"
# A section that links a file that does not exist is still a finding.
make_repo "$tmp/cadmissing" "" "$good_key

## Drawing set

- [Sheet 1](sheet1.svg)"
mkdir -p "$tmp/cadmissing/hardware"; : > "$tmp/cadmissing/hardware/case.STEP"
expect_finding "$tmp/cadmissing" "physical: CAD found (hardware/case.STEP)" "drawing set linking a missing file"
# A link outside the section does not count.
make_repo "$tmp/cadoutside" "" "$good_key

[A stray sheet](sheet1.svg)

## Drawing set

Coming soon.

## Something else

- [Sheet 1](sheet1.svg)"
: > "$tmp/cadoutside/docs/drawings/sheet1.svg"
mkdir -p "$tmp/cadoutside/hardware"; : > "$tmp/cadoutside/hardware/case.stl"
expect_finding "$tmp/cadoutside" "physical: CAD found (hardware/case.stl)" "link outside the Drawing set section"
# The real thing: a section linking a sheet that exists, in a subdirectory or elsewhere in the repository.
make_repo "$tmp/cadok" "" "$good_key

# Drawing Set

Revision: B

| Sheet | File |
| --- | --- |
| 1 | [Base](sheets/base.svg) |
| all | [PDF](../../hardware/cad/drawings/set.pdf \"the set\") |"
mkdir -p "$tmp/cadok/hardware/cad/drawings" "$tmp/cadok/docs/drawings/sheets"
: > "$tmp/cadok/hardware/case.scad"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>REVISION SCALE UNITS DATE SHEET 1 OF 1</text><text>THIRD-ANGLE PROJECTION</text><text>SECTION A-A</text><text>ITEM QTY</text><text>MATERIAL PETG</text><text>GENERAL TOLERANCE</text></svg>\n' > "$tmp/cadok/docs/drawings/sheets/base.svg"
out=$("$checker" --strict "$tmp/cadok") || { echo "$out"; fail "a real drawing set failed --strict"; }
grep -q 'a drawing set for the physical component' <<< "$out" || { echo "$out"; fail "expected the drawing-set OK line"; }
# Only the PDF elsewhere in the repository exists.
rm "$tmp/cadok/docs/drawings/sheets/base.svg"; : > "$tmp/cadok/hardware/cad/drawings/set.pdf"
out=$("$checker" --strict "$tmp/cadok") || { echo "$out"; fail "a drawing set stored outside docs/drawings failed --strict"; }
# The set is versioned: a revision in the section, and files Git tracks.
cp -R "$tmp/cadok" "$tmp/norev"; sed '/^Revision: B$/d' "$tmp/cadok/docs/drawings/README.md" > "$tmp/norev/docs/drawings/README.md"
expect_finding "$tmp/norev" "does not state the revision" "a set with no revision"
git init -q "$tmp/cadok"
expect_finding "$tmp/cadok" "version: ../../hardware/cad/drawings/set.pdf is not under version control" "an untracked sheet"
git -C "$tmp/cadok" add -A; "$checker" --strict "$tmp/cadok" >/dev/null || fail "a tracked set failed --strict"
echo "PASS"

echo "Test 9b: the floor on detail for a drawing set's SVG sheets"
full_sheet='<svg xmlns="http://www.w3.org/2000/svg"><text>PART P1</text><text>REVISION</text><text>v1</text><text>SCALE</text><text>2:1</text>
<text>UNITS</text><text>mm</text><text>DATE</text><text>2026-01-01</text><text>SHEET</text><text>1 OF 2</text>
<text>THIRD-ANGLE PROJECTION</text><text>SECTION A-A</text><text>MATERIAL: PETG</text><text>GENERAL TOLERANCE +/-0.2</text></svg>'
asm_sheet='<svg xmlns="http://www.w3.org/2000/svg"><text>ASSEMBLY</text><text>REVISION</text><text>SCALE</text><text>UNITS</text><text>DATE</text><text>SHEET</text>
<text>ITEM</text><text>QTY</text></svg>'
set_key="$good_key

## Drawing set

Revision: A

- [Part](sheet1.svg)
- [Assembly](sheet2.svg)
- [Formal figures](formal-fig1.svg)"
make_floor() {
  make_repo "$1" "" "$set_key"
  mkdir -p "$1/hardware"; : > "$1/hardware/case.scad"
  printf '%s\n' "$full_sheet" > "$1/docs/drawings/sheet1.svg"
  printf '%s\n' "$asm_sheet" > "$1/docs/drawings/sheet2.svg"
  printf '<svg xmlns="http://www.w3.org/2000/svg"><text>FIG. 1</text><text>10</text></svg>\n' > "$1/docs/drawings/formal-fig1.svg"
}
make_floor "$tmp/floor"
out=$("$checker" --strict "$tmp/floor") || { echo "$out"; fail "a complete drawing set failed --strict"; }
make_floor "$tmp/notitle"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>ASSEMBLY</text><text>ITEM</text><text>QTY</text><text>SCALE</text><text>SHEET</text></svg>\n' > "$tmp/notitle/docs/drawings/sheet2.svg"
expect_finding "$tmp/notitle" "titleblock: sheet2.svg has no title-block field for: revision units date" "sheet with an incomplete title block"
out=$("$checker" "$tmp/notitle"); grep -q 'titleblock: formal-fig1.svg' <<< "$out" && { echo "$out"; fail "formal figure sheets must not be held to the title-block rule"; }
make_floor "$tmp/noparts"
printf '%s\n' "${asm_sheet//QTY/COUNT}" > "$tmp/noparts/docs/drawings/sheet2.svg"
expect_finding "$tmp/noparts" "detail: the drawing set is missing: a parts list" "set with no parts list"
# QUANTITY spelled out is a parts list too.
make_floor "$tmp/quantity"
printf '%s\n' "${asm_sheet//QTY/QUANTITY}" > "$tmp/quantity/docs/drawings/sheet2.svg"
out=$("$checker" --strict "$tmp/quantity") || { echo "$out"; fail "a parts list headed QUANTITY failed --strict"; }
# An ordinary sheet whose name happens to contain "plate" or "fig" is still a sheet.
for name in mounting-plate fixture; do
  make_floor "$tmp/named-$name"
  cat >> "$tmp/named-$name/docs/drawings/README.md" <<< "- [Another part]($name.svg)"
  printf '<svg xmlns="http://www.w3.org/2000/svg"><text>SCALE</text><text>SHEET</text></svg>\n' > "$tmp/named-$name/docs/drawings/$name.svg"
  expect_finding "$tmp/named-$name" "titleblock: $name.svg has no title-block field for: revision units date" "ordinary sheet named $name.svg"
done
# With that sheet as the only SVG, the set is still inspected for detail.
make_repo "$tmp/onlyplate" "" "$good_key

## Drawing set

Revision: A

- [Mounting plate](mounting-plate.svg)"
mkdir -p "$tmp/onlyplate/hardware"; : > "$tmp/onlyplate/hardware/case.scad"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>REVISION</text><text>SCALE</text><text>UNITS</text><text>DATE</text><text>SHEET</text></svg>\n' > "$tmp/onlyplate/docs/drawings/mounting-plate.svg"
expect_finding "$tmp/onlyplate" "detail: the drawing set is missing: a section view; a parts list; a material note; a tolerance note; the projection convention" "set whose only sheet is mounting-plate.svg"
# The plate itself and formal figures, by name or by directory, are still left alone.
make_floor "$tmp/exempt"
mkdir -p "$tmp/exempt/docs/drawings/formal"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>FIG. 2</text></svg>\n' > "$tmp/exempt/docs/drawings/pfe-formal-sheet1.svg"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>FIG. 3</text></svg>\n' > "$tmp/exempt/docs/drawings/formal/sheet3.svg"
cat >> "$tmp/exempt/docs/drawings/README.md" <<< "- [The plate](plate.svg)
- [Formal sheet 1](pfe-formal-sheet1.svg)
- [Formal sheet 3](formal/sheet3.svg)"
out=$("$checker" --strict "$tmp/exempt") || { echo "$out"; fail "the plate or a formal figure sheet was held to the title-block rule"; }
make_floor "$tmp/thin"
printf '<svg xmlns="http://www.w3.org/2000/svg"><text>REVISION</text><text>SCALE</text><text>UNITS</text><text>DATE</text><text>SHEET</text></svg>\n' > "$tmp/thin/docs/drawings/sheet1.svg"
expect_finding "$tmp/thin" "detail: the drawing set is missing: a section view; a material note; a tolerance note; the projection convention" "outline-only sheet"
# A set linked only as PDF cannot be inspected and is not failed for it.
make_repo "$tmp/pdfonly" "" "$good_key

## Drawing set

Revision: A

- [The set](set.pdf)"
mkdir -p "$tmp/pdfonly/hardware"; : > "$tmp/pdfonly/hardware/case.scad"; : > "$tmp/pdfonly/docs/drawings/set.pdf"
out=$("$checker" --strict "$tmp/pdfonly") || { echo "$out"; fail "a PDF-only drawing set failed --strict"; }
echo "PASS"

echo "Test 10: CAD under vendored or generated trees is not the repository's own"
make_repo "$tmp/vendored"
mkdir -p "$tmp/vendored/constitution/x" "$tmp/vendored/node_modules/y" "$tmp/vendored/build"
: > "$tmp/vendored/constitution/x/a.scad"; : > "$tmp/vendored/node_modules/y/b.stl"; : > "$tmp/vendored/build/c.step"
out=$("$checker" --strict "$tmp/vendored") || { echo "$out"; fail "vendored CAD triggered the physical check"; }
echo "PASS"

echo "Test 11: several problems are all reported and counted"
make_repo "$tmp/many" "${good_plate//It is not a patent or a patent application./}" "" "# Project"
out=$("$checker" "$tmp/many")
grep -q '2 finding(s)' <<< "$out" || { echo "$out"; fail "expected 2 findings"; }
echo "PASS"

echo "Test 12: the framework's own plate and the sample project's pass under --strict"
out=$("$checker" --strict "$repo_root") || { echo "$out"; fail "the framework's own drawings fail its checker"; }
out=$("$checker" --strict "$repo_root/examples/sample-project") || { echo "$out"; fail "the sample project's drawings fail the checker"; }
echo "PASS"

echo "Test 13: usage errors exit 2"
status=0; "$checker" --bogus >/dev/null 2>&1 || status=$?
[ "$status" -eq 2 ] || fail "unknown option exited $status, expected 2"
status=0; "$checker" "$tmp/nope" >/dev/null 2>&1 || status=$?
[ "$status" -eq 2 ] || fail "missing root exited $status, expected 2"
status=0; "$checker" "$tmp/none" "$tmp/none" >/dev/null 2>&1 || status=$?
[ "$status" -eq 2 ] || fail "extra argument exited $status, expected 2"
"$checker" --help | grep -q '^Usage:' || fail "--help printed no Usage: block"
echo "PASS"

echo "Test 14: findings are annotated under GitHub Actions"
out=$(GITHUB_ACTIONS=true "$checker" "$tmp/unlinked")
grep -q '^::warning::check_drawings.sh' <<< "$out" || { echo "$out"; fail "no ::warning:: annotation in warn mode"; }
status=0; out=$(GITHUB_ACTIONS=true "$checker" --strict "$tmp/unlinked") || status=$?
[ "$status" -eq 1 ] || fail "--strict exited $status"
grep -q '^::error::check_drawings.sh' <<< "$out" || { echo "$out"; fail "no ::error:: annotation under --strict"; }
echo "PASS"

echo "ALL TESTS PASSED"

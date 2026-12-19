#!/usr/bin/env bash
set -euo pipefail

# Tests for scripts/book_library.sh. Its promises: a library never sits where
# it could be committed, and copied wording is caught in notes and in projects.
# Every text here was written for this test.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
lib="$script_dir/book_library.sh"
tmp=$(mktemp -d); tmp=$(CDPATH= cd -- "$tmp" && pwd -P)
trap 'rm -rf "$tmp"' EXIT
export CONSTITUTION_LIBRARY="$tmp/private/library"
fail() { echo "FAIL: $1"; exit 1; }
expect() { # expect <status> <text> <command...>
  local want=$1 text=$2 status=0 out; shift 2
  out=$("$@" 2>&1) || status=$?
  [ "$status" -eq "$want" ] || { echo "$out"; fail "'$*' exited $status, expected $want"; }
  case "$out" in *"$text"*) ;; *) echo "$out"; fail "'$*' did not say '$text'" ;; esac
}

filler=$(for i in $(seq 1 60); do printf 'filler%s ' "$i"; done)
sentence="A lighthouse keeper's ledger records every passing ship before the evening lamp is lit"
printf 'Chapter one\n\n%s\n%s.\n' "$filler" "$sentence" > "$tmp/Harbour Book.txt"

echo "Test 1: a book is added once, privately, and starts PENDING"
expect 0 "The library is empty" "$lib" list
expect 0 "Added harbour-book-" "$lib" add "$tmp/Harbour Book.txt"
expect 0 "Already in the library" "$lib" add "$tmp/Harbour Book.txt"
expect 0 "PENDING  harbour-book-" "$lib" list
id=$("$lib" list | awk '{ print $2 }')
[ -s "$("$lib" text "$id")" ] || fail "text does not name the extracted text"
[ "$(ls -ld "$CONSTITUTION_LIBRARY" | cut -c1-10)" = "drwx------" ] || fail "the library is readable by others"
echo "PASS"

echo "Test 2: a location a repository would track is refused; an ignored one is not"
git init -q "$tmp/repo"
expect 2 "inside a Git repository" env CONSTITUTION_LIBRARY="$tmp/repo/books" "$lib" add "$tmp/Harbour Book.txt"
[ ! -e "$tmp/repo/books" ] || fail "a refused library was created"
echo '/books/' > "$tmp/repo/.gitignore"
expect 0 "Added" env CONSTITUTION_LIBRARY="$tmp/repo/books" "$lib" add "$tmp/Harbour Book.txt"
expect 2 "must be absolute" env CONSTITUTION_LIBRARY="books" "$lib" add "$tmp/Harbour Book.txt"
echo "PASS"

echo "Test 3: done needs notes, and refuses notes that repeat the book"
notes="$CONSTITUTION_LIBRARY/notes"
expect 1 "No notes yet" "$lib" "done" "$id"
# Copied across a line break, with other case, punctuation, and apostrophe.
printf '# Records\n\nRemember: a LIGHTHOUSE keeper’s ledger\nrecords every -- passing ship before noon.\n' > "$notes/records.md"
expect 1 "records.md:3" "$lib" "done" "$id"
expect 0 "PENDING" "$lib" list
expect 1 "COPIED" "$lib" check
printf '# Records\n\nWrite an event down when it happens, not at the end of the day.\n' > "$notes/records.md"
expect 0 "share(s) no run" "$lib" check
expect 0 "NOTED" "$lib" "done" "$id"
expect 0 "NOTED" "$lib" list
echo "PASS"

echo "Test 4: a project is checked, tracked or not, but not what it ignores"
p="$tmp/project"; git init -q "$p"; printf 'ignored.md\n' > "$p/.gitignore"
printf '%s\n' "$sentence" > "$p/ignored.md"; printf '\000%s\n' "$sentence" > "$p/binary.bin"
expect 0 "share(s) no run" "$lib" check "$p"
mkdir "$p/docs"; printf 'Intro.\n// %s\n' "$sentence" > "$p/docs/a b.md"
expect 1 "docs/a b.md:2" "$lib" check "$p"
expect 0 "share(s) no run" "$lib" check --words 20 "$p"
echo "PASS"

echo "Test 5: seven shared words pass, eight do not"
printf 'keepers ledger records every passing ship before\n' > "$p/docs/a b.md"; expect 0 "no run" "$lib" check "$p"
printf 'keepers ledger records every passing ship before the\n' > "$p/docs/a b.md"; expect 1 "(1 run(s)" "$lib" check "$p"
echo "PASS"

echo "Test 6: HTML, EPUB, and DOCX are read without their markup"
printf '<html><style>p{color:red}</style><body><p>%s</p><p>Salt &amp; <b>pepper</b></p></body></html>' "$filler" > "$tmp/page.html"
expect 0 "Added page-" "$lib" add "$tmp/page.html"
text=$(cat "$("$lib" text "$("$lib" list | awk '/ page-/ { print $2 }')")")
case "$text" in *"Salt & pepper"*) ;; *) echo "$text"; fail "HTML text was not read" ;; esac
case "$text" in *color*|*"<"*) echo "$text"; fail "markup was kept" ;; esac
if command -v unzip >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
  python3 - "$tmp" "$filler" <<'PY'
import sys, zipfile
d, filler = sys.argv[1:]
def make(name, files):
    with zipfile.ZipFile(f"{d}/{name}", "w") as z:
        for k, v in files.items(): z.writestr(k, v)
page = f"<html><body><p>{filler} tide table</p></body></html>"
make("tide.epub", {"OEBPS/one.xhtml": page, "OEBPS/style.css": "cssrule"})
make("fonts.epub", {"OEBPS/two.XHTML": page + "fonts", "META-INF/encryption.xml": '<x URI="OEBPS/a.otf"/>'})
make("locked.epub", {"OEBPS/one.xhtml": page, "META-INF/encryption.xml": '<x URI="OEBPS/one.xhtml"/>'})
make("rights.epub", {"OEBPS/one.xhtml": page, "META-INF/rights.xml": "<x/>"})
make("memo.docx", {"word/document.xml": f"<w:p><w:t>{filler} memo</w:t></w:p>"})
PY
  for f in tide.epub fonts.epub memo.docx; do expect 0 "Added" "$lib" add "$tmp/$f"; done
  if grep -q cssrule "$CONSTITUTION_LIBRARY"/text/tide-*.txt; then fail "a style sheet was read as text"; fi
  for f in locked.epub rights.epub; do expect 1 "protected (DRM)" "$lib" add "$tmp/$f"; done
else
  echo "  (EPUB and DOCX skipped: unzip or python3 is missing)"
fi
echo "PASS"

echo "Test 7: what cannot be read is refused and leaves nothing behind"
before=$(ls "$CONSTITUTION_LIBRARY/text" | wc -l)
echo "two words" > "$tmp/scan.txt"; expect 1 "needs OCR" "$lib" add "$tmp/scan.txt"
echo x > "$tmp/book.mobi"; expect 1 "Unsupported format" "$lib" add "$tmp/book.mobi"
expect 1 "Not a file" "$lib" add "$tmp/none.txt"
[ "$(ls "$CONSTITUTION_LIBRARY/text" | wc -l)" -eq "$before" ] || fail "a refused book left a file"
echo "PASS"

echo "Test 8: remove deletes the text and the entry, and keeps the notes"
expect 0 "Removed" "$lib" remove "$id"
[ ! -e "$CONSTITUTION_LIBRARY/text/$id.txt" ] || fail "the text is still there"
[ -f "$notes/records.md" ] || fail "the notes were deleted"
expect 2 "No such book" "$lib" text "$id"
expect 2 "No such book" "$lib" remove "../notes/records"
echo "PASS"

echo "Test 9: usage errors exit 2, and --help exits 0"
expect 2 "Usage" "$lib"; expect 2 "Unknown command" "$lib" nope; expect 2 "requires a file" "$lib" add
expect 2 "4 or more" "$lib" check --words 3; expect 2 "Not a directory" "$lib" check "$tmp/none"
expect 0 "Usage" "$lib" --help
echo "PASS"

echo "Test 10: this repository carries no book or article material"
tracked=$(git -C "$repo_root" ls-files sources)
[ "$tracked" = "sources/STYLE_GUIDES.md" ] || { echo "$tracked"; fail "only the style guide registry belongs in sources/"; }
echo "PASS"
echo
echo "All book_library tests passed."

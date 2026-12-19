#!/usr/bin/env bash
set -euo pipefail

# A private library of books one person owns, for skills/private-book-library
# (KNOWLEDGE_SOURCES.md, ADR-0011). The library lives in that person's own
# data directory, never in a repository: extracted text, and general notes by
# topic that an agent writes in its own words.
#
# The overlap check is the guard that matters. A script cannot judge whether a
# note is a fair generalization, but it can tell when a note, or a file in a
# project, repeats a run of words from a book.
#
# Exit status:
#   0  done, or no overlap found
#   1  overlap found, or the book could not be read
#   2  usage or input error, or an unsafe library location

words=8

usage() {
  cat <<'USAGE'
Usage:
  book_library.sh add <file>...
  book_library.sh list
  book_library.sh text <id>
  book_library.sh done <id>
  book_library.sh check [--words <n>] [project-root]
  book_library.sh remove <id>
  book_library.sh path

Description:
  Keep notes from books you legally own, for yourself only.

    add     Extract the text of a book into the library. PDF needs pdftotext,
            EPUB and DOCX need unzip; MD, TXT, and HTML need nothing. The
            file itself stays where it is. A protected (DRM) file is refused.
    list    Show each book: PENDING until its notes are written, then NOTED.
    text    Print the path of a book's extracted text, for an agent to read.
    done    Mark a book NOTED. Refused while the notes repeat its wording.
    check   Report every run of <n> or more words that the notes share with a
            book, or with project-root given, that the project's files do.
    remove  Delete a book's extracted text and its entry. Notes stay: they
            are general, and may draw on several books.
    path    Print where the library is.

  The library is $CONSTITUTION_LIBRARY, or else
  ${XDG_DATA_HOME:-~/.local/share}/engineering-constitution/library. Notes go
  in its notes/ directory, one Markdown file per topic. A location that a Git
  repository would track is refused.

Options:
  --words <n>  Shortest run of words that counts as copied. Default: 8.
  -h, --help   Show this help.
USAGE
}
die() { echo "$1" >&2; exit "${2:-2}"; }

library=${CONSTITUTION_LIBRARY:-${XDG_DATA_HOME:-${HOME:?HOME is not set}/.local/share}/engineering-constitution/library}
case "$library" in /*|[A-Za-z]:*) ;; *) die "The library path must be absolute: $library" ;; esac
index="$library/sources.tsv"

# Refuse a place where a commit could pick the library up.
require_private_location() {
  local at=$library
  while [ ! -d "$at" ]; do at=$(dirname -- "$at"); done
  if [ "$(git -C "$at" rev-parse --is-inside-work-tree 2>/dev/null)" = "true" ] \
    && ! git -C "$at" check-ignore -q "$library/text/x.txt" 2>/dev/null; then
    die "The library would be inside a Git repository: $library. Set CONSTITUTION_LIBRARY to a private directory outside it."
  fi
}

open_library() {
  require_private_location
  (umask 077; mkdir -p "$library/text" "$library/notes"; touch "$index")
  chmod 700 "$library"
}

hash_of() { if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1"; else shasum -a 256 < "$1"; fi | cut -c1-64; }

# The index row for an id: id, hash, status, date, title.
row_of() { [ -f "$index" ] && awk -F'\t' -v id="$1" '$1 == id { print; found = 1 } END { exit !found }' "$index"; }
require_book() { row_of "$1" >/dev/null || die "No such book: $1 (see: book_library.sh list)"; }

# Text of an HTML or XML stream, with a line break where a block ends.
strip_tags() {
  awk 'BEGIN { RS = "<" }
    NR == 1 { printf "%s", $0; next }
    {
      tag = tolower($0); sub(/[ \t\r\n>].*/, "", tag)
      if (skip) { if (tag == "/" skip) skip = ""; else next }
      if (tag == "style" || tag == "script") { skip = tag; next }
      at = index($0, ">"); text = substr($0, at + 1)
      if (tag ~ /^\/?(p|div|li|h[1-6]|br|br\/|tr|w:p|title|section)$/) printf "\n"
      printf "%s", text
    }' | sed -e 's/&nbsp;/ /g; s/&#160;/ /g; s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&#8217;/'"'"'/g; s/&amp;/\&/g'
}
need() { command -v "$1" >/dev/null 2>&1 || { echo "$2 needs $1, which is not installed." >&2; return 1; }; }

extract() { # extract <file>: text on standard output
  local file=$1 listing
  case "$(printf '%s' "$file" | tr '[:upper:]' '[:lower:]')" in
    *.pdf) need pdftotext "Reading a PDF" && { pdftotext -q -- "$file" - || { echo "pdftotext could not open it; a protected PDF is not read." >&2; return 1; }; } ;;
    *.epub)
      need unzip "Reading an EPUB" || return 1
      listing=$(unzip -Z1 -- "$file") || return 1
      if grep -qx 'META-INF/rights.xml' <<< "$listing" \
        || { grep -qx 'META-INF/encryption.xml' <<< "$listing" && unzip -p -- "$file" META-INF/encryption.xml | grep -qiE 'URI="[^"]*\.x?html?"'; }; then
        echo "It is protected (DRM). This tool does not remove protection." >&2; return 1
      fi
      # unzip reports a pattern that matches nothing as an error.
      { unzip -p -C -- "$file" '*.xhtml' '*.html' '*.htm' 2>/dev/null || true; } | strip_tags ;;
    *.docx) need unzip "Reading a DOCX" && unzip -p -- "$file" word/document.xml | strip_tags ;;
    *.html|*.htm|*.xhtml) strip_tags < "$file" ;;
    *.md|*.markdown|*.txt) cat -- "$file" ;;
    *) echo "Unsupported format. Use PDF, EPUB, DOCX, HTML, MD, or TXT." >&2; return 1 ;;
  esac
}

add_book() {
  local file=$1 title hash id text
  [ -f "$file" ] || { echo "Not a file: $file" >&2; return 1; }
  case "$file" in /*) ;; *) file="$PWD/$file" ;; esac
  title=$(basename -- "$file" | tr '\t\n' '  '); hash=$(hash_of "$file")
  if id=$(awk -F'\t' -v h="$hash" '$2 == h { print $1; found = 1 } END { exit !found }' "$index"); then
    echo "Already in the library: $id"; return 0
  fi
  id=$(printf '%s' "${title%.*}" | tr '[:upper:]' '[:lower:]' | LC_ALL=C tr -cs 'a-z0-9' '-' | cut -c1-40 | sed 's/^-*//; s/-*$//')
  id="${id:-book}-$(printf '%s' "$hash" | cut -c1-6)"; text="$library/text/$id.txt"
  if ! (umask 077; extract "$file" > "$text.part"); then rm -f -- "$text.part"; echo "Not added: $title" >&2; return 1; fi
  if [ "$(wc -w < "$text.part")" -lt 50 ]; then
    rm -f -- "$text.part"; echo "Not added: $title has almost no text. A scanned book needs OCR first." >&2; return 1
  fi
  mv -- "$text.part" "$text"
  printf '%s\t%s\tPENDING\t%s\t%s\n' "$id" "$hash" "$(date -u +%Y-%m-%d)" "$title" >> "$index"
  echo "Added $id ($(wc -w < "$text" | tr -d ' ') words)"
}

# overlap <file of target paths> <text>...: prints "path:line<TAB>runs" for
# each target that shares a run of $words words with any of the texts.
overlap() {
  local targets=$1; shift
  awk -v n="$words" -v targets="$targets" '
    function feed(file, target,  line, row, count, part, i, k, at, seen, key) {
      seen = 0; row = 0
      while ((getline line < file) > 0) {
        row++; line = tolower(line)
        # An apostrophe joins a word, whichever way it is typed.
        gsub(/\047|\342\200\231/, "", line); gsub(/[^a-z0-9\200-\377]+/, " ", line)
        count = split(line, part, " ")
        for (i = 1; i <= count; i++) {
          at = seen++ % n; w[at] = part[i]; r[at] = row
          if (seen < n) continue
          key = ""
          for (k = 0; k < n; k++) key = key " " w[(seen + k) % n]
          if (target) { if (!((key, target) in has)) { has[key, target] = 1; where[key] = where[key] " " target ":" r[seen % n] } }
          else if (key in where) { hits(where[key]); delete where[key] }
        }
      }
      close(file)
    }
    function hits(list,  m, j, part, at) {
      m = split(list, part, " ")
      for (j = 1; j <= m; j++) {
        split(part[j], at, ":"); total[at[1]]++
        if (!(at[1] in first) || at[2] + 0 < first[at[1]]) first[at[1]] = at[2] + 0
      }
    }
    BEGIN {
      while ((getline path < targets) > 0) { name[++files] = path; feed(path, files) }
      for (a = 1; a < ARGC; a++) feed(ARGV[a], 0)
      for (f = 1; f <= files; f++) if (f in total) printf "%s:%d\t%d\n", name[f], first[f], total[f]
    }' "$@"
}

list_notes() { find "$library/notes" -type f -name '*.md' | LC_ALL=C sort; }

# report <file of target paths> <text>...: 1 if anything overlaps.
report() {
  local found
  found=$(LC_ALL=C overlap "$@")
  [ -n "$found" ] || return 0
  while IFS=$'\t' read -r where runs; do echo "  COPIED   $where ($runs run(s) of $words words)"; done <<< "$found"
  return 1
}

[ "$#" -gt 0 ] || { usage >&2; exit 2; }
command=$1; shift
tmp=""
trap '[ -z "$tmp" ] || rm -rf -- "$tmp"' EXIT
case "$command" in
  -h|--help) usage ;;
  path) echo "$library" ;;
  add)
    [ "$#" -gt 0 ] || die "add requires a file"
    open_library; status=0
    for file in "$@"; do add_book "$file" || status=1; done
    exit "$status" ;;
  list)
    if [ ! -s "$index" ]; then echo "The library is empty: $library"; exit 0; fi
    awk -F'\t' '{ printf "  %-8s %s  (%s)\n", $3, $1, $5 }' "$index" ;;
  text) [ "$#" -eq 1 ] || die "text requires one id"; require_book "$1"; echo "$library/text/$1.txt" ;;
  done)
    [ "$#" -eq 1 ] || die "done requires one id"
    require_book "$1"; tmp=$(mktemp -d); list_notes > "$tmp/notes"
    [ -s "$tmp/notes" ] || die "No notes yet. Write them in $library/notes first." 1
    report "$tmp/notes" "$library/text/$1.txt" || die "The notes repeat the book's wording. Say it in your own words, then try again." 1
    awk -F'\t' -v OFS='\t' -v id="$1" '$1 == id { $3 = "NOTED" } { print }' "$index" > "$tmp/index"
    cat "$tmp/index" > "$index"; echo "NOTED    $1" ;;
  remove)
    [ "$#" -eq 1 ] || die "remove requires one id"
    require_book "$1"; tmp=$(mktemp -d)
    awk -F'\t' -v id="$1" '$1 != id' "$index" > "$tmp/index"; cat "$tmp/index" > "$index"
    rm -f -- "$library/text/$1.txt"; echo "Removed $1" ;;
  check)
    project=""
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --words) [ "$#" -ge 2 ] || die "--words requires a value"; words=$2; shift 2 ;;
        --words=*) words=${1#*=}; shift ;;
        -*) die "Unknown option: $1" ;;
        *) [ -z "$project" ] || die "Unexpected extra argument: $1"; project=$1; shift ;;
      esac
    done
    case "$words" in ''|*[!0-9]*|0|1|2|3) die "--words must be a number of 4 or more" ;; esac
    [ -z "$project" ] || [ -d "$project" ] || die "Not a directory: $project"
    texts=(); for text in "$library/text"/*.txt; do [ ! -f "$text" ] || texts+=("$text"); done
    [ "${#texts[@]}" -gt 0 ] || { echo "No books in the library; nothing to compare."; exit 0; }
    tmp=$(mktemp -d)
    if [ -z "$project" ]; then list_notes > "$tmp/targets"; what="The notes"
    else
      cd -- "$project"; what="The project"
      if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then git -c core.quotePath=false ls-files --cached --others --exclude-standard
      else find . -type f | sed 's|^\./||'; fi \
        | while IFS= read -r file; do [ ! -f "$file" ] || ! LC_ALL=C grep -qI . -- "$file" 2>/dev/null || printf '%s\n' "$file"; done > "$tmp/targets"
    fi
    if report "$tmp/targets" "${texts[@]}"; then echo "$what share(s) no run of $words words with ${#texts[@]} book(s)."
    else echo "Rewrite these in your own words. A common phrase or a license text can match by chance." >&2; exit 1; fi ;;
  *) echo "Unknown command: $command" >&2; usage >&2; exit 2 ;;
esac

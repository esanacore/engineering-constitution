#!/usr/bin/env bash
set -euo pipefail

# GitHub Actions annotations (a no-op everywhere else); see scripts/lib/ci_annotations.sh.
if [ -f "$(dirname -- "$0")/lib/ci_annotations.sh" ]; then
  # shellcheck source=lib/ci_annotations.sh
  . "$(dirname -- "$0")/lib/ci_annotations.sh"
else
  ci_annotate() { :; }
fi

# Verify the mechanical half of DOCUMENTATION.md's "Drawings" standard
# (ADR-0008, ADR-0010). A plate is optional. A drawing set is required of a
# project that designs a physical part, once its dimensions are determined.
# Whatever is there is checked, because a plate that is still
# the template, loads a font from the network, or shows numbers nobody
# explains is worse than no plate.
#
# What is checked:
#   plate        docs/drawings/plate.svg is not an SVG document, or is missing
#                although docs/drawings/README.md carries a key for it.
#   placeholder  The plate is still the shipped template.
#   disclaimer   The plate does not say it is not a patent. A drawing in the
#                style of a patent plate, carrying an inventor's name, must
#                not be mistakable for a filing.
#   remote       The plate loads something from the network (an http(s) or
#                protocol-relative URL in href, src, or url(...)). Namespace
#                declarations (xmlns) are not loads.
#   key          There is a plate and docs/drawings/README.md is missing, lists fewer than three
#                reference numerals in the table under its "Key" heading,
#                or lists a numeral the plate does not show.
#   readme       README.md does not point at docs/drawings/.
#   physical     The repository holds CAD (.scad, .step, .stp, .stl, .3mf,
#                .FCStd, .f3d, .sldprt, .sldasm, .ipt, .iam) but
#                docs/drawings/README.md has no "Drawing set" section linking
#                a drawing file (.svg or .pdf) that exists, and does not say
#                "Status: dimensions not determined" or "Status: no made parts".
#   version      The section does not state the set's revision, or a linked
#                file is not tracked by Git.
#   titleblock   A linked SVG sheet of the drawing set has no title-block
#                field for revision, scale, units, date, or sheet number.
#   detail       The linked SVG sheets, taken together, show no section view,
#                no parts list (a QTY or QUANTITY column), no material note,
#                no tolerance note, or no projection convention. This is the
#                floor on detail; the plate and formal figure sheets are not
#                inspected.
#
# Which sheets are left alone: the plate is docs/drawings/plate.svg, by that
# path and no other. A formal figure sheet is one whose file name carries the
# word "formal" on its own (formal-fig1.svg, pfe-formal-sheet1.svg) or that
# sits in a directory named formal/. Every other linked SVG is an ordinary
# sheet, whatever its name contains: mounting-plate.svg and fixture.svg are
# held to the title-block rule.
#
# The judgement half -- whether the figure shows the real system, whether a
# drawing set is complete enough to build from, whether both are current --
# stays with human review.
#
# This is governance tooling: a silent bug here removes the guarantee it appears
# to provide (see constitution TESTING.md, "Governance Tooling Must Be Tested").
#
# Exit status:
#   0  no findings (or, without --strict, findings were warnings), or nothing to check
#   1  at least one finding and --strict was passed
#   2  usage or input error

usage() {
  cat <<'USAGE'
Usage:
  check_drawings.sh [--strict] [project-root]

Description:
  Check <project-root>/docs/drawings against DOCUMENTATION.md's "Drawings"
  standard. A plate (plate.svg) is optional. One that exists must be filled
  in, say it is not a patent, load nothing from the network, and have a
  numbered key in docs/drawings/README.md whose numerals all appear on it.
  Where the repository holds CAD, a "Drawing set" section must link drawing
  files that exist and are under version control, and state the revision of
  the set. Each SVG sheet carries a title block, and the set carries a
  section, a parts list, and material, tolerance and projection notes. Until
  the dimensions are determined, write "Status: dimensions not determined" in
  that section; for bought parts only, "Status: no made parts". README.md
  must point at docs/drawings/.

Arguments:
  project-root   Repository root. Default: current directory.

Options:
  --strict    Treat findings as failures instead of warnings.
  -h, --help  Show this help.
USAGE
}

strict=false
root=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --strict) strict=true; shift ;;
    --) shift; break ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      if [ -n "$root" ]; then echo "Unexpected extra argument: $1" >&2; exit 2; fi
      root=$1; shift ;;
  esac
done

root=${root:-.}
if [ ! -d "$root" ]; then
  echo "Project root not found or not a directory: $root" >&2
  exit 2
fi
root=$(CDPATH= cd -- "$root" && pwd)
dir="$root/docs/drawings"
plate="$dir/plate.svg"
key="$dir/README.md"

# Physical component: any CAD file outside vendored and generated trees.
cad=$(find "$root" \
  \( -name .git -o -name constitution -o -name node_modules -o -name .venv -o -name vendor -o -name build -o -name dist \) -prune -o \
  -type f \( -iname '*.scad' -o -iname '*.step' -o -iname '*.stp' -o -iname '*.stl' -o -iname '*.3mf' \
    -o -iname '*.fcstd' -o -iname '*.f3d' -o -iname '*.sldprt' -o -iname '*.sldasm' -o -iname '*.ipt' -o -iname '*.iam' \) \
  -print 2>/dev/null | head -n 1 || true)

if [ ! -d "$dir" ] && [ -z "$cad" ]; then
  echo "No docs/drawings at the repository root and no CAD; nothing to verify."
  exit 0
fi

echo "Drawings check: docs/drawings"
echo

findings=0
report() {
  echo "  PROBLEM  $1: $2"
  findings=$((findings + 1))
}

plate_ok=false
if [ ! -f "$plate" ]; then
  : # Optional. A key with no plate is reported below.
elif ! grep -q '<svg' "$plate"; then
  report plate "docs/drawings/plate.svg is not an SVG document"
else
  plate_ok=true
fi

if [ "$plate_ok" = "true" ]; then
  if grep -q 'constitution-plate-template-placeholder' "$plate"; then
    report placeholder "the plate is still the shipped template; draw the project and remove the marker comment"
  fi

  if ! grep -qi 'not a patent' "$plate"; then
    report disclaimer "the plate does not say it is not a patent"
  fi

  # Remote loads: an http(s) or protocol-relative URL inside href/src (with or
  # without the xlink: prefix) or a CSS url(...). xmlns declarations are
  # namespace names, not loads, and are dropped first.
  remote=$(sed -E 's/xmlns(:[A-Za-z]+)?="[^"]*"//g' "$plate" \
    | grep -oiE "((xlink:)?href|src)[[:space:]]*=[[:space:]]*[\"'](https?:)?//[^\"']*|url\([[:space:]]*[\"']?(https?:)?//[^)\"']*" \
    | head -n 5 || true)
  if [ -n "$remote" ]; then
    while IFS= read -r hit; do
      [ -n "$hit" ] || continue
      report remote "the plate loads from the network: $hit"
    done <<< "$remote"
  fi
fi

# The key: table rows whose first cell is a number.
numerals=""
if [ ! -f "$key" ]; then
  if [ -f "$plate" ]; then
    report key "docs/drawings/README.md is missing (it holds the plate's numbered key)"
  fi
else
  # Rows of the table under the "Key" heading (any level), up to the next
  # heading of the same or a higher level. Other tables in the file, such as
  # a numbered sheet list, are not reference numerals.
  numerals=$(awk '
    /^#+[ \t]/ {
      level = index($0, " ") - 1
      if (insec && level <= seclevel) insec = 0
      if (tolower($0) ~ /^#+[ \t]+key[ \t]*$/) { insec = 1; seclevel = level; next }
    }
    insec && /^\|[ \t]*[0-9]+[ \t]*\|/ {
      n = $0; sub(/^\|[ \t]*/, "", n); sub(/[ \t]*\|.*$/, "", n); print n
    }
  ' "$key" | sort -n -u || true)
  count=$(printf '%s\n' "$numerals" | grep -c . || true)
  if [ ! -f "$plate" ]; then
    if [ "$count" -gt 0 ]; then
      report plate "docs/drawings/plate.svg is missing, but docs/drawings/README.md carries a key for it"
    fi
  elif [ "$count" -lt 3 ]; then
    report key "docs/drawings/README.md lists $count reference numeral(s) under its \"Key\" heading; a plate needs at least 3"
  elif [ "$plate_ok" = "true" ]; then
    while IFS= read -r n; do
      [ -n "$n" ] || continue
      if ! grep -qE ">[[:space:]]*$n[[:space:]]*<" "$plate"; then
        report key "the key lists $n but the plate does not show it"
      fi
    done <<< "$numerals"
  fi
fi

if [ ! -d "$dir" ]; then
  : # Reported below: there is CAD and nothing that documents it.
elif [ -f "$root/README.md" ]; then
  if ! grep -q 'docs/drawings/' "$root/README.md"; then
    report readme "README.md does not point at docs/drawings/"
  fi
else
  report readme "no README.md to point at docs/drawings/ from"
fi

if [ -n "$cad" ]; then
  cad_rel=${cad#"$root"/}
  in_git=$(git -C "$root" rev-parse --is-inside-work-tree 2>/dev/null || true)
  set_ok=false
  linked=false
  excused=false
  sheets=()
  if [ -f "$key" ]; then
    # Links inside the "Drawing set" section (any heading level), up to the
    # next heading of the same or a higher level.
    section=$(awk '
      /^#+[ \t]/ {
        level = index($0, " ") - 1
        if (insec && level <= seclevel) insec = 0
        if (tolower($0) ~ /drawing set/) { insec = 1; seclevel = level; next }
      }
      insec { print }
    ' "$key")
    links=$(awk '
      {
        line = $0
        while (match(line, /\]\([^)]*\)/)) {
          print substr(line, RSTART + 2, RLENGTH - 3)
          line = substr(line, RSTART + RLENGTH)
        }
      }
    ' <<< "$section")
    if grep -qiE 'status:[*_ ]*(dimensions not determined|no made parts)' <<< "$section"; then excused=true; fi
    while IFS= read -r target; do
      [ -n "$target" ] || continue
      target=${target%%#*}
      target=${target%% *}
      case "$target" in
        *.svg|*.SVG|*.pdf|*.PDF)
          case "$target" in
            http://*|https://*) continue ;;
          esac
          linked=true
          if [ -f "$dir/$target" ]; then
            set_ok=true
            if [ "$in_git" = "true" ] && ! git -C "$dir" ls-files --error-unmatch -- "$target" >/dev/null 2>&1; then
              report version "$target is not under version control"
            fi
            case "$target" in
              *.svg|*.SVG) sheets+=("$target") ;;
            esac
          fi
          ;;
      esac
    done <<< "$links"
  fi
  if [ "$set_ok" = "true" ]; then
    if ! grep -qiE 'revision[^a-z0-9]*[a-z0-9]' <<< "$section"; then
      report version "the \"Drawing set\" section of docs/drawings/README.md does not state the revision of the set"
    fi
  elif [ "$linked" = "true" ] || [ "$excused" = "false" ]; then
    report physical "CAD found ($cad_rel) but docs/drawings/README.md has no \"Drawing set\" section linking a drawing file (.svg or .pdf) that exists; if it is too early, write \"Status: dimensions not determined\" there, or \"Status: no made parts\""
  fi

  # The floor on detail. SVG sheets are text, so the words a complete set must
  # carry can be looked for. Formal figure sheets and the plate are figures
  # only and are skipped. A set linked only as PDF cannot be inspected here.
  #
  # The plate is skipped by its path, and a formal figure by the word "formal"
  # standing alone in its name or as a directory. Matching on a substring would
  # also skip mounting-plate.svg and fixture.svg, which are ordinary sheets.
  inspected=0
  all_text=""
  for sheet in ${sheets[@]+"${sheets[@]}"}; do
    [ "$dir/$sheet" -ef "$plate" ] && continue
    lower=$(printf '%s' "$sheet" | tr 'A-Z' 'a-z')
    stem=${lower##*/}
    stem=$(printf '%s' "${stem%.svg}" | tr '_. ' '---')
    case "-$stem-" in
      *-formal-*) continue ;;
    esac
    case "/$lower" in
      */formal/*) continue ;;
    esac
    inspected=$((inspected + 1))
    body=$(tr 'A-Z' 'a-z' < "$dir/$sheet")
    all_text="$all_text $body"
    missing=""
    for field in revision scale units date sheet; do
      case "$body" in
        *"$field"*) ;;
        *) missing="$missing $field" ;;
      esac
    done
    if [ -n "$missing" ]; then
      report titleblock "$sheet has no title-block field for:$missing"
    fi
  done
  if [ "$inspected" -gt 0 ]; then
    missing=""
    # Each entry is "word[|word...]:what is missing"; any one of the words will do.
    for need in "section:a section view" "qty|quantity:a parts list" "material:a material note" "tolerance:a tolerance note" "projection:the projection convention"; do
      words=${need%%:*}
      found=false
      while [ -n "$words" ]; do
        word=${words%%|*}
        case "$all_text" in
          *"$word"*) found=true ;;
        esac
        case "$words" in
          *"|"*) words=${words#*|} ;;
          *) words="" ;;
        esac
      done
      if [ "$found" = "false" ]; then
        missing="$missing ${need#*:};"
      fi
    done
    if [ -n "$missing" ]; then
      report detail "the drawing set is missing:${missing%;}"
    fi
  fi
fi

if [ "$findings" -eq 0 ]; then
  [ "$plate_ok" = "false" ] || echo "  OK       plate and key"
  if [ -n "$cad" ] && [ "$set_ok" = "true" ]; then
    echo "  OK       a drawing set for the physical component"
  fi
  if [ -n "$cad" ] && [ "$set_ok" = "false" ]; then
    echo "  OK       no drawing set yet, for the stated reason"
  fi
  echo "  OK       README pointer"
  echo
  echo "docs/drawings meets the mechanical Drawings checks."
  exit 0
fi

echo
echo "$findings finding(s) against DOCUMENTATION.md's \"Drawings\" standard."
if [ "$strict" = "true" ]; then
  echo "FAIL: drawings problems (--strict)."
  ci_annotate error "check_drawings.sh: $findings drawings finding(s) in docs/drawings"
  exit 1
fi
echo "WARN: drawings problems (pass --strict to enforce)."
ci_annotate warning "check_drawings.sh: $findings drawings finding(s) in docs/drawings (pass --strict to enforce)"
exit 0

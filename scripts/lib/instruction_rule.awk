# Insert one list item into a Markdown file, after the list item that contains
# a given phrase. Used by scripts/add_instruction_rule.sh. POSIX awk only.
#
# Environment:
#   RULE     the rule text, one line
#   LABEL    label for files whose items read "**Label**: text" (may be empty)
#   MARKER   phrase that means the file already carries the rule
#   AFTER    phrases to insert after, one per line, in order of preference
#
# -v final_newline=1 says the file ends with a newline, which awk cannot see.
#
# The new file goes to standard output. The first line of the file named by
# -v status=... says what happened:
#   PRESENT | ADDED <line> <renumbered> | NO_PLACE | NO_LABEL

# Width in columns: Markdown reads a tab as moving to the next multiple of 4.
function columns(s,  w, q) {
  w = 0
  for (q = 1; q <= length(s); q++) w += (substr(s, q, 1) == "\t") ? 4 - w % 4 : 1
  return w
}
function lead_of(s) { match(s, /^[ \t]*/); return substr(s, 1, RLENGTH) }
function indent_of(s) { return columns(lead_of(s)) }
function blank(s) { return s ~ /^[ \t]*$/ }
function is_item(k) { return !skip[k] && line[k] ~ /^[ \t]*([-*+]|[0-9]+[.)])[ \t]+[^ \t]/ }
function prefix_of(k) { match(line[k], /^[ \t]*([-*+]|[0-9]+[.)])[ \t]+/); return substr(line[k], 1, RLENGTH) }
function content_of(k) { return columns(prefix_of(k)) }
function marker_of(k,  s) {
  s = substr(line[k], length(lead_of(line[k])) + 1)
  match(s, /^([-*+]|[0-9]+[.)])/)
  return substr(s, 1, RLENGTH)
}
# Move line k right by some columns. Where its indentation or the gap after its
# marker uses tabs, they become spaces, because a tab's width depends on where
# it starts.
function shift_right(k, by,  p, lead, mark) {
  p = is_item(k) ? prefix_of(k) : lead_of(line[k])
  if (index(p, "\t")) {
    lead = lead_of(p); mark = is_item(k) ? marker_of(k) : ""
    line[k] = sprintf("%*s%s%*s", columns(lead), "", mark, columns(p) - columns(lead) - length(mark), "") substr(line[k], length(p) + 1)
  }
  line[k] = sprintf("%*s", by, "") line[k]
}
# The same for a line of code inside an item: only the indentation that places
# it in the item changes, and the code after it is copied as it is.
function shift_code(k, by, base,  q) {
  for (q = 0; q < length(line[k]) && columns(substr(line[k], 1, q)) < base; q++);
  line[k] = sprintf("%*s", columns(substr(line[k], 1, q)) + by, "") substr(line[k], q + 1)
}
# A line that ends a paragraph even with no blank line before it.
function breaks(k) { return skip[k] || line[k] ~ /^ ? ? ?(#|```|~~~|<!--|\|)/ }
function norm(s) { gsub(/[ \t]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return tolower(s) }

# The last line of the item that starts at k: wrapped lines, nested items, and
# indented blocks belong to it.
function item_end(k,  c, e, j, n) {
  c = content_of(k); e = k
  for (j = k + 1; j <= total; j++) {
    if (blank(line[j])) {
      for (n = j; n <= total && blank(line[n]); n++);
      if (n <= total && indent_of(line[n]) >= c) { j = n; e = n; continue }
      break
    }
    if (indent_of(line[j]) >= c) { e = j; continue }
    if (is_item(j) || breaks(j)) break
    e = j
  }
  return e
}

# The item's own text, without nested items, unwrapped.
function item_text(k,  t, j, e) {
  e = item_end(k); t = substr(line[k], length(prefix_of(k)) + 1)
  for (j = k + 1; j <= e; j++) {
    if (blank(line[j]) || is_item(j) || breaks(j)) break
    t = t " " line[j]
  }
  return t
}

function finish(message,  k, ended) {
  print message > status
  for (k = 1; k <= total; k++) {
    ended = (k < total || final_newline)
    printf "%s%s", line[k], (ended ? (cr[k] ? "\r\n" : "\n") : "")
    if (k in text_after) printf "%s%s%s", (ended ? "" : eol), text_after[k], (ended ? eol : "")
  }
}

{ if (sub(/\r$/, "")) { crlf++; cr[NR] = 1 } line[NR] = $0 }

END {
  # Every line keeps its own ending; new text takes the more common one.
  total = NR; eol = (crlf * 2 > total - !final_newline) ? "\r\n" : "\n"

  # Fenced code and HTML comments hold examples, not instructions.
  for (k = 1; k <= total; k++) {
    if (fence != "") {
      skip[k] = 1
      if (line[k] ~ ("^[ \t]*" fence)) fence = ""
    } else if (comment) {
      skip[k] = 1
      if (line[k] ~ /-->/) comment = 0
    } else if (line[k] ~ /^[ \t]*(```|~~~)/) {
      skip[k] = 1; fence = (line[k] ~ /^[ \t]*```/) ? "```" : "~~~"
    } else if (line[k] ~ /^[ \t]*<!--/) {
      skip[k] = 1; if (line[k] !~ /-->/) comment = 1
    }
    if (!skip[k]) whole = whole " " line[k]
  }
  if (index(norm(whole), norm(ENVIRON["MARKER"]))) { finish("PRESENT"); exit }

  count = split(ENVIRON["AFTER"], phrases, "\n")
  for (p = 1; p <= count && !at; p++) {
    if (phrases[p] == "") continue
    for (k = 1; k <= total && !at; k++)
      if (is_item(k) && index(norm(item_text(k)), norm(phrases[p]))) at = k
  }
  if (!at) { finish("NO_PLACE"); exit }

  text = ENVIRON["RULE"]
  first = substr(line[at], length(prefix_of(at)) + 1)
  if (first ~ /^\*\*[^*]+\*\*:/ || first ~ /^\*\*[^*]+:\*\*/) {
    if (ENVIRON["LABEL"] == "") { finish("NO_LABEL"); exit }
    text = (first ~ /^\*\*[^*]+:\*\*/) ? "**" ENVIRON["LABEL"] ":** " text : "**" ENVIRON["LABEL"] "**: " text
  }

  ind = indent_of(line[at]); lead = lead_of(line[at])
  mark = marker_of(at); gap = substr(prefix_of(at), length(lead) + length(mark) + 1)
  end = item_end(at)

  # A list with blank lines between its items keeps them.
  for (n = end + 1; n <= total && blank(line[n]); n++);
  loose = (n > end + 1 && n <= total && is_item(n) && indent_of(line[n]) == ind)
  if (!loose && at > 2 && blank(line[at - 1])) {
    for (n = at - 1; n > 0 && blank(line[n]); n--);
    loose = (n > 0 && !skip[n] && (is_item(n) || indent_of(line[n]) > ind))
  }

  renumbered = 0
  if (mark ~ /^[0-9]/) {
    number = mark + 0; delim = substr(mark, length(mark)); last = number
    for (n = end + 1; n <= total; n = stop + 1) {
      while (n <= total && blank(line[n])) n++
      if (n > total || !is_item(n) || indent_of(line[n]) != ind) break
      m = marker_of(n)
      if (m !~ /^[0-9]/ || substr(m, length(m)) != delim || m + 0 != last + 1) {
        # "1. 1. 1." numbering: every item keeps the same number.
        if (n > end && last == number && m ~ /^[0-9]/ && m + 0 == number) same = 1
        break
      }
      stop = item_end(n); last = m + 0; c = content_of(n)
      line[n] = lead_of(line[n]) (last + 1) delim substr(line[n], length(lead_of(line[n])) + length(m) + 1)
      # "9." became "10.": what is nested under it moves right with it.
      grown = content_of(n) - c
      depth = 1; base[1] = c; code = 0
      for (j = n + 1; grown > 0 && j <= stop; j++) {
        if (blank(line[j])) continue
        w = indent_of(line[j])
        while (depth > 1 && w < base[depth]) depth--
        # Four columns further in, after a blank line or a fence, is an indented code block.
        code = !skip[j] && w >= base[depth] + 4 && (code || blank(line[j - 1]) || skip[j - 1])
        wider = (!skip[j] && !code && is_item(j)) ? content_of(j) : 0
        if (w >= c) { if (skip[j] || code) shift_code(j, grown, base[depth]); else shift_right(j, grown) }
        if (wider) base[++depth] = wider
      }
      renumbered++
    }
    if (!same) mark = (number + 1) delim
  }

  text_after[end] = (loose ? eol : "") lead mark gap text
  finish("ADDED " (end + 1 + (loose ? 1 : 0)) " " renumbered)
}

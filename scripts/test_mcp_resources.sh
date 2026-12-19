#!/usr/bin/env bash
set -euo pipefail

# Tests that the MCP server (mcp-server/index.js) cannot drift behind the
# repository: it must expose every root standards document as a resource,
# report the framework's VERSION rather than a hardcoded one, and keep its
# package manifests' version aligned with VERSION.

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
index="$repo_root/mcp-server/index.js"
fail() { echo "FAIL: $*"; exit 1; }

echo "Test 1: every root standards document is an MCP resource"
standards=(CONSTITUTION.md AI_WORKFLOW.md INTEGRATION.md TESTING.md DOCUMENTATION.md SECURITY.md OPERATIONS.md ARCHITECTURE.md RELEASES.md CODE_STYLE.md TODO_GUIDELINES.md KNOWLEDGE_SOURCES.md sources/STYLE_GUIDES.md)
for doc in "${standards[@]}"; do
  [ -f "$repo_root/$doc" ] || fail "$doc does not exist in the repository (update this test's list)"
  grep -qF "path: \"$doc\"" "$index" || fail "mcp-server/index.js does not expose $doc"
done
echo "PASS (${#standards[@]} documents)"

echo "Test 2: every resource path points at a file that exists"
while IFS= read -r p; do
  [ -f "$repo_root/$p" ] || fail "index.js exposes $p, which does not exist"
done < <(grep -oE 'path: "[^"]+"' "$index" | sed -E 's/path: "([^"]+)"/\1/')
echo "PASS"

echo "Test 3: the server version comes from VERSION, not a literal"
grep -q 'readFrameworkVersion' "$index" || fail "index.js does not read the VERSION file"
grep -q 'version: FRAMEWORK_VERSION' "$index" || fail "server version is not FRAMEWORK_VERSION"
if grep -qE 'version: "[0-9]+\.[0-9]+\.[0-9]+"' "$index"; then fail "index.js still carries a hardcoded server version"; fi
echo "PASS"

echo "Test 4: package.json and package-lock.json versions equal VERSION"
expected=$(tr -d '\r\n' < "$repo_root/VERSION")
for f in package.json package-lock.json; do
  grep -qF "\"version\": \"$expected\"" "$repo_root/mcp-server/$f" || fail "mcp-server/$f version is not $expected"
done
echo "PASS"

echo "Test 5: only listed private notes are served, never book text or other files"
if command -v node >/dev/null 2>&1 && [ -d "$repo_root/mcp-server/node_modules" ]; then
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$tmp/library/notes/deep" "$tmp/library/text"
  echo "general note" > "$tmp/library/notes/deep/a topic.md"; echo "book text" > "$tmp/library/text/book.md"
  ask() { # ask <method> <params>
    printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"0"}}}' \
      '{"jsonrpc":"2.0","method":"notifications/initialized"}' "{\"jsonrpc\":\"2.0\",\"id\":2,\"method\":\"$1\",\"params\":$2}" \
      | CONSTITUTION_LIBRARY="$tmp/library" node "$index" 2>/dev/null | grep '"id":2'
  }
  out=$(ask resources/list '{}')
  case "$out" in *"constitution://library/deep/a%20topic.md"*) ;; *) fail "the note is not listed: $out" ;; esac
  case "$out" in *book.md*) fail "book text is listed" ;; esac
  out=$(ask resources/read '{"uri":"constitution://library/deep/a%20topic.md"}')
  case "$out" in *"general note"*) ;; *) fail "the note was not served: $out" ;; esac
  for uri in ../text/book.md deep/../../text/book.md %2e%2e/text/book.md; do
    out=$(ask resources/read "{\"uri\":\"constitution://library/$uri\"}")
    case "$out" in *"book text"*) fail "$uri reached a file outside the notes" ;; *'"error"'*) ;; *) fail "unexpected answer: $out" ;; esac
  done
  echo "PASS"
else
  echo "SKIPPED (node or mcp-server/node_modules is missing)"
fi

echo "ALL TESTS PASSED"

#!/usr/bin/env bash
# Verify the artifact's embedded script parses before shipping a change.
# Usage: ./check.sh
set -euo pipefail

FILE="${1:-index.html}"

if [ ! -f "$FILE" ]; then
  echo "check.sh: file not found: $FILE" >&2
  exit 1
fi

TMP="$(mktemp /tmp/ops-snapshot.XXXXXX.js)"
trap 'rm -f "$TMP"' EXIT

# Extract everything between <script> and </script> and syntax-check it.
awk '/<script>/{f=1;next} /<\/script>/{f=0} f' "$FILE" > "$TMP"

if node --check "$TMP"; then
  echo "CHECK_OK"
else
  echo "CHECK_FAILED" >&2
  exit 1
fi

# Show the tools the file references, for keeping the mcp_tools allowlist in sync.
echo "--- mcp_tools referenced ($(grep -oE 'mcp__[A-Za-z]+__[A-Za-z_]+' "$FILE" | sort -u | wc -l | tr -d ' ')) ---"
grep -oE 'mcp__[A-Za-z]+__[A-Za-z_]+' "$FILE" | sort -u

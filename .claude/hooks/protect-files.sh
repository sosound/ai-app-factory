#!/usr/bin/env bash
set -euo pipefail

INPUT="$(cat || true)"
FILE_PATH="$(printf '%s' "$INPUT" | python3 - <<'PY'
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    print("")
    raise SystemExit(0)

tool_input = data.get("tool_input") or {}
print(tool_input.get("file_path", ""))
PY
)"

case "$FILE_PATH" in
  .env|.env.*|secrets/*)
    cat <<'JSON'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Do not read or modify secrets."
  }
}
JSON
    ;;
  *)
    exit 0
    ;;
esac

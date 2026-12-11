#!/usr/bin/env bash
# PreToolUse(Edit|Write|NotebookEdit): protect data dirs and secrets. Exit 2 = block.
p=$(python3 -c 'import json,sys; i=json.load(sys.stdin).get("tool_input",{}); print(i.get("file_path") or i.get("notebook_path") or "")' 2>/dev/null)
case "$p" in
  */data/*|*/.env|*/.env.*|*kaggle.json) echo "file guard: '$p' is protected (data/secrets)." >&2; exit 2;;
esac
exit 0

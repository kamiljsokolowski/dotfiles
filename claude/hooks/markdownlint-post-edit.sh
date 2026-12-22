#!/usr/bin/env bash
# PostToolUse hook: lint an edited Markdown file and feed violations back to Claude.
# Why: a hook failure must never block an edit, so the script always exits 0.
set -u

config="$(cd "$(dirname "$0")" && pwd)/markdownlint-cli2.jsonc"
file=$(jq -r '.tool_input.file_path // empty')

[[ "$file" == *.md ]] || exit 0
[[ -f "$file" ]] || exit 0

root=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null || dirname "$file")
output=$(cd "$root" && markdownlint-cli2 --config "$config" "$file" 2>&1) || {
	jq -n --arg f "$file" --arg o "$output" \
		'{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: ("markdownlint issues in " + $f + ":\n" + $o)}}'
}
exit 0

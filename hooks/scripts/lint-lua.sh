#!/bin/bash
# Lint Lua files after Write/Edit operations
# Returns linting results as system message for Claude

set -euo pipefail

# Read hook input
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name // empty')
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# Only lint .lua files
if [[ -z "$file_path" || ! "$file_path" =~ \.lua$ ]]; then
    exit 0
fi

# Check if file exists
if [[ ! -f "$file_path" ]]; then
    exit 0
fi

# Check if luacheck is available
if ! command -v luacheck &> /dev/null; then
    echo '{"systemMessage": "Note: luacheck not installed. Run `brew install luacheck` for Lua linting."}'
    exit 0
fi

# Run luacheck
lint_output=$(luacheck "$file_path" --no-color 2>&1) || lint_exit=$?
lint_exit=${lint_exit:-0}

if [[ $lint_exit -eq 0 ]]; then
    # No issues
    echo '{"systemMessage": "Lua lint: No issues found in '"$file_path"'"}'
elif [[ $lint_exit -eq 1 ]]; then
    # Warnings found
    # Format output for readability
    formatted=$(echo "$lint_output" | tail -n +2 | head -20)
    echo "{\"systemMessage\": \"Lua lint warnings in $file_path:\\n$formatted\"}"
else
    # Errors found
    formatted=$(echo "$lint_output" | tail -n +2 | head -20)
    echo "{\"systemMessage\": \"Lua lint errors in $file_path:\\n$formatted\"}"
fi

exit 0

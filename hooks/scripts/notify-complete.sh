#!/bin/bash
# Send macOS notification when Claude completes a task
# Triggered on Stop event

set -euo pipefail

# Read hook input (not used currently, but available if needed)
input=$(cat)

# Check if we're on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    exit 0
fi

# Get project directory name for context
project_name="${CLAUDE_PROJECT_DIR##*/}"
if [[ -z "$project_name" ]]; then
    project_name="Claude Code"
fi

# Send notification via osascript
osascript -e "display notification \"Task completed in $project_name\" with title \"Claude Code\" sound name \"Glass\"" 2>/dev/null || true

exit 0

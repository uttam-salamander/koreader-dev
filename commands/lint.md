---
description: Run luacheck on Lua files
argument-hint: [file-or-directory]
allowed-tools: Bash(luacheck:*), Glob
---

Run luacheck linter on Lua files.

Target: $ARGUMENTS (defaults to current directory if not specified)

Steps:
1. If target is a directory, find all .lua files
2. Run luacheck on each file
3. Report warnings and errors
4. Suggest fixes for common issues

If luacheck is not installed, inform user:
```bash
# Install via Homebrew
brew install luacheck

# Or via luarocks
luarocks install luacheck
```

Common luacheck warnings for KOReader plugins:
- W211: Unused local variable
- W212: Unused argument
- W311: Value assigned but unused
- W411: Redefining local variable
- W611: Line too long

After linting, summarize:
- Total files checked
- Errors found (critical)
- Warnings found (should fix)
- Clean files

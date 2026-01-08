---
description: Create new KOReader plugin boilerplate
argument-hint: [plugin-name]
allowed-tools: Write, Bash(mkdir:*)
---

Create a new KOReader plugin with the following structure:

Plugin name: $ARGUMENTS (convert to lowercase, replace spaces with underscores)

Create directory: `$ARGUMENTS.koplugin/`

Create `_meta.lua`:
```lua
local _ = require("gettext")
return {
    name = "$ARGUMENTS",
    fullname = _("$ARGUMENTS"),
    description = _([[Description of plugin functionality.]]),
}
```

Create `main.lua` with:
- WidgetContainer extension
- init() with menu registration
- loadSettings() and saveSettings() functions
- addToMainMenu() with placeholder menu items
- onFlushSettings() handler

Use the koreader-plugin-dev skill for reference patterns.

After creating files, show the user:
1. Plugin structure created
2. Next steps to customize
3. How to install in KOReader

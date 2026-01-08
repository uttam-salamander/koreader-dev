# KOReader Plugin Patterns

Common patterns and best practices for KOReader plugin development.

## Plugin with Persistent Data

Track data across sessions:

```lua
local DataStorage = require("datastorage")
local LuaSettings = require("luasettings")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local _ = require("gettext")

local DataPlugin = WidgetContainer:extend{
    name = "dataplugin",
    is_doc_only = false,
}

function DataPlugin:init()
    self:loadSettings()
    self.ui.menu:registerToMainMenu(self)
end

function DataPlugin:loadSettings()
    local path = DataStorage:getSettingsDir() .. "/dataplugin.lua"
    self.settings = LuaSettings:open(path)

    -- Load with defaults
    self.data = {
        entries = self.settings:readSetting("entries") or {},
        last_sync = self.settings:readSetting("last_sync") or 0,
        preferences = self.settings:readSetting("preferences") or {
            notifications = true,
            theme = "default",
        },
    }
end

function DataPlugin:saveSettings()
    self.settings:saveSetting("entries", self.data.entries)
    self.settings:saveSetting("last_sync", self.data.last_sync)
    self.settings:saveSetting("preferences", self.data.preferences)
    self.settings:flush()
end

-- Auto-save on KOReader settings flush
function DataPlugin:onFlushSettings()
    self:saveSettings()
end

return DataPlugin
```

## CRUD Operations Pattern

Create, read, update, delete entries:

```lua
function DataPlugin:addEntry(entry)
    entry.id = os.time()  -- Simple ID generation
    entry.created = os.date("%Y-%m-%d %H:%M")
    table.insert(self.data.entries, entry)
    self:saveSettings()
    return entry
end

function DataPlugin:getEntry(id)
    for _, entry in ipairs(self.data.entries) do
        if entry.id == id then
            return entry
        end
    end
    return nil
end

function DataPlugin:updateEntry(id, updates)
    for i, entry in ipairs(self.data.entries) do
        if entry.id == id then
            for k, v in pairs(updates) do
                entry[k] = v
            end
            entry.modified = os.date("%Y-%m-%d %H:%M")
            self:saveSettings()
            return entry
        end
    end
    return nil
end

function DataPlugin:deleteEntry(id)
    for i, entry in ipairs(self.data.entries) do
        if entry.id == id then
            table.remove(self.data.entries, i)
            self:saveSettings()
            return true
        end
    end
    return false
end
```

## List View Pattern

Display and interact with a list:

```lua
local Menu = require("ui/widget/menu")
local UIManager = require("ui/uimanager")

function DataPlugin:showList()
    local item_table = {}

    for _, entry in ipairs(self.data.entries) do
        table.insert(item_table, {
            text = entry.title,
            mandatory = entry.created,
            entry = entry,  -- Store reference
            callback = function()
                self:showEntry(entry)
            end,
            hold_callback = function()
                self:showEntryOptions(entry)
            end,
        })
    end

    -- Empty state
    if #item_table == 0 then
        table.insert(item_table, {
            text = _("No entries yet"),
            enabled = false,
        })
    end

    self.list_menu = Menu:new{
        title = _("Entries"),
        item_table = item_table,
        close_callback = function()
            UIManager:close(self.list_menu)
        end,
    }
    UIManager:show(self.list_menu)
end
```

## Form Input Pattern

Multi-field data entry:

```lua
local MultiInputDialog = require("ui/widget/multiinputdialog")

function DataPlugin:showAddForm()
    local dialog
    dialog = MultiInputDialog:new{
        title = _("Add Entry"),
        fields = {
            {
                text = "",
                hint = _("Title"),
            },
            {
                text = "",
                hint = _("Description"),
                allow_newline = true,
            },
            {
                text = "0",
                hint = _("Value"),
                input_type = "number",
            },
        },
        buttons = {{
            {
                text = _("Cancel"),
                callback = function()
                    UIManager:close(dialog)
                end,
            },
            {
                text = _("Add"),
                is_enter_default = true,
                callback = function()
                    local fields = dialog:getFields()
                    local entry = {
                        title = fields[1],
                        description = fields[2],
                        value = tonumber(fields[3]) or 0,
                    }
                    self:addEntry(entry)
                    UIManager:close(dialog)
                    self:showList()  -- Refresh list
                end,
            },
        }},
    }
    UIManager:show(dialog)
end
```

## Confirmation Pattern

Confirm destructive actions:

```lua
local ConfirmBox = require("ui/widget/confirmbox")

function DataPlugin:confirmDelete(entry)
    UIManager:show(ConfirmBox:new{
        text = T(_("Delete \"%1\"?"), entry.title),
        ok_text = _("Delete"),
        ok_callback = function()
            self:deleteEntry(entry.id)
            self:showList()  -- Refresh
        end,
    })
end
```

## Context Menu Pattern

Long-press options:

```lua
local ButtonDialog = require("ui/widget/buttondialog")

function DataPlugin:showEntryOptions(entry)
    local dialog
    dialog = ButtonDialog:new{
        title = entry.title,
        buttons = {
            {{
                text = _("Edit"),
                callback = function()
                    UIManager:close(dialog)
                    self:showEditForm(entry)
                end,
            }},
            {{
                text = _("Duplicate"),
                callback = function()
                    UIManager:close(dialog)
                    local copy = {}
                    for k, v in pairs(entry) do
                        copy[k] = v
                    end
                    copy.title = copy.title .. " (copy)"
                    self:addEntry(copy)
                    self:showList()
                end,
            }},
            {{
                text = _("Delete"),
                callback = function()
                    UIManager:close(dialog)
                    self:confirmDelete(entry)
                end,
            }},
            {{
                text = _("Cancel"),
                callback = function()
                    UIManager:close(dialog)
                end,
            }},
        },
    }
    UIManager:show(dialog)
end
```

## Settings Toggle Pattern

Boolean preferences:

```lua
function DataPlugin:addToMainMenu(menu_items)
    menu_items.dataplugin = {
        text = _("Data Plugin"),
        sorting_hint = "tools",
        sub_item_table = {
            {
                text = _("Enable Notifications"),
                checked_func = function()
                    return self.data.preferences.notifications
                end,
                callback = function()
                    self.data.preferences.notifications =
                        not self.data.preferences.notifications
                    self:saveSettings()
                end,
            },
            {
                text = _("Theme"),
                sub_item_table = self:buildThemeMenu(),
            },
        },
    }
end

function DataPlugin:buildThemeMenu()
    local themes = {"default", "dark", "light"}
    local items = {}

    for _, theme in ipairs(themes) do
        table.insert(items, {
            text = theme,
            checked_func = function()
                return self.data.preferences.theme == theme
            end,
            callback = function()
                self.data.preferences.theme = theme
                self:saveSettings()
            end,
        })
    end

    return items
end
```

## Reading Statistics Pattern

Track reading activity:

```lua
local ReaderPlugin = WidgetContainer:extend{
    name = "readerplugin",
    is_doc_only = true,  -- Only active with open document
}

function ReaderPlugin:init()
    self:loadSettings()
    self.session_start = os.time()
    self.session_pages = 0
    self.ui.menu:registerToMainMenu(self)
end

function ReaderPlugin:onPageUpdate(page)
    self.session_pages = self.session_pages + 1
    -- Track page in history
    local doc_path = self.ui.document.file
    self.data.history[doc_path] = self.data.history[doc_path] or {}
    table.insert(self.data.history[doc_path], {
        page = page,
        time = os.time(),
    })
end

function ReaderPlugin:onCloseDocument()
    local session_time = os.time() - self.session_start
    local doc_path = self.ui.document.file

    -- Update totals
    self.data.totals[doc_path] = self.data.totals[doc_path] or {
        time = 0,
        pages = 0,
        sessions = 0,
    }
    self.data.totals[doc_path].time =
        self.data.totals[doc_path].time + session_time
    self.data.totals[doc_path].pages =
        self.data.totals[doc_path].pages + self.session_pages
    self.data.totals[doc_path].sessions =
        self.data.totals[doc_path].sessions + 1

    self:saveSettings()
end
```

## Async Operation Pattern

Non-blocking operations:

```lua
local UIManager = require("ui/uimanager")

function DataPlugin:syncData()
    -- Show progress
    local InfoMessage = require("ui/widget/infomessage")
    local progress = InfoMessage:new{
        text = _("Syncing..."),
    }
    UIManager:show(progress)

    -- Schedule async work
    UIManager:scheduleIn(0.1, function()
        -- Do work here
        local success = self:performSync()

        -- Close progress
        UIManager:close(progress)

        -- Show result
        if success then
            UIManager:show(InfoMessage:new{
                text = _("Sync complete!"),
                timeout = 2,
            })
        else
            UIManager:show(InfoMessage:new{
                text = _("Sync failed"),
                timeout = 2,
            })
        end
    end)
end
```

## Date/Time Formatting

```lua
-- Format timestamp
local function formatDate(timestamp)
    return os.date("%Y-%m-%d", timestamp)
end

local function formatTime(timestamp)
    return os.date("%H:%M", timestamp)
end

local function formatDateTime(timestamp)
    return os.date("%Y-%m-%d %H:%M", timestamp)
end

-- Format duration (seconds)
local function formatDuration(seconds)
    local hours = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)

    if hours > 0 then
        return string.format("%dh %dm", hours, mins)
    else
        return string.format("%dm", mins)
    end
end
```

## Error Handling Pattern

```lua
local logger = require("logger")

function DataPlugin:safeOperation(func, ...)
    local ok, result = pcall(func, ...)
    if not ok then
        logger.err("DataPlugin error:", result)
        UIManager:show(InfoMessage:new{
            text = _("An error occurred. Check logs for details."),
            icon = "notice-warning",
        })
        return nil
    end
    return result
end

-- Usage
function DataPlugin:loadData()
    return self:safeOperation(function()
        -- Potentially failing code
        local data = self:parseFile(path)
        return data
    end)
end
```

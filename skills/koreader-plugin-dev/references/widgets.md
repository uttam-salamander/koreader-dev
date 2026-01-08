# KOReader Widget Reference

Complete reference for KOReader UI widgets.

## Widget Hierarchy

```
Widget (base)
├── WidgetContainer
│   ├── InputContainer (handles input events)
│   └── MovableContainer (draggable widgets)
├── TextWidget (single line text)
├── TextBoxWidget (multi-line text)
├── ImageWidget (images)
├── ProgressWidget (progress bars)
└── ButtonWidget (clickable buttons)
```

## InfoMessage

Simple notification popup.

```lua
local InfoMessage = require("ui/widget/infomessage")

UIManager:show(InfoMessage:new{
    text = _("Message text"),
    timeout = 3,                    -- Auto-dismiss seconds (nil = manual)
    icon = "notice-info",           -- Icon name (optional)
    width = Screen:getWidth() * 0.8, -- Custom width (optional)
    height = nil,                   -- Auto-calculated
    show_icon = true,               -- Show icon (default true)
    dismissable = true,             -- Can be dismissed by tap
})
```

**Icons available**: `notice-info`, `notice-warning`, `notice-question`, `notice-success`

## ConfirmBox

Yes/No confirmation dialog.

```lua
local ConfirmBox = require("ui/widget/confirmbox")

UIManager:show(ConfirmBox:new{
    text = _("Are you sure?"),
    ok_text = _("Yes"),
    cancel_text = _("No"),
    ok_callback = function()
        -- User confirmed
    end,
    cancel_callback = function()
        -- User cancelled (optional)
    end,
})
```

## InputDialog

Text input with keyboard.

```lua
local InputDialog = require("ui/widget/inputdialog")

local dialog
dialog = InputDialog:new{
    title = _("Enter Title"),
    input = "",                     -- Initial value
    input_hint = _("Type here..."), -- Placeholder
    input_type = "text",            -- "text", "number", "password"
    allow_newline = false,          -- Multi-line input
    cursor_at_end = true,           -- Cursor position
    fullscreen = false,             -- Full screen mode
    condensed = false,              -- Compact layout
    buttons = {{
        {
            text = _("Cancel"),
            id = "close",
            callback = function()
                UIManager:close(dialog)
            end,
        },
        {
            text = _("Save"),
            is_enter_default = true,
            callback = function()
                local text = dialog:getInputText()
                UIManager:close(dialog)
                -- Process text
            end,
        },
    }},
}
UIManager:show(dialog)
dialog:onShowKeyboard()
```

## ButtonDialog

Multiple button choices.

```lua
local ButtonDialog = require("ui/widget/buttondialog")

local dialog
dialog = ButtonDialog:new{
    title = _("Choose Action"),
    title_align = "center",
    width = nil,                    -- Auto-calculated
    buttons = {
        {{
            text = _("Option A"),
            callback = function()
                UIManager:close(dialog)
            end,
        }},
        {{
            text = _("Option B"),
            callback = function()
                UIManager:close(dialog)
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
```

## Menu

Scrollable list selection.

```lua
local Menu = require("ui/widget/menu")

local menu
menu = Menu:new{
    title = _("Select Item"),
    width = Screen:getWidth(),
    height = Screen:getHeight(),
    no_title = false,
    item_table = {
        {
            text = "Item 1",
            callback = function()
                -- Handle selection
                UIManager:close(menu)
            end,
        },
        {
            text = "Item 2",
            mandatory = "Info",     -- Right-aligned text
            callback = function()
                UIManager:close(menu)
            end,
        },
        {
            text = "Disabled Item",
            enabled = false,
        },
    },
    close_callback = function()
        UIManager:close(menu)
    end,
    is_popout = false,              -- Floating popup style
    is_borderless = false,
}
UIManager:show(menu)
```

## TouchMenu

Context menu (long-press style).

```lua
local TouchMenu = require("ui/widget/touchmenu")

local menu = TouchMenu:new{
    title = _("Options"),
    width = Screen:getWidth(),
    tab_item_table = {
        {
            icon = "appbar.menu",
            icon_size_ratio = 0.5,
            {
                text = _("Action 1"),
                callback = function() end,
            },
            {
                text = _("Action 2"),
                callback = function() end,
            },
        },
    },
    close_callback = function()
        UIManager:close(menu)
    end,
}
UIManager:show(menu)
```

## SpinWidget

Numeric value selector with +/- buttons.

```lua
local SpinWidget = require("ui/widget/spinwidget")

local spin
spin = SpinWidget:new{
    title_text = _("Select Value"),
    value = 10,
    value_min = 0,
    value_max = 100,
    value_step = 1,
    value_hold_step = 10,           -- Step when holding button
    ok_text = _("Set"),
    cancel_text = _("Cancel"),
    callback = function(value)
        -- Handle value
    end,
}
UIManager:show(spin)
```

## DateTimeWidget

Date/time picker.

```lua
local DateTimeWidget = require("ui/widget/datetimewidget")

local picker = DateTimeWidget:new{
    title_text = _("Select Date"),
    year = 2024,
    month = 1,
    day = 15,
    hour = 12,           -- Optional, for time selection
    min = 30,            -- Optional
    is_date = true,      -- Date mode
    ok_text = _("OK"),
    callback = function(time_table)
        -- time_table has year, month, day, hour, min
    end,
}
UIManager:show(picker)
```

## MultiInputDialog

Multiple input fields.

```lua
local MultiInputDialog = require("ui/widget/multiinputdialog")

local dialog
dialog = MultiInputDialog:new{
    title = _("Enter Details"),
    fields = {
        {
            text = "",
            hint = _("Name"),
        },
        {
            text = "",
            hint = _("Email"),
            input_type = "email",
        },
        {
            text = "",
            hint = _("Notes"),
            allow_newline = true,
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
            text = _("Save"),
            callback = function()
                local fields = dialog:getFields()
                -- fields[1], fields[2], fields[3]
                UIManager:close(dialog)
            end,
        },
    }},
}
UIManager:show(dialog)
```

## ProgressWidget

Progress bar display.

```lua
local ProgressWidget = require("ui/widget/progresswidget")

local progress = ProgressWidget:new{
    width = Screen:getWidth() * 0.8,
    height = Screen:scaleBySize(10),
    percentage = 0.5,               -- 0.0 to 1.0
    ticks = nil,                    -- Optional tick marks
    tick = nil,                     -- Current tick
}
```

## Screen Utilities

```lua
local Screen = require("device").screen

-- Dimensions
local width = Screen:getWidth()
local height = Screen:getHeight()

-- Scaling
local scaled = Screen:scaleBySize(10)  -- DPI-aware scaling

-- Refresh
UIManager:setDirty(widget, "ui")       -- UI refresh
UIManager:setDirty(widget, "partial")  -- Partial refresh
UIManager:setDirty(widget, "full")     -- Full refresh (e-ink)
```

## Button Styling

```lua
{
    text = _("Button"),
    enabled = true,
    callback = function() end,
    hold_callback = function() end,  -- Long press

    -- Visual options
    width = nil,                     -- Auto-calculated
    max_width = nil,
    bordersize = Size.border.button,
    margin = Size.margin.small,
    padding = Size.padding.button,

    -- States
    is_enter_default = false,        -- Default action (Enter key)
    id = "button_id",                -- For programmatic access
}
```

--[[--
Minimal KOReader plugin template.

@module koplugin.minimal
--]]

local DataStorage = require("datastorage")
local LuaSettings = require("luasettings")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local InfoMessage = require("ui/widget/infomessage")
local _ = require("gettext")

local Minimal = WidgetContainer:extend{
    name = "minimal",
    is_doc_only = false,
}

function Minimal:init()
    self:loadSettings()
    self.ui.menu:registerToMainMenu(self)
end

function Minimal:loadSettings()
    self.settings = LuaSettings:open(
        DataStorage:getSettingsDir() .. "/minimal.lua"
    )
    self.count = self.settings:readSetting("count") or 0
end

function Minimal:saveSettings()
    self.settings:saveSetting("count", self.count)
    self.settings:flush()
end

function Minimal:addToMainMenu(menu_items)
    menu_items.minimal = {
        text = _("Minimal Plugin"),
        sorting_hint = "tools",
        sub_item_table = {
            {
                text = _("Say Hello"),
                callback = function()
                    self.count = self.count + 1
                    self:saveSettings()
                    UIManager:show(InfoMessage:new{
                        text = _("Hello! Count: ") .. self.count,
                        timeout = 3,
                    })
                end,
            },
            {
                text = _("Reset Count"),
                callback = function()
                    self.count = 0
                    self:saveSettings()
                    UIManager:show(InfoMessage:new{
                        text = _("Count reset to 0"),
                        timeout = 2,
                    })
                end,
            },
        },
    }
end

function Minimal:onFlushSettings()
    self:saveSettings()
end

return Minimal

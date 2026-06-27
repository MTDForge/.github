--[[ The Director - HUD
     A small, unobtrusive "on air" indicator: a blinking REC dot and the live
     ratings figure. Reinforces the surveillance-horror frame in every single
     clip without obscuring gameplay. Toggleable via sandbox (ShowHUD).
]]

require "ISUI/ISUIElement"

TheDirector = TheDirector or {}
local TD = TheDirector

TD_Hud = ISUIElement:derive("TD_Hud")
local hud = nil

function TD_Hud:new()
    local w, h = 150, 24
    local x = getCore():getScreenWidth() - w - 18
    local y = 16
    local o = ISUIElement:new(x, y, w, h)
    setmetatable(o, self)
    self.__index = self
    o.blink = 0
    o.ratings = 0
    return o
end

function TD_Hud:prerender()
    if not TD.enabled or not TD.showHud then return end
    local player = getPlayer()
    if not player or player:isDead() then return end
    if TD.season then self.ratings = TD.season.getRatings(player) end

    self.blink = (self.blink + 1) % 64
    local on = self.blink < 40

    if on then
        self:drawRect(0, self.height * 0.5 - 4, 8, 8, 0.9, 0.78, 0.06, 0.06)
    end
    self:drawText("REC", 14, 4, 0.85, 0.85, 0.85, 0.85, UIFont.Small)
    self:drawText("RATINGS " .. tostring(self.ratings), 52, 4, 0.7, 0.7, 0.7, 0.75, UIFont.Small)
end

local function initHud()
    if hud then return end
    hud = TD_Hud:new()
    hud:initialise()
    hud:addToUIManager()
end

Events.OnGameStart.Add(initHud)

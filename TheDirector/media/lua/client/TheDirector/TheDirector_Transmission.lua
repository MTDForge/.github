--[[ The Director - Transmission overlay
     A cinematic, typewriter-style "incoming transmission" banner.
     Pure ISUI, no art. This is what makes a clip look intentional.
]]

require "ISUI/ISUIElement"

TheDirector = TheDirector or {}
local TD = TheDirector

TD_Transmission = ISUIElement:derive("TD_Transmission")
local instance = nil

function TD_Transmission:new()
    local w = math.min(640, getCore():getScreenWidth() * 0.6)
    local h = 92
    local x = (getCore():getScreenWidth() - w) / 2
    local y = getCore():getScreenHeight() * 0.12
    local o = ISUIElement:new(x, y, w, h)
    setmetatable(o, self)
    self.__index = self
    o.queue = {}
    o.full = ""
    o.shown = 0
    o.alpha = 0
    o.holdTimer = 0
    o.state = "idle"      -- idle | typing | hold | fade
    o.blink = 0
    return o
end

function TD_Transmission:push(text)
    table.insert(self.queue, text)
    if self.state == "idle" then self:advance() end
end

function TD_Transmission:advance()
    if #self.queue == 0 then
        self.state = "idle"
        self.alpha = 0
        return
    end
    self.full = table.remove(self.queue, 1)
    self.shown = 0
    self.holdTimer = 0
    self.state = "typing"
    self.alpha = 1
end

function TD_Transmission:prerender()
    if self.state == "idle" then return end
    local a = self.alpha
    self:drawRect(0, 0, self.width, self.height, 0.74 * a, 0, 0, 0)
    self:drawRectBorder(0, 0, self.width, self.height, 0.65 * a, 0.62, 0.05, 0.05)

    self.blink = (self.blink + 1) % 60
    local dot = self.blink < 30 and ">> " or "   "
    self:drawText(dot .. "INCOMING TRANSMISSION", 16, 10, 0.86, 0.10, 0.10, a, UIFont.Small)

    local txt = string.sub(self.full, 1, math.floor(self.shown))
    self:drawText(txt, 16, 36, 0.92, 0.92, 0.92, a, UIFont.Medium)
end

function TD_Transmission:update()
    if self.state == "typing" then
        self.shown = self.shown + 0.9          -- chars per frame
        if self.shown >= #self.full then
            self.shown = #self.full
            self.state = "hold"
            self.holdTimer = 0
        end
    elseif self.state == "hold" then
        self.holdTimer = self.holdTimer + 1
        if self.holdTimer > 280 then           -- ~4.5s at 60fps
            self.state = "fade"
        end
    elseif self.state == "fade" then
        self.alpha = self.alpha - 0.018
        if self.alpha <= 0 then
            self.alpha = 0
            self:advance()
        end
    end
end

-- Public entry point used by the core.
function TD.pushTransmission(text)
    if not instance then
        instance = TD_Transmission:new()
        instance:initialise()
        instance:addToUIManager()
    end
    instance:push(text)
end

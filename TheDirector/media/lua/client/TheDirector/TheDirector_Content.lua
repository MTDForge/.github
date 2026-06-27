--[[ The Director - Content
     Town geography + the taunt bank (the viral payload lives here).
     This is the file you iterate on most: the *writing* is the product.
]]

TheDirector = TheDirector or {}
local TD = TheDirector

-- ---------------------------------------------------------------------------
-- Town lookup. Coordinates are approximate B41 cell ranges and SHOULD be
-- refined against the real map. Falls back to "Knox County".
-- ---------------------------------------------------------------------------
local TOWNS = {
    { name = "Muldraugh",    x1 = 10400, y1 = 8900,  x2 = 11300, y2 = 10600 },
    { name = "West Point",   x1 = 11000, y1 = 6400,  x2 = 12600, y2 = 7700  },
    { name = "Riverside",    x1 = 5800,  y1 = 5100,  x2 = 6800,  y2 = 5900  },
    { name = "Rosewood",     x1 = 7800,  y1 = 11300, x2 = 8600,  y2 = 12300 },
    { name = "March Ridge",  x1 = 9700,  y1 = 12300, x2 = 10700, y2 = 13300 },
    { name = "Louisville",   x1 = 11900, y1 = 1400,  x2 = 14200, y2 = 3700  },
}

function TD.townAt(x, y)
    for _, t in ipairs(TOWNS) do
        if x >= t.x1 and x <= t.x2 and y >= t.y1 and y <= t.y2 then
            return t.name
        end
    end
    return "Knox County"
end

-- ---------------------------------------------------------------------------
-- Taunt bank. Tokens: {days} {kills} {town}
-- Keep these tight, cold, and amused. Never cartoonish.
-- ---------------------------------------------------------------------------
TD.taunts = {
    "Day {days} and {town}'s still standing? The audience is drifting. Let's fix that.",
    "{kills} confirmed kills. Reruns don't get renewed. Give them a finale.",
    "You've been off-camera too long. Smile - you're live.",
    "Test audiences found this act 'slow.' I'm sending notes. The notes have teeth.",
    "Cut to commercial. When we're back: everything you love, on fire.",
    "Quiet doesn't sell, star. {town} needs a second act.",
    "Numbers are down. I'm greenlighting a crowd scene at your location.",
    "Day {days}. The network wants drama. I want {town} to remember tonight.",
    "You think survival is the show? Survival is the pilot. Here's the twist.",
    "{kills} and counting. The fans love a body count. Don't disappoint them.",
    "Lovely framing. Now hold still - the extras are on their way.",
    "We're long overdue for a setback. Try to look surprised.",
}

-- Build the substitution tokens from live player state.
function TD.buildTokens(player)
    local gt = GameTime.getInstance()
    local hours = gt and gt:getWorldAgeHours() or 0
    return {
        days  = tostring(math.floor(hours / 24) + 1),
        kills = tostring(player:getZombieKills()),
        town  = TD.townAt(player:getX(), player:getY()),
    }
end

-- Pick a taunt and substitute tokens.
function TD.pickTaunt(player)
    local line = TD.taunts[ZombRand(#TD.taunts) + 1]
    local tok = TD.buildTokens(player)
    line = line:gsub("{(%w+)}", function(k) return tok[k] or ("{" .. k .. "}") end)
    return line
end

--[[ The Director - Content
     Town geography, time helpers, and the taunt banks.
     VOICE: cold dread. Clinical, observational, surveillance-horror. The
     Director is not amused and does not joke. It studies you and finds your
     survival statistically unacceptable. Never exclamation points.
     This is the viral payload — iterate on the writing relentlessly.
]]

TheDirector = TheDirector or {}
local TD = TheDirector

-- ---------------------------------------------------------------------------
-- Time helpers (shared by every system).
-- ---------------------------------------------------------------------------
function TD.worldMinutes()
    local gt = GameTime.getInstance()
    return gt and (gt:getWorldAgeHours() * 60.0) or 0
end

function TD.currentDay()
    return math.floor((TD.worldMinutes() / 60.0) / 24.0) + 1
end

-- ---------------------------------------------------------------------------
-- Town lookup. Approximate B41 cell ranges — refine against the real map.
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
-- Taunt banks, by category. Tokens: {days} {kills} {town}
-- ---------------------------------------------------------------------------
TD.taunts = {
    -- Tension peaked because the player has been too safe.
    boredom = {
        "Subject in {town}. Day {days}. Vitals stable. Unacceptable.",
        "Stillness does not test well. Correcting.",
        "Comfort detected. Removing it.",
        "You have been observed. I am adjusting the conditions.",
        "The metric is flat. I do not tolerate a flat metric.",
        "Day {days}, and nothing has happened to you. That ends now.",
        "You mistake a pause for an ending. There are no endings here.",
        "I have watched you do nothing for too long. Watch this instead.",
    },
    -- Intro for the directed-horde beat.
    horde = {
        "Extras have been cued. They are walking toward you.",
        "A crowd has been arranged. Do not thank me.",
        "{kills} logged. The next figure is already approaching.",
        "I have populated your perimeter. Perform.",
        "They have your heading now. Account for them.",
    },
    -- Intro for the sound-lure beat (draws nearby zombies).
    lure = {
        "I have given them your position. Listen.",
        "A sound has been placed near you. It will not be the last.",
        "They were aimless. I gave them a reason. You.",
        "Something is calling them now. I made certain it carries.",
    },
    -- Intro for the lone close-spawn "guest" beat.
    guest = {
        "One has been cast specifically for you. It is close.",
        "Turn around. I introduced someone.",
        "A single subject, placed at your back. A study in proximity.",
        "I selected this one by hand. Do not keep it waiting.",
    },
    -- The false-lull beat: the Director goes quiet on purpose.
    lull = {
        "I am going quiet now. Enjoy it while it still means something.",
        "The room is still. The stillness is mine to end.",
        "Rest. I will tell you when rest is over.",
        "Nothing is coming. That is the most frightening thing I can say.",
    },
    -- The act-3 finale.
    finale = {
        "This is the finale. There is no Act after this one.",
        "Every figure I have. {town}. Now. Conclude.",
        "The season ends with you. The audience is already counting down.",
        "I have nothing left to hold back, and no reason left to hold it.",
    },
    -- Act transitions.
    act = {
        "Act Two. The parameters have widened. So has the danger.",
        "Act Three. I am no longer easing you into anything.",
        "The format is changing. You were not consulted.",
    },
}

-- Pick a taunt from a category and substitute tokens.
function TD.pickTaunt(player, category)
    local bank = TD.taunts[category] or TD.taunts.boredom
    local line = bank[ZombRand(#bank) + 1]
    local gt = GameTime.getInstance()
    local hours = gt and gt:getWorldAgeHours() or 0
    local tok = {
        days  = tostring(math.floor(hours / 24) + 1),
        kills = tostring(player:getZombieKills()),
        town  = TD.townAt(player:getX(), player:getY()),
    }
    return (line:gsub("{(%w+)}", function(k) return tok[k] or ("{" .. k .. "}") end))
end

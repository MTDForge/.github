--[[ The Director - Season
     The long-game arc. Survival is structured as a season of television with
     escalating Acts and a finale. A persistent "ratings" stat tracks how much
     content (kills, danger, survived beats) the star is producing; it persists
     across save/load via player ModData.
]]

TheDirector = TheDirector or {}
local TD = TheDirector
TD.season = {}
local S = TD.season

-- Act definitions. Each act widens the parameters: faster boredom, shorter
-- gaps between beats, larger hordes. `untilDay` is inclusive upper bound.
S.ACTS = {
    { act = 1, name = "Act One",   untilDay = 7,    calmMul = 1.0, gapMul = 1.0, hordeMul = 1.0 },
    { act = 2, name = "Act Two",   untilDay = 21,   calmMul = 1.3, gapMul = 0.7, hordeMul = 1.5 },
    { act = 3, name = "Act Three", untilDay = 99999,calmMul = 1.7, gapMul = 0.5, hordeMul = 2.2 },
}

S.FINALE_DAY = 28   -- earliest day the finale can trigger (Act Three)

function S.currentAct()
    local d = TD.currentDay()
    for _, a in ipairs(S.ACTS) do
        if d <= a.untilDay then return a end
    end
    return S.ACTS[#S.ACTS]
end

-- Persistent per-character season data.
function S.data(player)
    local md = player:getModData()
    if not md.TheDirector then
        md.TheDirector = { ratings = 0, lastAct = 1, finaleFired = false }
    end
    return md.TheDirector
end

function S.addRatings(player, n)
    local d = S.data(player)
    d.ratings = math.max(0, d.ratings + n)
end

function S.getRatings(player)
    return S.data(player).ratings or 0
end

-- Called each tick. Fires an act-transition transmission when the act advances,
-- and returns the current act so the core can apply its multipliers.
function S.update(player)
    local act = S.currentAct()
    local d = S.data(player)
    if act.act > (d.lastAct or 1) then
        d.lastAct = act.act
        if TD.tauntsEnabled then
            TD.pushTransmission(TD.pickTaunt(player, "act"))
        end
    end
    return act
end

-- Should the finale fire? Once only, in Act Three, past the finale day, when
-- the star has produced enough content to "earn" it.
function S.shouldFinale(player)
    local d = S.data(player)
    if d.finaleFired then return false end
    if TD.currentDay() < S.FINALE_DAY then return false end
    if S.currentAct().act < 3 then return false end
    return S.getRatings(player) >= 40
end

function S.markFinaleFired(player)
    S.data(player).finaleFired = true
end

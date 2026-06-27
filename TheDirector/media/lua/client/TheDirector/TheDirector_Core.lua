--[[ The Director - Core
     The tension engine. Reads player state, builds tension while the player is
     safe, and at peak fires a beat (selected by TheDirector.beats, scaled by
     the current Act from TheDirector.season). Handles the false-lull state and
     the one-time finale. SP-first (B41), architected for an MP/B42 port.

     VERIFY IN-GAME: getStats():getNumVisibleZombies() as the threat signal.
]]

TheDirector = TheDirector or {}
local TD = TheDirector

TD.tension       = 0
TD.lastKills     = 0
TD.lastBeatStamp = 0
TD.beatsFired    = 0
TD.enabled       = false
TD.lull          = nil   -- { strikeAt = <worldMinutes> } when in a false lull

TD.config = {
    threshold    = 100,
    calmRate     = 3.5,  -- tension gained per tick while safe
    releaseRate  = 6.0,  -- tension lost per tick under threat
    cooldownDrop = 70,   -- tension removed after a beat
    minGap       = 90,   -- min in-game MINUTES between beats
}

local INTENSITY = {
    [1] = { calmRate = 2.0, cooldownDrop = 80, minGap = 150 }, -- Mellow
    [2] = { calmRate = 3.5, cooldownDrop = 70, minGap = 90  }, -- Standard
    [3] = { calmRate = 5.5, cooldownDrop = 55, minGap = 50  }, -- Prime Time
    [4] = { calmRate = 8.0, cooldownDrop = 40, minGap = 25  }, -- Sweeps Week
}

function TD.applySandbox()
    local sv = SandboxVars.TheDirector
    if not sv then return end
    TD.enabled       = (sv.Enabled ~= false)
    TD.tauntsEnabled = (sv.Taunts ~= false)
    TD.hordesEnabled = (sv.Hordes ~= false)
    TD.showHud       = (sv.ShowHUD ~= false)
    TD.hordeSize     = sv.HordeSize or 12
    local prof = INTENSITY[sv.Intensity or 2] or INTENSITY[2]
    TD.config.calmRate     = prof.calmRate
    TD.config.cooldownDrop = prof.cooldownDrop
    TD.config.minGap       = prof.minGap
end

-- Are we producing content right now, or boring the audience?
local function threatRead(player)
    local stats = player:getStats()
    local visible = stats and stats:getNumVisibleZombies() or 0
    local kills = player:getZombieKills()
    local recent = kills - TD.lastKills
    TD.lastKills = kills
    return visible, recent
end

function TD.tick()
    if not TD.enabled then return end
    local player = getPlayer()
    if not player or player:isDead() then return end

    local act = TD.season.update(player)            -- act-transition transmissions
    local ctx = { hordeMul = act.hordeMul }

    -- False lull: tension is suppressed, then a guaranteed strike lands.
    if TD.lull then
        TD.tension = 0
        if TD.worldMinutes() >= TD.lull.strikeAt then
            TD.lull = nil
            TD.beats.lullStrike(player, ctx)
            TD.lastBeatStamp = TD.worldMinutes()
        end
        return
    end

    -- Finale takes precedence over ordinary beats, once conditions are met.
    if TD.season.shouldFinale(player) then
        TD.season.markFinaleFired(player)
        TD.beats.finale(player, ctx)
        TD.lastBeatStamp = TD.worldMinutes()
        TD.tension = 0
        return
    end

    local c = TD.config
    local visible, recent = threatRead(player)

    if visible > 0 or recent > 0 then
        -- Good television. Tension bleeds off; ratings climb.
        TD.tension = TD.tension - c.releaseRate * (1 + math.min(visible, 5) * 0.5)
        TD.season.addRatings(player, recent + (visible > 0 and 1 or 0))
    else
        -- Too quiet. The audience is bored. Scaled by the current act.
        TD.tension = TD.tension + c.calmRate * (act.calmMul or 1)
    end
    TD.tension = math.max(0, math.min(100, TD.tension))

    if TD.tension >= c.threshold then
        local now = TD.worldMinutes()
        local gap = c.minGap * (act.gapMul or 1)
        if now - TD.lastBeatStamp >= gap then
            local beat = TD.beats.pick(act.act)
            if beat then
                beat.run(player, ctx)
                TD.beatsFired = TD.beatsFired + 1
                TD.lastBeatStamp = now
                TD.tension = math.max(0, TD.tension - c.cooldownDrop)
            end
        end
    end
end

function TD.onGameStart()
    TD.applySandbox()
    local p = getPlayer()
    TD.lastKills     = p and p:getZombieKills() or 0
    TD.lastBeatStamp = TD.worldMinutes()
    TD.tension       = 0
    TD.lull          = nil
    if TD.enabled then
        Events.EveryTenMinutes.Add(TD.tick)
    end
end

Events.OnGameStart.Add(TD.onGameStart)

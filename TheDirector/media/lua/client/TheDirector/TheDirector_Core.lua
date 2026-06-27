--[[ The Director - Core
     The tension engine and beat firing. SP-first (B41). Architected so the
     gameplay logic is decoupled from delivery (taunts/hordes) for an easy
     MP/B42 port later.

     VERIFY IN-GAME (cannot be tested outside PZ):
       * addZombiesInOutfit signature in TD.spawnDirectedHorde
       * getStats():getNumVisibleZombies() as the threat signal
]]

TheDirector = TheDirector or {}
local TD = TheDirector

TD.tension      = 0
TD.lastKills    = 0
TD.lastBeatStamp = 0
TD.beatsFired   = 0
TD.enabled      = false

-- Per-tick rates (tick = one in-game 10-minute step via EveryTenMinutes).
TD.config = {
    threshold     = 100,
    calmRate      = 3.5,   -- tension gained per tick while safe
    releaseRate   = 6.0,   -- tension lost per tick under threat
    cooldownDrop  = 70,    -- tension removed after a beat fires
    minGap        = 90,    -- min in-game MINUTES between beats
}

local INTENSITY = {
    [1] = { calmRate = 2.0, cooldownDrop = 80, minGap = 150 }, -- Mellow
    [2] = { calmRate = 3.5, cooldownDrop = 70, minGap = 90  }, -- Standard
    [3] = { calmRate = 5.5, cooldownDrop = 55, minGap = 50  }, -- Prime Time
    [4] = { calmRate = 8.0, cooldownDrop = 40, minGap = 25  }, -- Sweeps Week
}

local function worldMinutes()
    local gt = GameTime.getInstance()
    return gt and (gt:getWorldAgeHours() * 60.0) or 0
end

function TD.applySandbox()
    local sv = SandboxVars.TheDirector
    if not sv then return end
    TD.enabled       = (sv.Enabled ~= false)
    TD.tauntsEnabled = (sv.Taunts ~= false)
    TD.hordesEnabled = (sv.Hordes ~= false)
    TD.hordeSize     = sv.HordeSize or 12
    local prof = INTENSITY[sv.Intensity or 2] or INTENSITY[2]
    TD.config.calmRate     = prof.calmRate
    TD.config.cooldownDrop = prof.cooldownDrop
    TD.config.minGap       = prof.minGap
end

-- The threat read: are we "good TV" right now, or boring the audience?
local function threatLevel(player)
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

    local c = TD.config
    local visible, recent = threatLevel(player)

    if visible > 0 or recent > 0 then
        -- Under threat = good television. The Director is satisfied.
        TD.tension = TD.tension - c.releaseRate * (1 + math.min(visible, 5) * 0.5)
    else
        -- Too quiet. The audience is bored.
        TD.tension = TD.tension + c.calmRate
    end
    TD.tension = math.max(0, math.min(100, TD.tension))

    if TD.tension >= c.threshold then
        local now = worldMinutes()
        if now - TD.lastBeatStamp >= c.minGap then
            TD.fireBeat(player)
            TD.lastBeatStamp = now
            TD.tension = math.max(0, TD.tension - c.cooldownDrop)
        end
    end
end

function TD.fireBeat(player)
    TD.beatsFired = TD.beatsFired + 1
    -- The taunt is the setup; the horde is the payoff. Order matters.
    if TD.tauntsEnabled then
        TD.pushTransmission(TD.pickTaunt(player))
    end
    if TD.hordesEnabled then
        TD.spawnDirectedHorde(player)
    end
end

function TD.spawnDirectedHorde(player)
    local count = TD.hordeSize or 12
    local px, py, pz = player:getX(), player:getY(), player:getZ()

    -- Spawn just outside view (~28-38 tiles) in a random direction so the
    -- horde "arrives" rather than popping into frame.
    local angle = ZombRand(360) * math.pi / 180.0
    local dist  = 28 + ZombRand(11)
    local tx = math.floor(px + math.cos(angle) * dist)
    local ty = math.floor(py + math.sin(angle) * dist)

    local cell = getCell()
    if not cell then return end
    local sq = cell:getGridSquare(tx, ty, pz)
    if not sq then return end

    -- VERIFY: confirm this signature on a real B41 install before shipping.
    -- addZombiesInOutfit(x, y, z, count, outfit, femaleChance, isFakeDead,
    --                    isCrawler, isFallOnFront, isSkeleton, zombie, hp)
    addZombiesInOutfit(tx, ty, pz, count, nil, 50, false, false, false, false, nil, -1)
end

function TD.onGameStart()
    TD.applySandbox()
    local p = getPlayer()
    TD.lastKills     = p and p:getZombieKills() or 0
    TD.lastBeatStamp = worldMinutes()
    TD.tension       = 0
    if TD.enabled then
        Events.EveryTenMinutes.Add(TD.tick)
    end
end

Events.OnGameStart.Add(TD.onGameStart)

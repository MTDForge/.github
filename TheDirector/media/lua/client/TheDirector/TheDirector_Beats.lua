--[[ The Director - Beats
     A registry of "beats" the Director can fire when tension peaks. Each beat
     is a self-contained mini-event with a taunt and an effect. The core picks
     one by weight, gated by the current Act.

     VERIFY IN-GAME (cannot be tested outside PZ):
       * addZombiesInOutfit signature (spawn helper below)
       * addSound signature (lure beat)
]]

TheDirector = TheDirector or {}
local TD = TheDirector
TD.beats = {}
local B = TD.beats
B.registry = {}

function B.register(def)
    table.insert(B.registry, def)
end

-- Weighted pick among beats eligible for the current act.
function B.pick(actNum)
    local pool, total = {}, 0
    for _, d in ipairs(B.registry) do
        if actNum >= (d.minAct or 1) then
            total = total + d.weight
            pool[#pool + 1] = d
        end
    end
    if total == 0 then return nil end
    local r, acc = ZombRand(total), 0
    for _, d in ipairs(pool) do
        acc = acc + d.weight
        if r < acc then return d end
    end
    return pool[#pool]
end

-- ---------------------------------------------------------------------------
-- Shared spawn helpers.
-- ---------------------------------------------------------------------------

-- Find a target square at roughly `dist` tiles in a random direction.
local function ringSquare(player, dist)
    local px, py, pz = player:getX(), player:getY(), player:getZ()
    local angle = ZombRand(360) * math.pi / 180.0
    local tx = math.floor(px + math.cos(angle) * dist)
    local ty = math.floor(py + math.sin(angle) * dist)
    local cell = getCell()
    if not cell then return nil, tx, ty, pz end
    return cell:getGridSquare(tx, ty, pz), tx, ty, pz
end

-- Spawn `count` zombies just off-screen and let them path in.
function B.spawnHorde(player, count)
    local sq, tx, ty, pz = ringSquare(player, 28 + ZombRand(11))
    if not sq then return end
    -- VERIFY signature: addZombiesInOutfit(x,y,z,count,outfit,femaleChance,
    --   isFakeDead,isCrawler,isFallOnFront,isSkeleton,zombie,hp)
    addZombiesInOutfit(tx, ty, pz, count, nil, 50, false, false, false, false, nil, -1)
end

-- ---------------------------------------------------------------------------
-- Beat definitions.
-- ---------------------------------------------------------------------------

-- 1) Directed horde — the bread and butter.
B.register({
    id = "horde", minAct = 1, weight = 50,
    run = function(player, ctx)
        if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "horde")) end
        if TD.hordesEnabled then
            B.spawnHorde(player, math.floor((TD.hordeSize or 12) * (ctx.hordeMul or 1)))
        end
        TD.season.addRatings(player, 2)
    end,
})

-- 2) Lure — drop a worldsound near the player to drag existing zombies in.
B.register({
    id = "lure", minAct = 1, weight = 25,
    run = function(player, ctx)
        if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "lure")) end
        local px, py, pz = player:getX(), player:getY(), player:getZ()
        -- VERIFY signature: addSound(source, x, y, z, radius, volume)
        addSound(nil, px, py, pz, 200, 120)
        TD.season.addRatings(player, 1)
    end,
})

-- 3) Guest star — a lone subject placed close, for a sudden surprise.
B.register({
    id = "guest", minAct = 1, weight = 20,
    run = function(player, ctx)
        if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "guest")) end
        if TD.hordesEnabled then
            local sq, tx, ty, pz = ringSquare(player, 9 + ZombRand(4))
            if sq then
                addZombiesInOutfit(tx, ty, pz, 1, nil, 50, false, false, false, false, nil, -1)
            end
        end
        TD.season.addRatings(player, 1)
    end,
})

-- 4) False lull — the Director goes quiet on purpose, then strikes hard. This
-- only sets state; the core enforces the quiet and the guaranteed payoff.
B.register({
    id = "lull", minAct = 2, weight = 18,
    run = function(player, ctx)
        if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "lull")) end
        TD.lull = { strikeAt = TD.worldMinutes() + (20 + ZombRand(21)) } -- 20-40 in-game min
    end,
})

-- The guaranteed strike at the end of a lull (called by the core).
function B.lullStrike(player, ctx)
    if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "horde")) end
    if TD.hordesEnabled then
        B.spawnHorde(player, math.floor((TD.hordeSize or 12) * (ctx.hordeMul or 1) * 1.6))
    end
    TD.season.addRatings(player, 3)
end

-- The finale — fired once by the core, not part of the weighted pool.
function B.finale(player, ctx)
    if TD.tauntsEnabled then TD.pushTransmission(TD.pickTaunt(player, "finale")) end
    if TD.hordesEnabled then
        local big = math.floor((TD.hordeSize or 12) * (ctx.hordeMul or 1) * 3.0)
        B.spawnHorde(player, big)
        local px, py, pz = player:getX(), player:getY(), player:getZ()
        addSound(nil, px, py, pz, 300, 150)
    end
end

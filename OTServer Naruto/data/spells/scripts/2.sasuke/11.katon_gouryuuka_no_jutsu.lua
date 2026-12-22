local damage_type = COMBAT_KATON_DAMAGE
local effect_projetil = 94
local effect_explosao = 15
local storage_exhaust = 20011
local cooldown = 4
local range = 7

local area_1 = {
    {x = 0, y = 0}
}

local area_2 = {
    {x = 0, y = -1}, {x = 0, y = 1}, {x = -1, y = 0}, {x = 1, y = 0}
}

local area_3 = {
    {x = 0, y = -2}, {x = 0, y = 2}, {x = -2, y = 0}, {x = 2, y = 0},
    {x = -1, y = -1}, {x = 1, y = -1}, {x = -1, y = 1}, {x = 1, y = 1}
}

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function applyDiamondDamage(cid, pos, area)
    if not isCreature(cid) then return end

    local level = getPlayerLevel(cid)
    local maglevel = getPlayerMagLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)

    local min = (level * 2.0) + (maglevel * 4.5) + (taijutsu * 1.5) + 180
    local max = (level * 2.8) + (maglevel * 6.5) + (taijutsu * 2.2) + 320

    for _, offset in ipairs(area) do
        local targetPos = {x = pos.x + offset.x, y = pos.y + offset.y, z = pos.z}
        local creature = getTopCreature(targetPos).uid
        if isCreature(creature) and creature ~= cid and getCreatureMaster(creature) ~= cid then
            doTargetCombatHealth(cid, creature, damage_type, -min, -max, effect_explosao)
        else
            doSendMagicEffect(targetPos, effect_explosao)
        end
    end
end

local function executeGouryuukaExplosion(cid, pos)
    if not isCreature(cid) then return end

    applyDiamondDamage(cid, pos, area_1)
    addEvent(applyDiamondDamage, 150, cid, pos, area_2)
    addEvent(applyDiamondDamage, 300, cid, pos, area_3)
end

local function moveGouryuuka(cid, currentPos, look, steps)
    if not isCreature(cid) then return end

    local target = getTopCreature(currentPos).uid
    if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
        executeGouryuukaExplosion(cid, currentPos)
        return
    end

    if steps <= 0 then
        executeGouryuukaExplosion(cid, currentPos)
        return
    end

    local nextPos = {x = currentPos.x, y = currentPos.y, z = currentPos.z}
    if look == 0 then nextPos.y = nextPos.y - 1
    elseif look == 1 then nextPos.x = nextPos.x + 1
    elseif look == 2 then nextPos.y = nextPos.y + 1
    elseif look == 3 then nextPos.x = nextPos.x - 1
    end

    if doTileQueryAdd(cid, nextPos) ~= RETURNVALUE_NOERROR and not isCreature(getTopCreature(nextPos).uid) then
        executeGouryuukaExplosion(cid, currentPos)
        return
    end

    doSendMagicEffect(nextPos, effect_projetil)
    addEvent(moveGouryuuka, 100, cid, nextPos, look, steps - 1)
end

function onCastSpell(cid, var)
    if exhaustion.check(cid, storage_exhaust) then
        doPlayerSendCancel(cid, "Cooldown: " .. exhaustion.get(cid, storage_exhaust) .. "s remaining.")
        return false
    end

    exhaustion.set(cid, storage_exhaust, cooldown)

    local p = getCreaturePosition(cid)
    local look = getCreatureLookDirection(cid)
    local startPos = {x = p.x, y = p.y, z = p.z}

    moveGouryuuka(cid, startPos, look, range)
    return true
end
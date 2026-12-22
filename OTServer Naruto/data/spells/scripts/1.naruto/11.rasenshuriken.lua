local damage_type = COMBAT_FUUTON_DAMAGE
local effect_explosao_corpo = 39
local effect_rasenshuriken = 32
local effect_missil = 5
local range = 6
local custo_soul = 20

local area_centro = {
    {x = 0, y = 0}
}

local area_expandida = {
    {x = -1, y = -1}, {x = 0, y = -1}, {x = 1, y = -1},
    {x = -1, y = 0},  {x = 0, y = 0},  {x = 1, y = 0},
    {x = -1, y = 1},  {x = 0, y = 1},  {x = 1, y = 1}
}

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function executeDamage(cid, area, dmgType, pos)
    if not isCreature(cid) then return false end

    local level = getPlayerLevel(cid)
    local maglevel = getPlayerMagLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)

    local min = (level * 2.0) + (maglevel * 8.5) + (taijutsu * 2.2) + 120
    local max = (level * 3.0) + (maglevel * 12.5) + (taijutsu * 3.2) + 210

    for _, offset in ipairs(area) do
        local checkPos = {x = pos.x + offset.x, y = pos.y + offset.y, z = pos.z}
        local target = getTopCreature(checkPos).uid

        if isCreature(target) and target ~= cid then
            local master = getCreatureMaster(target)
            if master ~= cid then
                doTargetCombatHealth(cid, target, dmgType, -min, -max, effect_explosao_corpo)
            end
        end
    end
end

local function startExplosion(cid, position)
    if not isCreature(cid) then return false end

    local pos_32 = {x = position.x + 1, y = position.y + 1, z = position.z}
    doSendMagicEffect(pos_32, effect_rasenshuriken)

    executeDamage(cid, area_centro, damage_type, position)
    addEvent(executeDamage, 600, cid, area_centro, damage_type, position)
    addEvent(executeDamage, 1200, cid, area_centro, damage_type, position)
    addEvent(executeDamage, 1800, cid, area_expandida, damage_type, position)
    addEvent(executeDamage, 2200, cid, area_expandida, damage_type, position)
    addEvent(executeDamage, 2600, cid, area_expandida, damage_type, position)
end

local function moveProjectile(cid, currentPos, look, steps)
    if not isCreature(cid) then return false end

    local targetHere = getTopCreature(currentPos).uid
    if isCreature(targetHere) and targetHere ~= cid then
        startExplosion(cid, currentPos)
        return true
    end

    if steps <= 0 then
        startExplosion(cid, currentPos)
        return true
    end

    local nextPos = {x = currentPos.x, y = currentPos.y, z = currentPos.z}
    if look == 0 then nextPos.y = nextPos.y - 1
    elseif look == 1 then nextPos.x = nextPos.x + 1
    elseif look == 2 then nextPos.y = nextPos.y + 1
    elseif look == 3 then nextPos.x = nextPos.x - 1
    end

    local targetNext = getTopCreature(nextPos).uid
    if not isCreature(targetNext) then
        if doTileQueryAdd(cid, nextPos) ~= RETURNVALUE_NOERROR then
            startExplosion(cid, currentPos)
            return true
        end
    end

    local shootStart = {x = currentPos.x, y = currentPos.y, z = currentPos.z}
    local shootEnd = {x = nextPos.x, y = nextPos.y, z = nextPos.z}
    if look == 0 or look == 2 then
        shootStart.x = shootStart.x + 1
        shootEnd.x = shootEnd.x + 1
    end

    doSendDistanceShoot(shootStart, shootEnd, effect_missil)
    addEvent(moveProjectile, 50, cid, nextPos, look, steps - 1)
end

function onCastSpell(cid, var)
    local vocation = getPlayerVocation(cid)

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Rasenshuriken while meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    -- Block Fourth Tail form from using this jutsu
    if vocation == 8 then
        doPlayerSendCancel(cid, "This form does not allow the use of this jutsu.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local is_sanin_mode = (vocation == NARUTO_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_KAGE_VOCATION)

    if is_sanin_mode and getPlayerSoul(cid) < custo_soul then
        doPlayerSendCancel(cid, "You need at least " .. custo_soul .. " Nature Chakra.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    if is_sanin_mode then
        doPlayerAddSoul(cid, -custo_soul)
        doSendMagicEffect(getThingPos(cid), 13)
    end

    local p = getCreaturePosition(cid)
    local look = getCreatureLookDirection(cid)

    local firstPos = {x = p.x, y = p.y, z = p.z}
    if look == 0 then firstPos.y = p.y - 1
    elseif look == 1 then firstPos.x = p.x + 1
    elseif look == 2 then firstPos.y = p.y + 1
    elseif look == 3 then firstPos.x = p.x - 1
    end

    if doTileQueryAdd(cid, firstPos) ~= RETURNVALUE_NOERROR and not isCreature(getTopCreature(firstPos).uid) then
        startExplosion(cid, p)
        return true
    end

    moveProjectile(cid, firstPos, look, range)
    return true
end
local CONFIG = {
    damageType = COMBAT_PHYSICALDAMAGE,
    invisibleOutfit = 0,
    stepDelay = 70 -- ms per tile
}

local EFFECTS_NORMAL = {
    [0] = 29,
    [1] = 27,
    [2] = 30,
    [3] = 28
}

local function getTaijutsuSkill(cid)
    if not isCreature(cid) or not isPlayer(cid) then
        return 50
    end
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function getMarkingMultiplier(target)
    if type(getMarkedDamageMultiplier) == "function" then
        local multiplier = getMarkedDamageMultiplier(target)
        if type(multiplier) == "number" and multiplier > 0 then
            return multiplier
        end
    end
    return 1.0
end

local function isCasterFused(cid)
    if isPlayer(cid) then
        return getPlayerStorageValue(cid, STORAGE_IS_FUSED) > 0
            or (STORAGE_SANTOUROU_FUSED ~= nil and getPlayerStorageValue(cid, STORAGE_SANTOUROU_FUSED) > 0)
    end
    local master = getCreatureMaster(cid)
    if master and isPlayer(master) then
        return getPlayerStorageValue(master, STORAGE_IS_FUSED) > 0
            or (STORAGE_SANTOUROU_FUSED ~= nil and getPlayerStorageValue(master, STORAGE_SANTOUROU_FUSED) > 0)
    end
    return false
end

local function canWalk(pos)
    if not pos or pos.x <= 0 then
        return false
    end
    local status, tile = pcall(getTileInfo, pos)
    if not status or not tile or tile.thingID == 0 then
        return false
    end
    local ground = getThingFromPos({x = pos.x, y = pos.y, z = pos.z, stackpos = 0})
    if ground and ground.uid > 0 and hasProperty(ground.uid, CONST_PROP_BLOCKSOLID) then
        return false
    end
    return true
end

local function getLateralPos(pos, dir)
    local left = {x = pos.x, y = pos.y, z = pos.z}
    local right = {x = pos.x, y = pos.y, z = pos.z}
    if dir == 0 or dir == 2 then
        left.x = pos.x - 1
        right.x = pos.x + 1
    else
        left.y = pos.y - 1
        right.y = pos.y + 1
    end
    return left, right
end

local function isFriendlyCreature(cid, target)
    if target == cid then
        return true
    end
    local targetMaster = getCreatureMaster(target)
    if targetMaster == cid then
        return true
    end
    local casterMaster = getCreatureMaster(cid)
    if casterMaster == target or (casterMaster and targetMaster and casterMaster == targetMaster) then
        return true
    end
    return false
end

local function doSafeDamage(cid, targetPos, damageType, minDmg, maxDmg)
    local status, tile = pcall(getTileInfo, targetPos)
    if not status or not tile or tile.creatures <= 0 then
        return
    end

    local hitCreatures = {}
    for stackpos = 0, 255 do
        local thing = getThingfromPos({x = targetPos.x, y = targetPos.y, z = targetPos.z, stackpos = stackpos})
        local target = thing.uid
        if isCreature(target) and not isInArray(hitCreatures, target) and not isFriendlyCreature(cid, target) then
            local multiplier = getMarkingMultiplier(target)
            local finalMinDmg = -math.floor(math.abs(minDmg) * multiplier)
            local finalMaxDmg = -math.floor(math.abs(maxDmg) * multiplier)

            doTargetCombatHealth(cid, target, damageType, finalMinDmg, finalMaxDmg, 0)
            table.insert(hitCreatures, target)
        end
    end
end

local function restoreState(cid, originalOutfit)
    if not isCreature(cid) then
        return
    end
    doCreatureSetNoMove(cid, false)
    doSetCreatureOutfit(cid, originalOutfit, 0)
end

local function executeGatsuuga(cid)
    if not isCreature(cid) then
        return
    end

    local dir = getCreatureLookDirection(cid)
    local level, taijutsu

    if isPlayer(cid) then
        level = getPlayerLevel(cid)
        taijutsu = getTaijutsuSkill(cid)
    else
        local master = getCreatureMaster(cid)
        level = (master and isPlayer(master)) and getPlayerLevel(master) or 50
        taijutsu = (master and isPlayer(master)) and getTaijutsuSkill(master) or 50
    end

    local distance = (level >= 120 and 5) or (level >= 80 and 4) or 3
    local originalOutfit = getCreatureOutfit(cid)
    local stopMovement = false

    doSetCreatureOutfit(cid, {lookType = CONFIG.invisibleOutfit}, -1)
    doCreatureSetNoMove(cid, true)

    for step = 1, distance do
        addEvent(function()
            if not isCreature(cid) then
                return
            end

            if stopMovement then
                if step == distance then
                    restoreState(cid, originalOutfit)
                end
                return
            end

            local currentPos = getCreaturePosition(cid)
            local nextPos = getPosByDir(currentPos, dir)

            if canWalk(nextPos) then
                local minDmg = -((taijutsu * 3.5) + (level * 2.0))
                local maxDmg = -((taijutsu * 5.0) + (level * 3.5))

                doSafeDamage(cid, nextPos, CONFIG.damageType, minDmg, maxDmg)
                local posL, posR = getLateralPos(nextPos, dir)
                doSafeDamage(cid, posL, CONFIG.damageType, minDmg, maxDmg)
                doSafeDamage(cid, posR, CONFIG.damageType, minDmg, maxDmg)

                doTeleportThing(cid, nextPos, true)
                doSendMagicEffect(nextPos, EFFECTS_NORMAL[dir] or 29)
            else
                stopMovement = true
            end

            if step == distance or stopMovement then
                restoreState(cid, originalOutfit)
            end
        end, step * CONFIG.stepDelay)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    if isCasterFused(cid) then
        doPlayerSendCancel(cid, "You cannot use Gatsuuga while fused.")
        return false
    end

    executeGatsuuga(cid)

    if isPlayer(cid) then
        local summons = getCreatureSummons(cid)
        local dir = getCreatureLookDirection(cid)
        local playerName = getPlayerName(cid):lower()

        for _, summon in ipairs(summons) do
            if isCreature(summon) then
                local summonName = getCreatureName(summon):lower()
                if summonName == playerName then
                    doCreatureSetLookDirection(summon, dir)
                    executeGatsuuga(summon)
                end
            end
        end
    end

    return true
end
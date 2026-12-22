local CONFIG = {
    damageType = COMBAT_PHYSICALDAMAGE,
    invisibleOutfit = 0,
    stepDelay = 70 -- ms per tile
}

local EFFECTS_FUSION = {
    [0] = 46,
    [1] = 47,
    [2] = 45,
    [3] = 35
}

local FUSION_OFFSETS = {
    [0] = {x = 1, y = 1},
    [1] = {x = 0, y = 1},
    [2] = {x = 1, y = 1},
    [3] = {x = 0, y = 1}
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

local function getActiveFusion(cid)
    if SANTOUROU_FUSION_OUTFIT ~= nil and STORAGE_SANTOUROU_FUSED ~= nil and getPlayerStorageValue(cid, STORAGE_SANTOUROU_FUSED) > 0 then
        return true, SANTOUROU_FUSION_OUTFIT
    elseif FIRST_FUSION_OUTFIT ~= nil and STORAGE_IS_FUSED ~= nil and getPlayerStorageValue(cid, STORAGE_IS_FUSED) > 0 then
        return true, FIRST_FUSION_OUTFIT
    end
    return false, nil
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

local function restoreState(cid, fusionOutfit)
    if not isCreature(cid) then
        return
    end
    doCreatureSetNoMove(cid, false)
    if fusionOutfit then
        doSetCreatureOutfit(cid, {lookType = fusionOutfit}, -1)
    end
end

local function executeChouGarouga(cid, fusionOutfit)
    if not isCreature(cid) then
        return
    end

    local dir = getCreatureLookDirection(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local distance = 5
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
                    restoreState(cid, fusionOutfit)
                end
                return
            end

            local currentPos = getCreaturePosition(cid)
            local nextPos = getPosByDir(currentPos, dir)

            if canWalk(nextPos) then
                local minDmg = -((taijutsu * 7.5) + (level * 3.5))
                local maxDmg = -((taijutsu * 10.5) + (level * 5.5))

                doSafeDamage(cid, nextPos, CONFIG.damageType, minDmg, maxDmg)
                local posL, posR = getLateralPos(nextPos, dir)
                doSafeDamage(cid, posL, CONFIG.damageType, minDmg, maxDmg)
                doSafeDamage(cid, posR, CONFIG.damageType, minDmg, maxDmg)

                doTeleportThing(cid, nextPos, true)

                local effectPos = {x = nextPos.x, y = nextPos.y, z = nextPos.z}
                local offset = FUSION_OFFSETS[dir]
                if offset then
                    effectPos.x = effectPos.x + offset.x
                    effectPos.y = effectPos.y + offset.y
                end
                doSendMagicEffect(effectPos, EFFECTS_FUSION[dir] or 45)
            else
                stopMovement = true
            end

            if step == distance or stopMovement then
                restoreState(cid, fusionOutfit)
            end
        end, step * CONFIG.stepDelay)
    end
end

function onCastSpell(cid, var)
    if not isPlayer(cid) then
        return false
    end

    local isFused, fusionOutfit = getActiveFusion(cid)
    if not isFused then
        doPlayerSendCancel(cid, "You need to be fused to use Chou Garouga.")
        return false
    end

    executeChouGarouga(cid, fusionOutfit)
    return true
end
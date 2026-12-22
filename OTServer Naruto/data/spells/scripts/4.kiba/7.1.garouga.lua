local CONFIG = {
    damageType = COMBAT_PHYSICALDAMAGE,
    invisibleOutfit = 0,
    stepDelay = 60 -- ms per tile
}

local EFFECTS_NORMAL = {
    [0] = 29,
    [1] = 27,
    [2] = 30,
    [3] = 28
}

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function canWalk(pos)
    local tile = getTileInfo(pos)
    if not tile or tile.thingID == 0 then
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
    if casterMaster == target then
        return true
    end
    return false
end

local function doSafeDamage(cid, targetPos, damageType, minDmg, maxDmg)
    local tile = getTileInfo(targetPos)
    if not tile or tile.creatures <= 0 then
        return
    end

    local hitCreatures = {}
    for stackpos = 0, 255 do
        local thing = getThingfromPos({x = targetPos.x, y = targetPos.y, z = targetPos.z, stackpos = stackpos})
        local target = thing.uid
        if isCreature(target) and not isInArray(hitCreatures, target) and not isFriendlyCreature(cid, target) then
            doTargetCombatHealth(cid, target, damageType, minDmg, maxDmg, 0)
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

local function executeTsuuga(cid)
    if not isCreature(cid) then
        return
    end

    local dir = getCreatureLookDirection(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)

    local distance = (level >= 100 and 5) or (level >= 50 and 4) or 3
    local originalOutfit = getCreatureOutfit(cid)
    local stoppedEarly = false

    doSetCreatureOutfit(cid, {lookType = CONFIG.invisibleOutfit}, -1)
    doCreatureSetNoMove(cid, true)

    for step = 1, distance do
        addEvent(function()
            if not isCreature(cid) then
                return
            end

            local isLastStep = (step == distance) or stoppedEarly
            if stoppedEarly then
                if step == distance then
                    restoreState(cid, originalOutfit)
                end
                return
            end

            local currentPos = getCreaturePosition(cid)
            local nextPos = getPosByDir(currentPos, dir)

            if canWalk(nextPos) then
                local minDmg = -((taijutsu * 3.0) + (level * 1.5))
                local maxDmg = -((taijutsu * 4.5) + (level * 3.0))

                doSafeDamage(cid, nextPos, CONFIG.damageType, minDmg, maxDmg)
                local posL, posR = getLateralPos(nextPos, dir)
                doSafeDamage(cid, posL, CONFIG.damageType, minDmg, maxDmg)
                doSafeDamage(cid, posR, CONFIG.damageType, minDmg, maxDmg)

                doTeleportThing(cid, nextPos, true)
                doSendMagicEffect(nextPos, EFFECTS_NORMAL[dir] or 29)
            else
                stoppedEarly = true
                isLastStep = true
            end

            if isLastStep then
                restoreState(cid, originalOutfit)
            end
        end, step * CONFIG.stepDelay)
    end
end

function onCastSpell(cid, var)
    if not isPlayer(cid) then
        return false
    end
    executeTsuuga(cid)
    return true
end
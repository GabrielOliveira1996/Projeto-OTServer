local CONFIG = {
    dashDistance = 3,
    stepDelay = 60, -- matches Tsuuga's dash cadence
    dashEffect = 34,
    kaitenEffect = 54,
    pushEffect = 38,
    hitEffect = 38,
    damageType = COMBAT_PHYSICALDAMAGE,
    kaitenDamageType = COMBAT_DEATHDAMAGE,
    invisibleOutfit = 0,

    kaitenEffectOffsetX = 1,
    kaitenEffectOffsetY = 1,

    pulseCount = 6,
    pulseInterval = 300, -- ms entre pulsos do kaiten

    forcePushMonsters = true,

    byakuganStorage = STORAGE_HINATA_BYAKUGAN_ACTIVE,
    tokenStorage = STORAGE_HINATA_DAI_KAITEN_TOKEN,
    activeStorage = STORAGE_HINATA_DAI_KAITEN_ACTIVE,
}

local frontSlow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(frontSlow, CONDITION_PARAM_TICKS, 1500)
setConditionParam(frontSlow, CONDITION_PARAM_SPEED, -100)

local function getTaijutsu(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function getByakuganMultiplier(cid)
    if getPlayerStorageValue(cid, CONFIG.byakuganStorage) ~= 1 then
        return 1.0
    end
    local level = math.max(10, math.min(300, getPlayerLevel(cid)))
    local bonus = 0.10 + ((level - 10) / 290) * 0.20 -- 10% no lvl 10 -> 30% no lvl 300
    return 1.0 + bonus
end

local function getBaseDamage(cid)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsu(cid)
    local ninjutsu = getPlayerMagLevel(cid)
    return (level + taijutsu + ninjutsu) * getByakuganMultiplier(cid)
end

local function isFriendly(cid, target)
    if not isCreature(target) or target == cid then
        return true
    end
    if isNpc and isNpc(target) then
        return true
    end
    local master = getCreatureMaster(target)
    if master == cid then
        return true
    end
    local casterMaster = getCreatureMaster(cid)
    if casterMaster == target then
        return true
    end
    return false
end

local function applyDashDamage(cid, target)
    if not isCreature(target) or isFriendly(cid, target) then
        return
    end

    local base = getBaseDamage(cid)
    local minDamage = -math.max(1, math.floor(base * 0.55))
    local maxDamage = -math.max(math.abs(minDamage), math.floor(base * 0.85))
    doTargetCombatHealth(cid, target, CONFIG.damageType, minDamage, maxDamage, CONFIG.hitEffect)
end

local function getCreaturesInTile(pos)
    local result = {}
    local seen = {}
    local tile = getTileInfo(pos)
    if not tile then
        return result
    end

    for stack = 0, tile.things - 1 do
        local thing = getThingFromPos({x = pos.x, y = pos.y, z = pos.z, stackpos = stack})
        local uid = thing and thing.uid or 0
        if uid > 0 and isCreature(uid) and not seen[uid] then
            seen[uid] = true
            table.insert(result, uid)
        end
    end

    if getTopCreature then
        local top = getTopCreature(pos)
        local uid = top and top.uid or 0
        if uid > 0 and isCreature(uid) and not seen[uid] then
            seen[uid] = true
            table.insert(result, uid)
        end
    end

    return result
end

local function getBlockingEnemies(cid, pos)
    local enemies = {}
    for _, uid in ipairs(getCreaturesInTile(pos)) do
        if not isFriendly(cid, uid) then
            table.insert(enemies, uid)
        end
    end
    return enemies
end

local function isTileAvailable(pos)
    local tile = getTileInfo(pos)
    return tile and tile.protection ~= true and tile.protection ~= 1
end

local function canCreatureEnter(creature, pos, ignoreEnemies)
    if not isTileAvailable(pos) then
        return false
    end

    for _, uid in ipairs(getCreaturesInTile(pos)) do
        if uid ~= creature then
            if not ignoreEnemies or isFriendly(creature, uid) then
                return false
            end
        end
    end

    return doTileQueryAdd(creature, pos, 0, false) == RETURNVALUE_NOERROR
end

local function moveCreatureSafe(creature, dest, effectId)
    if not canCreatureEnter(creature, dest, false) then
        return false
    end

    local currentPos = getThingPos(creature)
    local dx = dest.x - currentPos.x
    local dy = dest.y - currentPos.y
    if currentPos.z ~= dest.z or math.abs(dx) > 1 or math.abs(dy) > 1 or (dx == 0 and dy == 0) then
        return false
    end

    if dx ~= 0 and dy ~= 0 then
        local horizontal = {x = dest.x, y = currentPos.y, z = currentPos.z}
        local vertical = {x = currentPos.x, y = dest.y, z = currentPos.z}
        if not canCreatureEnter(creature, horizontal, false)
            or not canCreatureEnter(creature, vertical, false) then
            return false
        end
    end

    if not doTeleportThing(creature, dest, true) then
        return false
    end

    local movedPos = getThingPos(creature)
    if not movedPos or movedPos.x ~= dest.x or movedPos.y ~= dest.y or movedPos.z ~= dest.z then
        return false
    end

    if effectId then
        doSendMagicEffect(dest, effectId)
    end
    return true
end

local function pushAroundFinal(cid, center)
    for dx = -1, 1 do
        for dy = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                local pos = {x = center.x + dx, y = center.y + dy, z = center.z}
                for _, target in ipairs(getCreaturesInTile(pos)) do
                    if not isFriendly(cid, target) then
                        local stepX = (dx == 0) and 0 or (dx > 0 and 1 or -1)
                        local stepY = (dy == 0) and 0 or (dy > 0 and 1 or -1)

                        local candidates = {
                            {x = pos.x + stepX, y = pos.y + stepY, z = pos.z}
                        }
                        if stepX ~= 0 and stepY ~= 0 then
                            table.insert(candidates, {x = pos.x + stepX, y = pos.y, z = pos.z})
                            table.insert(candidates, {x = pos.x, y = pos.y + stepY, z = pos.z})
                        end

                        for _, dest in ipairs(candidates) do
                            if moveCreatureSafe(target, dest, CONFIG.pushEffect) then
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

local function isTokenValid(cid, token)
    return isPlayer(cid) and getPlayerStorageValue(cid, CONFIG.tokenStorage) == token
end

local function restoreCaster(cid, token, originalOutfit)
    if not isTokenValid(cid, token) then
        return
    end
    doCreatureSetNoMove(cid, false)
    doSetCreatureOutfit(cid, originalOutfit, 0)
    setPlayerStorageValue(cid, CONFIG.activeStorage, 0)
end

local function kaitenPulse(cid, token, pulse)
    if not isTokenValid(cid, token) then
        return
    end

    local center = getThingPos(cid)
    local fxPos = {
        x = center.x + CONFIG.kaitenEffectOffsetX,
        y = center.y + CONFIG.kaitenEffectOffsetY,
        z = center.z
    }
    doSendMagicEffect(fxPos, CONFIG.kaitenEffect)

    local base = getBaseDamage(cid)
    local minDmg = -math.max(1, math.floor(base * 0.45))
    local maxDmg = -math.max(math.abs(minDmg), math.floor(base * 0.70))

    for dx = -1, 1 do
        for dy = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                local pos = {x = center.x + dx, y = center.y + dy, z = center.z}
                for _, target in ipairs(getCreaturesInTile(pos)) do
                    if not isFriendly(cid, target) then
                        doTargetCombatHealth(cid, target, CONFIG.kaitenDamageType, minDmg, maxDmg, CONFIG.hitEffect)
                    end
                end
            end
        end
    end

    if pulse == CONFIG.pulseCount then
        pushAroundFinal(cid, center)
        return
    end

    addEvent(kaitenPulse, CONFIG.pulseInterval, cid, token, pulse + 1)
end

local function runDashStep(cid, token, step, dir, originalOutfit, movement)
    if not isTokenValid(cid, token) or movement.stopped then
        return
    end

    local currentPos = getCreaturePosition(cid)
    local nextPos = getPosByDir({x = currentPos.x, y = currentPos.y, z = currentPos.z}, dir)
    local dragDest = getPosByDir({x = nextPos.x, y = nextPos.y, z = nextPos.z}, dir)

    local function startKaitenNow()
        if movement.stopped then
            return
        end
        movement.stopped = true
        restoreCaster(cid, token, originalOutfit)
        kaitenPulse(cid, token, 1)
    end

    if not isTileAvailable(nextPos) then
        startKaitenNow()
        return
    end

    local enemiesAhead = getBlockingEnemies(cid, nextPos)
    if #enemiesAhead > 0 then
        for _, enemy in ipairs(enemiesAhead) do
            if isCreature(enemy) then
                applyDashDamage(cid, enemy)
                doAddCondition(enemy, frontSlow)
                if not (isMonster(enemy) and not CONFIG.forcePushMonsters) then
                    moveCreatureSafe(enemy, dragDest, CONFIG.pushEffect)
                end
            end
        end

        if #getBlockingEnemies(cid, nextPos) > 0 then
            startKaitenNow()
            return
        end
    end

    if not canCreatureEnter(cid, nextPos, false) then
        startKaitenNow()
        return
    end

    doTeleportThing(cid, nextPos, true)
    local movedPos = getCreaturePosition(cid)
    if not movedPos or movedPos.x ~= nextPos.x or movedPos.y ~= nextPos.y or movedPos.z ~= nextPos.z then
        startKaitenNow()
        return
    end
    doSendMagicEffect(nextPos, CONFIG.dashEffect)

    if step >= CONFIG.dashDistance then
        startKaitenNow()
        return
    end

    addEvent(runDashStep, CONFIG.stepDelay, cid, token, step + 1, dir, originalOutfit, movement)
end

function onCastSpell(cid, var)
    if not isPlayer(cid) then
        return false
    end

    if getPlayerStorageValue(cid, CONFIG.activeStorage) == 1 then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_NOTPOSSIBLE)
        return false
    end

    local startPos = getThingPos(cid)
    local startInfo = getTileInfo(startPos)
    if startInfo and (startInfo.protection == true or startInfo.protection == 1) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_NOTPOSSIBLE)
        return false
    end

    local token = math.max(0, getPlayerStorageValue(cid, CONFIG.tokenStorage)) + 1
    setPlayerStorageValue(cid, CONFIG.tokenStorage, token)
    setPlayerStorageValue(cid, CONFIG.activeStorage, 1)

    local dir = getCreatureLookDirection(cid)
    local originalOutfit = getCreatureOutfit(cid)

    doSetCreatureOutfit(cid, {lookType = CONFIG.invisibleOutfit}, -1)
    doCreatureSetNoMove(cid, true)

    local movement = {stopped = false}
    addEvent(runDashStep, CONFIG.stepDelay, cid, token, 1, dir, originalOutfit, movement)
    return true
end
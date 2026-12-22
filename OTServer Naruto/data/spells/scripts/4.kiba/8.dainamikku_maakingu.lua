local CONFIG = {
    stepDelay = 70, -- ms per tile
    debuffDuration = 8, -- seconds
    waterEffect = 1,
    failEffect = 2,
    markEffect = 3,
    storageMarkUntil = KIBA_MARK_STORAGE or STORAGE_DYNAMIC_MARKING_END or 98108
}

-- Ajuste aqui os IDs exatos do efeito central para cada direção:
-- 0 = Norte (Cima), 1 = Leste (Direita), 2 = Sul (Baixo), 3 = Oeste (Esquerda)
local CENTER_EFFECTS = {
    [0] = 29,
    [1] = 27,
    [2] = 30,
    [3] = 28
}

-- Caso o sprite do efeito central precise de deslocamento de SQM por direção, ajuste aqui:
local CENTER_OFFSETS = {
    [0] = {x = 0, y = 0},
    [1] = {x = 0, y = 0},
    [2] = {x = 0, y = 0},
    [3] = {x = 0, y = 0}
}

local DIRECTION_OFFSETS = {
    [0] = {x = 0, y = -1},
    [1] = {x = 1, y = 0},
    [2] = {x = 0, y = 1},
    [3] = {x = -1, y = 0}
}

local function getReferenceLevel(cid)
    if isPlayer(cid) then
        return getPlayerLevel(cid)
    end

    local master = getCreatureMaster(cid)
    if master and isCreature(master) and isPlayer(master) then
        return getPlayerLevel(master)
    end

    return 80
end

local function getDashDistance(level)
    if level >= 125 then
        return 5
    elseif level >= 100 then
        return 4
    end
    return 3
end

local function canPassTile(pos, checkSolid)
    if not pos or pos.x <= 0 or pos.y <= 0 then
        return false
    end

    local status, tile = pcall(getTileInfo, pos)
    if not status or not tile or tile.thingID == 0 then
        return false
    end

    if checkSolid then
        local ground = getThingFromPos({x = pos.x, y = pos.y, z = pos.z, stackpos = 0})
        if ground and ground.uid and ground.uid > 0 and hasProperty(ground.uid, CONST_PROP_BLOCKSOLID) then
            return false
        end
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

    if isPlayer(cid) and isPlayer(target) and isInParty(cid, target) then
        return true
    end

    return false
end

local function findCompanion(cid)
    local summons = getCreatureSummons(cid)
    if not summons or #summons == 0 then
        return nil
    end

    for _, summon in ipairs(summons) do
        if isCreature(summon) and getCreatureStorage(summon, STORAGE_AKAMARU_IDENTIFIER) == 1 then
            return summon
        end
    end

    return nil
end

local function applyMarkingDebuff(target)
    if not isCreature(target) then
        return
    end

    local expiresAt = os.time() + CONFIG.debuffDuration
    if isPlayer(target) then
        setPlayerStorageValue(target, CONFIG.storageMarkUntil, expiresAt)
    else
        doCreatureSetStorage(target, CONFIG.storageMarkUntil, expiresAt)
    end

    doSendMagicEffect(getThingPos(target), CONFIG.markEffect)
end

local function markTargetsAtPos(pos, caster)
    local status, tile = pcall(getTileInfo, pos)
    if not status or not tile or not tile.creatures or tile.creatures <= 0 then
        return
    end

    local markedCreatures = {}
    for stackpos = 1, 255 do
        local thing = getThingFromPos({x = pos.x, y = pos.y, z = pos.z, stackpos = stackpos})
        if thing and thing.uid and thing.uid > 0 and isCreature(thing.uid) then
            local targetUid = thing.uid
            if not isInArray(markedCreatures, targetUid) and not isFriendlyCreature(caster, targetUid) then
                applyMarkingDebuff(targetUid)
                table.insert(markedCreatures, targetUid)
            end
        end
    end
end

local function sendCenterEffect(pos, dir)
    local effectId = CENTER_EFFECTS[dir] or CENTER_EFFECTS[2]
    local offset = CENTER_OFFSETS[dir]
    local effectPos = {
        x = pos.x + (offset and offset.x or 0),
        y = pos.y + (offset and offset.y or 0),
        z = pos.z
    }
    doSendMagicEffect(effectPos, effectId)
end

local function restoreCompanionMovement(companion)
    if isCreature(companion) then
        doCreatureSetNoMove(companion, false)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    local casterPos = getThingPos(cid)
    local companion = findCompanion(cid)

    if not companion then
        doPlayerSendCancel(cid, "Your Akamaru or clone must be summoned to use this jutsu.")
        doSendMagicEffect(casterPos, CONFIG.failEffect)
        return false
    end

    local dir = getCreatureLookDirection(cid)
    if not DIRECTION_OFFSETS[dir] then
        dir = 2
    end

    doCreatureSetLookDirection(companion, dir)

    local refLevel = getReferenceLevel(cid)
    local distance = getDashDistance(refLevel)
    local stopMovement = false

    doCreatureSetNoMove(companion, true)

    for step = 1, distance do
        addEvent(function()
            if not isCreature(cid) or not isCreature(companion) then
                return
            end

            if stopMovement then
                if step == distance then
                    restoreCompanionMovement(companion)
                end
                return
            end

            local currentPos = getCreaturePosition(companion)
            local offset = DIRECTION_OFFSETS[dir]
            local nextPos = {
                x = currentPos.x + offset.x,
                y = currentPos.y + offset.y,
                z = currentPos.z
            }

            if canPassTile(nextPos, true) then
                doTeleportThing(companion, nextPos, true)
                sendCenterEffect(nextPos, dir)
                markTargetsAtPos(nextPos, cid)

                local leftPos, rightPos = getLateralPos(nextPos, dir)
                if canPassTile(leftPos, false) then
                    doSendMagicEffect(leftPos, CONFIG.waterEffect)
                    markTargetsAtPos(leftPos, cid)
                end
                if canPassTile(rightPos, false) then
                    doSendMagicEffect(rightPos, CONFIG.waterEffect)
                    markTargetsAtPos(rightPos, cid)
                end
            else
                stopMovement = true
            end

            if step == distance or stopMovement then
                restoreCompanionMovement(companion)
            end
        end, step * CONFIG.stepDelay)
    end

    return true
end
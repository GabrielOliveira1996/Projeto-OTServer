local BYA_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE
local SCAN_INTERVAL = 2000
local CHAKRA_DRAIN_PERCENT = 0.02
local SCAN_RANGE = 100
local TAIJUTSU_CONDITION_SUBID = CONDITION_HINATA_BYAKUGAN_TAIJUTSU_SUBID
local BYAKUGAN_MARK_PREFIX = 'Byakugan: '
local BYAKUGAN_MINIMAP_ON = 'BYAKUGAN_MINIMAP_ON'
local activeScans = {}
local taijutsuConditions = {}

for bonus = 1, 30 do
    local condition = createConditionObject(CONDITION_ATTRIBUTES)
    setConditionParam(condition, CONDITION_PARAM_TICKS, -1)
    setConditionParam(condition, CONDITION_PARAM_SUBID, TAIJUTSU_CONDITION_SUBID)
    setConditionParam(condition, CONDITION_PARAM_SKILL_FIST, bonus)
    setConditionParam(condition, CONDITION_PARAM_BUFF, 1)
    taijutsuConditions[bonus] = condition
end

local function updateTaijutsuBonus(cid, scan)
    local bonus = getHinataByakuganTaijutsuBonus(cid)
    if scan.taijutsuBonus == bonus then return end

    doRemoveCondition(cid, CONDITION_ATTRIBUTES, TAIJUTSU_CONDITION_SUBID)
    if bonus > 0 then
        doAddCondition(cid, taijutsuConditions[bonus])
    end
    scan.taijutsuBonus = bonus
end

local function nextToken(cid)
    local token = getPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_TOKEN)
    if token < 0 then token = 0 end
    token = token + 1
    setPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_TOKEN, token)
    return token
end

local function sameMark(first, second)
    return first and second
        and first.icon == second.icon
        and first.description == second.description
        and first.position.x == second.position.x
        and first.position.y == second.position.y
        and first.position.z == second.position.z
end

local function removeMarkers(cid, scan)
    if not isPlayer(cid) or not scan then return end

    for _, mark in pairs(scan.markers) do
        doPlayerRemoveMapMark(cid, mark.position, mark.icon, mark.description)
    end
    if scan.controlPosition then
        doPlayerRemoveMapMark(cid, scan.controlPosition, MAPMARK_TICK, BYAKUGAN_MINIMAP_ON)
    end
end

local function deactivateByakugan(cid, message)
    if not isPlayer(cid) then return end

    local scan = activeScans[cid]
    removeMarkers(cid, scan)
    activeScans[cid] = nil
    setPlayerStorageValue(cid, BYA_STORAGE, -1)
    doRemoveCondition(cid, CONDITION_ATTRIBUTES, TAIJUTSU_CONDITION_SUBID)
    nextToken(cid)
    if message then
        doPlayerSendTextMessage(cid, 22, message)
    end
end

local function getMarkInfo(creature)
    local name = getCreatureName(creature)
    if isNpc(creature) then
        return MAPMARK_TEMPLE, BYAKUGAN_MARK_PREFIX .. 'NPC: ' .. name
    elseif isPlayer(creature) then
        if isPlayerGhost(creature) then return nil end
        return MAPMARK_SKULL, BYAKUGAN_MARK_PREFIX .. 'Player: ' .. name
    elseif isMonster(creature) then
        return MAPMARK_SWORD, BYAKUGAN_MARK_PREFIX .. 'Monster: ' .. name
    end
end

local function updateNearbyEntities(cid, scan)
    local center = getCreaturePosition(cid)
    local currentMarkers = {}
    local spectators = getSpectators(center, SCAN_RANGE, SCAN_RANGE, false) or {}
    for _, creature in ipairs(spectators) do
        if creature ~= cid and isCreature(creature) then
            local position = getCreaturePosition(creature)
            local distance = math.max(math.abs(position.x - center.x), math.abs(position.y - center.y))
            if position.z == center.z and distance <= SCAN_RANGE then
                local icon, description = getMarkInfo(creature)
                if icon then
                    currentMarkers[creature] = {
                        position = {x = position.x, y = position.y, z = position.z},
                        icon = icon,
                        description = description
                    }
                end
            end
        end
    end

    for creature, oldMark in pairs(scan.markers) do
        if not sameMark(oldMark, currentMarkers[creature]) then
            doPlayerRemoveMapMark(cid, oldMark.position, oldMark.icon, oldMark.description)
        end
    end
    for creature, newMark in pairs(currentMarkers) do
        if not sameMark(scan.markers[creature], newMark) then
            doPlayerAddMapMark(cid, newMark.position, newMark.icon, newMark.description)
        end
    end

    scan.markers = currentMarkers
end

local function byakuganTick(cid, token)
    if not isPlayer(cid) then
        activeScans[cid] = nil
        return
    end

    if getPlayerStorageValue(cid, BYA_STORAGE) <= 0
        or getPlayerStorageValue(cid, STORAGE_HINATA_BYAKUGAN_TOKEN) ~= token then
        return
    end

    local scan = activeScans[cid]
    if not scan or scan.token ~= token then return end

    local tickCost = math.max(1, math.floor(getCreatureMaxMana(cid) * CHAKRA_DRAIN_PERCENT))
    if getCreatureMana(cid) < tickCost then
        deactivateByakugan(cid, "Byakugan deactivated due to lack of chakra.")
        return
    end

    doPlayerRemoveMana(cid, tickCost)
    updateTaijutsuBonus(cid, scan)
    doSendMagicEffect(getThingPos(cid), 13)
    updateNearbyEntities(cid, scan)
    addEvent(byakuganTick, SCAN_INTERVAL, cid, token)
end

function onCastSpell(cid, var)
    if getPlayerStorageValue(cid, BYA_STORAGE) > 0 then
        deactivateByakugan(cid, "Byakugan Deactivated!")
        return true
    end

    local token = nextToken(cid)
    setPlayerStorageValue(cid, BYA_STORAGE, 1)
    local position = getCreaturePosition(cid)
    local scan = {token = token, markers = {}, controlPosition = position}
    activeScans[cid] = scan
    updateTaijutsuBonus(cid, scan)

    doPlayerAddMapMark(cid, position, MAPMARK_TICK, BYAKUGAN_MINIMAP_ON)
    doPlayerSendTextMessage(cid, 22, "Byakugan Activated! Nearby players, monsters and NPCs are marked on your minimap.")
    doSendMagicEffect(position, 92)

    updateNearbyEntities(cid, scan)
    addEvent(byakuganTick, SCAN_INTERVAL, cid, token)
    return true
end
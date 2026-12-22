local MARKED = 1
local CHARGING = 2
local MAX_DISTANCE = 50
local CHARGE_SECONDS = 3
local MANA_COST = 300

local function getMarkPosition(cid)
    local x = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X)
    local y = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y)
    local z = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z)
    if x < 0 or y < 0 or z < 0 then
        return nil
    end

    return {x = x, y = y, z = z}
end

local function clearMark(cid)
    unregisterCreatureEvent(cid, "MushiShunshinMove")
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE, 0)

    local token = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN, math.max(0, token) + 1)
end

local function isWithinRange(cid, mark)
    local position = getThingPos(cid)
    return getDistanceBetween(position, mark) <= MAX_DISTANCE
end

local function advanceCharge(cid, token, second)
    if not isPlayer(cid)
        or getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE) ~= CHARGING
        or getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN) ~= token then
        return
    end

    local mark = getMarkPosition(cid)
    if not mark or not isWithinRange(cid, mark) then
        doSendMagicEffect(getThingPos(cid), 10)
        clearMark(cid)
        doPlayerSendCancel(cid, "The insect mark was lost. Create a new mark.")
        return
    end

    doSendMagicEffect(mark, 14)
    doSendAnimatedText(getThingPos(cid), tostring(second), 210)

    if second < CHARGE_SECONDS then
        addEvent(advanceCharge, 1000, cid, token, second + 1)
        return
    end

    local origin = getThingPos(cid)
    if doTeleportThing(cid, mark, true) then
        doSendMagicEffect(origin, 10)
        doSendMagicEffect(mark, 10)
        doSendMagicEffect(mark, 14)
    else
        doPlayerSendCancel(cid, "The marked tile is blocked; create a new mark.")
    end
    clearMark(cid)
end

function onCastSpell(cid, var)
    local state = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE)

    if state == CHARGING then
        doPlayerSendCancel(cid, "Mushi Shunshin is charging. Please wait.")
        return false
    end

    if state ~= MARKED then
        local position = getThingPos(cid)
        clearMark(cid)
        setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X, position.x)
        setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y, position.y)
        setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z, position.z)
        setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE, MARKED)
        registerCreatureEvent(cid, "MushiShunshinMove")
        doSendMagicEffect(position, 14)
        doSendAnimatedText(position, "0", 210)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "Insect mark created. Cast again within 50 sqm to return.")
        return true
    end

    local mark = getMarkPosition(cid)
    if not mark or not isWithinRange(cid, mark) then
        doSendMagicEffect(getThingPos(cid), 10)
        clearMark(cid)
        doPlayerSendCancel(cid, "The insect mark was broken because you moved more than 50 sqm away. Create a new mark.")
        return false
    end

    if getPlayerMana(cid) < MANA_COST then
        doPlayerSendCancel(cid, "You need 300 mana to activate Mushi Shunshin.")
        return false
    end

    local token = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN)
    token = math.max(0, token) + 1
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN, token)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE, CHARGING)
    doPlayerRemoveMana(cid, MANA_COST)
    addEvent(advanceCharge, 1000, cid, token, 1)
    return true
end

local MARKED = 1
local CHASING = 2
local EXPLODING = 3

local function clearKousaku(cid)
    unregisterCreatureEvent(cid, "MushiKousakuThink")
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)
    local token = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TOKEN, math.max(0, token) + 1)
end

function onCastSpell(cid, var)
    local state = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE)
    if state > 0 then
        local mark = {
            x = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X),
            y = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y),
            z = getPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z)
        }
        if mark.x >= 0 and mark.y >= 0 and mark.z >= 0 then
            doSendMagicEffect(mark, 10)
        end
        clearKousaku(cid)
    end

    local position = getThingPos(cid)

    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_X, position.x)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Y, position.y)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_MARK_Z, position.z)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_STATE, MARKED)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TARGET, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_X, position.x)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Y, position.y)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_CHASE_Z, position.z)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_EXPLOSION_PULSE, 0)
    setPlayerStorageValue(cid, STORAGE_SHINO_KOUSAKU_TIMER_TICKS, 0)
    if not registerCreatureEvent(cid, "MushiKousakuThink") then
        clearKousaku(cid)
        doPlayerSendCancel(cid, "Kikaichu Kousaku could not be activated.")
        return false
    end

    doSendMagicEffect(position, 14)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
        "Kikaichu Kousaku mark placed. Hostiles within 5 sqm will be pursued.")
    return true
end

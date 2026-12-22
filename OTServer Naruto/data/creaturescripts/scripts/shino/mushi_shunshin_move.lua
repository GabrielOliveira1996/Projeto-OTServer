local MARKED = 1
local MAX_DISTANCE = 50

local function clearMark(cid)
    unregisterCreatureEvent(cid, "MushiShunshinMove")
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z, -1)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE, 0)

    local token = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN)
    setPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_TOKEN, math.max(0, token) + 1)
end

function onMove(cid, oldPosition, newPosition)
    if not isPlayer(cid)
        or getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_STATE) ~= MARKED then
        return true
    end

    local mark = {
        x = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_X),
        y = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Y),
        z = getPlayerStorageValue(cid, STORAGE_SHINO_INSECT_MARK_Z)
    }

    if mark.x < 0 or mark.y < 0 or mark.z < 0 then
        clearMark(cid)
        return true
    end

    local oldDistance = getDistanceBetween(oldPosition, mark)
    local newDistance = getDistanceBetween(newPosition, mark)
    if newDistance ~= oldDistance then
        doSendAnimatedText(newPosition, tostring(newDistance), 210)
    end

    if newDistance > MAX_DISTANCE then
        doSendMagicEffect(newPosition, 10)
        clearMark(cid)
        doPlayerSendCancel(cid, "The insect mark was broken because you moved more than 50 sqm away. Create a new mark.")
    end

    return true
end

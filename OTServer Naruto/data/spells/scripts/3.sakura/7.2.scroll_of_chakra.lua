local SCROLL_RESULT_ID = 2214
local SCROLL_RESULT_COUNT = 1
local CRAFT_EFFECT = 14

local MATERIALS = {
    {id = 2132, count = 1, name = "Empty Scroll"},
    {id = 2789, count = 10, name = "Brown Mushrooms"},
    {id = 2677, count = 10, name = "Strawberries"}
}

local function refundMaterials(cid, removedList)
    for _, mat in ipairs(removedList) do
        doPlayerAddItem(cid, mat.id, mat.count)
    end
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local pos = getThingPos(cid)

    for _, mat in ipairs(MATERIALS) do
        if getPlayerItemCount(cid, mat.id) < mat.count then
            local itemName = (getItemNameById and getItemNameById(mat.id)) or mat.name
            doPlayerSendCancel(cid, "Missing: " .. mat.count .. "x " .. itemName .. ".")
            doSendMagicEffect(pos, 2)
            return false
        end
    end

    local removed = {}
    for _, mat in ipairs(MATERIALS) do
        if doPlayerRemoveItem(cid, mat.id, mat.count) then
            table.insert(removed, mat)
        else
            refundMaterials(cid, removed)
            doPlayerSendCancel(cid, "Could not consume required materials.")
            doSendMagicEffect(pos, 2)
            return false
        end
    end

    local added = doPlayerAddItem(cid, SCROLL_RESULT_ID, SCROLL_RESULT_COUNT)
    if added and added ~= LUA_ERROR then
        doSendMagicEffect(pos, CRAFT_EFFECT)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "You created a Scroll of Chakra!")
        return true
    end

    refundMaterials(cid, removed)
    doPlayerSendCancel(cid, "Not enough capacity or inventory space.")
    doSendMagicEffect(pos, 2)
    return false
end
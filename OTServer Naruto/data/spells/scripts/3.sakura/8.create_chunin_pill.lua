local PILL_ID = 2145
local PILL_AMOUNT = 5
local INGREDIENT_ID = 2789
local INGREDIENT_QTY = 1
local MAX_STACK = 100
local CRAFT_EFFECT = 12

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local pos = getThingPos(cid)

    if getPlayerItemCount(cid, INGREDIENT_ID) < INGREDIENT_QTY then
        doPlayerSendCancel(cid, "You need " .. INGREDIENT_QTY .. " Brown Mushroom.")
        doSendMagicEffect(pos, 2)
        return false
    end

    local backpack = getPlayerSlotItem(cid, CONST_SLOT_BACKPACK)
    if not backpack or backpack.uid == 0 then
        doPlayerSendCancel(cid, "You need a backpack.")
        doSendMagicEffect(pos, 2)
        return false
    end

    local size = getContainerSize(backpack.uid)
    for i = 0, (size - 1) do
        local item = getContainerItem(backpack.uid, i)
        if item and item.uid > 0 and item.itemid == PILL_ID and item.type < MAX_STACK then
            if doPlayerRemoveItem(cid, INGREDIENT_ID, INGREDIENT_QTY) then
                local newCount = math.min(MAX_STACK, item.type + PILL_AMOUNT)
                doTransformItem(item.uid, PILL_ID, newCount)
                doSendMagicEffect(pos, CRAFT_EFFECT)
                doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "You added " .. PILL_AMOUNT .. " Chunin Pills to your stack!")
                return true
            end
        end
    end

    if not doPlayerRemoveItem(cid, INGREDIENT_ID, INGREDIENT_QTY) then
        doPlayerSendCancel(cid, "Could not consume the required ingredient.")
        doSendMagicEffect(pos, 2)
        return false
    end

    local added = doPlayerAddItem(cid, PILL_ID, PILL_AMOUNT)
    if added and added ~= LUA_ERROR then
        doSendMagicEffect(pos, CRAFT_EFFECT)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "You synthesized " .. PILL_AMOUNT .. " Chunin Pills!")
        return true
    end

    doPlayerAddItem(cid, INGREDIENT_ID, INGREDIENT_QTY)
    doPlayerSendCancel(cid, "Your backpack is full.")
    doSendMagicEffect(pos, 2)
    return false
end
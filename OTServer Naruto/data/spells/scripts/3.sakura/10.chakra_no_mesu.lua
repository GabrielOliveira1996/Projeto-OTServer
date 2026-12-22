local TRANSFORM_VOCATIONS = {29, 30, 31}
local ACTIVATE_EFFECT = 12
local FAIL_EFFECT = 2

local function setForm(cid, lookType, targetVocation)
    if lookType then doSetCreatureOutfit(cid, {lookType = lookType}, -1) end
    if targetVocation then doPlayerSetVocation(cid, targetVocation) end
    doSendMagicEffect(getCreaturePosition(cid), ACTIVATE_EFFECT)
end

local function applyChakraNoMesu(cid, lookType, targetVocation, reqControl, currentControl)
    if currentControl < reqControl then
        doSendMagicEffect(getCreaturePosition(cid), FAIL_EFFECT)
        doPlayerSendCancel(cid, "Your chakra control is only " .. currentControl .. ". You need " .. reqControl .. " to use Chakra no Mesu.")
        return false
    end
    setForm(cid, lookType, targetVocation)
    return true
end

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local level = getPlayerLevel(cid)
    local control = SKILL_CONTROL ~= nil and getPlayerSkillLevel(cid, SKILL_CONTROL) or 0
    local vocation = getPlayerVocation(cid)
    local pos = getCreaturePosition(cid)

    if vocation == SAKURA_SHIPPUDEN_VOCATION then
        if level >= 100 and level <= 179 then
            return applyChakraNoMesu(cid, SAKURA_SHIPPUDEN_CHAKRA_NO_MESU_OUTFIT, SAKURA_SHIPPUDEN_CHAKRA_NO_MESU_VOCATION, CONTROL_NECESSARY_TO_SHIPPUDEN_CHAKRA_NO_MESU or 0, control)
        end
        doPlayerSendCancel(cid, "You need to be level 100 to 179 to use Chakra no Mesu in Shippuden form.")
    elseif vocation == SAKURA_WAR_VOCATION then
        if level >= 180 and level <= 249 then
            return applyChakraNoMesu(cid, SAKURA_WAR_CHAKRA_NO_MESU_OUTFIT, SAKURA_WAR_CHAKRA_NO_MESU_VOCATION, CONTROL_NECESSARY_TO_WAR_CHAKRA_NO_MESU or 0, control)
        end
        doPlayerSendCancel(cid, "You need to be level 180 to 299 to use Chakra no Mesu in War form.")
    elseif vocation == SAKURA_SHINSU_VOCATION then
        if level >= 300 then
            return applyChakraNoMesu(cid, SAKURA_SHINSU_CHAKRA_NO_MESU_OUTFIT, SAKURA_SHINSU_CHAKRA_NO_MESU_VOCATION, CONTROL_NECESSARY_TO_SHINSU_CHAKRA_NO_MESU or 0, control)
        end
        doPlayerSendCancel(cid, "You need to be at least level 300 to use Chakra no Mesu in Shinsu form.")
    elseif isInArray(TRANSFORM_VOCATIONS, vocation) then
        if level >= 300 then
            setForm(cid, SAKURA_SHINSU_OUTFIT, SAKURA_SHINSU_VOCATION)
        elseif level >= 180 then
            setForm(cid, SAKURA_WAR_OUTFIT, SAKURA_WAR_VOCATION)
        elseif level >= 100 then
            setForm(cid, SAKURA_SHIPPUDEN_OUTFIT, SAKURA_SHIPPUDEN_VOCATION)
        end
        return true
    else
        doPlayerSendCancel(cid, "You cannot use Chakra no Mesu in your current state.")
    end

    doSendMagicEffect(pos, FAIL_EFFECT)
    return false
end
local STORAGE_LION = STORAGE_HINATA_JUSHO_SOSHIKEN
local CHAKRA_PER_TICK = 100
local CHAKRA_INTERVAL = 2000
local EFFECT_ACTIVATION = 56 -- efeito ao ativar jutsu

local function getSoshikenOutfit(level)
    if level >= 300 then
        return 195
    elseif level >= 200 then
        return 194
    end
    return 186
end

local function getSoshikenVocation(level)
    if level >= 300 then
        return 48
    elseif level >= 200 then
        return 47
    elseif level >= 100 then
        return 46
    end
    return nil
end

local function getBaseHinataVocation(level)
    if level >= 250 then
        return 45
    elseif level >= 180 then
        return 44
    end
    return 43
end

local function restoreBaseVocation(cid)
    local vocation = getPlayerVocation(cid)
    if vocation >= 46 and vocation <= 48 then
        doPlayerSetVocation(cid, getBaseHinataVocation(getPlayerLevel(cid)))
    end
end

local function deactivateSoshiken(cid, message)
    setPlayerStorageValue(cid, STORAGE_LION, 0)
    doRemoveCondition(cid, CONDITION_OUTFIT)
    restoreBaseVocation(cid)
    if message then
        doPlayerSendTextMessage(cid, 22, message)
    end
end

local function updateSoshikenVocation(cid)
    local level = getPlayerLevel(cid)
    local vocation = getSoshikenVocation(level)
    if vocation and getPlayerVocation(cid) ~= vocation then
        doPlayerSetVocation(cid, vocation)
    end

    local outfit = getSoshikenOutfit(level)
    if getCreatureOutfit(cid).lookType ~= outfit then
        doSetCreatureOutfit(cid, {lookType = outfit}, -1)
    end
end

function onCastSpell(cid, var)
    if getPlayerStorageValue(cid, STORAGE_LION) > 0 then
        deactivateSoshiken(cid, "Soshiken: Deactivated!")
        return true
    end

    local vocation = getSoshikenVocation(getPlayerLevel(cid))
    if not vocation then
        doPlayerSendCancel(cid, "You need level 100 to activate Soshiken.")
        return false
    end

    -- verificação de mana mínima para ligar
    if getCreatureMana(cid) < CHAKRA_PER_TICK then
        doPlayerSendCancel(cid, "Low chakra to maintain Soshiken.")
        return false
    end

    -- ativa a storage e muda a outfit
    doPlayerSetVocation(cid, vocation)
    setPlayerStorageValue(cid, STORAGE_LION, 1)
    doSetCreatureOutfit(cid, {lookType = getSoshikenOutfit(getPlayerLevel(cid))}, -1)

    doSendMagicEffect(getThingPos(cid), EFFECT_ACTIVATION)
    doPlayerSendTextMessage(cid, 22, "Jushou Soshiken: Activated!")

    -- função de loop apenas para consumo de mana e controle de outfit
    local function consumeManaLion(cid)
        if not isCreature(cid) or getPlayerStorageValue(cid, STORAGE_LION) <= 0 then
            if isCreature(cid) then 
                doRemoveCondition(cid, CONDITION_OUTFIT) 
            end
            return false
        end

        if getCreatureMana(cid) >= CHAKRA_PER_TICK then
            updateSoshikenVocation(cid)
            doPlayerRemoveMana(cid, -CHAKRA_PER_TICK)
            addEvent(consumeManaLion, CHAKRA_INTERVAL, cid)
        else
            deactivateSoshiken(cid, "Jushou Soshiken Deactivated: Low Chakra!")
        end
    end

    consumeManaLion(cid)
    return true
end
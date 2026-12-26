local CONFIG_PORTOES = { -- 40, 80, 120, 150, 180, 200, 250, 300
    [1] = { storage = STORAGE_ROCK_LEE_KAIMON,  minLevel = 20,  speed = 50,  agility = 2,  hpDrain = -10,  name = "Gate of Opening",      msg = "Kaimon! Gate of Opening." },
    [2] = { storage = STORAGE_ROCK_LEE_KYUMON,  minLevel = 20,  speed = 100, agility = 4,  hpDrain = -20,  name = "Gate of Energy",       msg = "Kyumon! Gate of Energy." },
    [3] = { storage = STORAGE_ROCK_LEE_SEIMON,  minLevel = 20, speed = 150, agility = 8,  hpDrain = -40,  name = "Gate of Life",         msg = "Seimon! Gate of Life." },
    [4] = { storage = STORAGE_ROCK_LEE_SHOMON,  minLevel = 20, speed = 200, agility = 12, hpDrain = -60,  name = "Gate of Pain",         msg = "Shomon! Gate of Pain." },
    [5] = { storage = STORAGE_ROCK_LEE_TOMON,   minLevel = 20, speed = 250, agility = 20, hpDrain = -120, name = "Gate of Limit",        msg = "Tomon! Gate of Limit." },
    [6] = { storage = STORAGE_ROCK_LEE_KEIMON,  minLevel = 20, speed = 300, agility = 32, hpDrain = -240, name = "Gate of View",         msg = "Keimon! Gate of View." },
    [7] = { storage = STORAGE_ROCK_LEE_KYOMON,  minLevel = 20, speed = 350, agility = 52, hpDrain = -480, name = "Gate of Wonder",       msg = "Kyomon! Gate of Wonder." },
    [8] = { storage = STORAGE_ROCK_LEE_SHIMON,  minLevel = 20, speed = 400, agility = 84, hpDrain = -960, name = "Gate of Death",        msg = "Shimon! Gate of Death." },
}

-- voca��o => port�o => outfit
local OUTFITS_POR_VOCACAO = {
    [49] = { [1] = 373, [2] = 373, [3] = 371, [4] = 371, [5] = 371, [6] = 371, [7] = 341, [8] = 341 }, -- Rock Lee
    [50] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- Shippuden
    [51] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- War
    [52] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- Master
}

local SPEED_CONDITIONS = {}
local ATTRIBUTE_CONDITIONS = {}
local DRAIN_CONDITIONS = {}
local OUTFIT_CONDITIONS = {}

for i, config in ipairs(CONFIG_PORTOES) do
    SPEED_CONDITIONS[i] = createConditionObject(CONDITION_HASTE)
    setConditionParam(SPEED_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(SPEED_CONDITIONS[i], CONDITION_PARAM_SPEED, config.speed)
    setConditionParam(SPEED_CONDITIONS[i], CONDITION_PARAM_SUBID, CONDITION_ROCK_LEE_GATE_SUBID)

    ATTRIBUTE_CONDITIONS[i] = createConditionObject(CONDITION_ATTRIBUTES)
    setConditionParam(ATTRIBUTE_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(ATTRIBUTE_CONDITIONS[i], CONDITION_PARAM_SUBID, CONDITION_ROCK_LEE_GATE_SUBID)
    setConditionParam(ATTRIBUTE_CONDITIONS[i], CONDITION_PARAM_SKILL_CLUB, config.agility)
    setConditionParam(ATTRIBUTE_CONDITIONS[i], CONDITION_PARAM_SKILL_FIST, config.agility)
    setConditionParam(ATTRIBUTE_CONDITIONS[i], CONDITION_PARAM_BUFF, true)

    DRAIN_CONDITIONS[i] = createConditionObject(CONDITION_REGENERATION)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_SUBID, CONDITION_ROCK_LEE_GATE_SUBID)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_HEALTHGAIN, config.hpDrain)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_HEALTHTICKS, 1000)

    OUTFIT_CONDITIONS[i] = {}
    for vocId, outfits in pairs(OUTFITS_POR_VOCACAO) do
        if outfits[i] then
            local condOutfit = createConditionObject(CONDITION_OUTFIT)
            setConditionParam(condOutfit, CONDITION_PARAM_TICKS, -1)
            setConditionParam(condOutfit, CONDITION_PARAM_SUBID, CONDITION_ROCK_LEE_GATE_SUBID)
            addOutfitCondition(condOutfit, {lookType = outfits[i]})
            OUTFIT_CONDITIONS[i][vocId] = condOutfit
        end
    end
end

function onCastSpell(cid, var)
    local level = getPlayerLevel(cid)
    local vocId = getPlayerVocation(cid)
    local atual = 0

    -- verifica qual � o �ltimo port�o aberto
    for i = #CONFIG_PORTOES, 1, -1 do
        if getPlayerStorageValue(cid, CONFIG_PORTOES[i].storage) == 1 then
            atual = i
            break
        end
    end

    -- se j� estiver no oitavo port�o, n�o pode abrir mais
    if atual == #CONFIG_PORTOES then
        doPlayerSendCancel(cid, "The Gate of Death is already open.")
        return false
    end

    local proximo = atual + 1
    local config = CONFIG_PORTOES[proximo]
    if level < config.minLevel then
        doPlayerSendCancel(cid, config.name .. " requires level " .. config.minLevel .. ".")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    -- se subir de port�o, desativa o anterior
    if atual > 0 then
        setPlayerStorageValue(cid, CONFIG_PORTOES[atual].storage, 0)
        doRemoveCondition(cid, CONDITION_HASTE, CONDITION_ROCK_LEE_GATE_SUBID)
        doRemoveCondition(cid, CONDITION_ATTRIBUTES, CONDITION_ROCK_LEE_GATE_SUBID)
        doRemoveCondition(cid, CONDITION_REGENERATION, CONDITION_ROCK_LEE_GATE_SUBID)
        doRemoveCondition(cid, CONDITION_OUTFIT, CONDITION_ROCK_LEE_GATE_SUBID)
    end

    -- ativa o pr�xim port�o
    setPlayerStorageValue(cid, config.storage, 1)
    
    -- condi��o de velocidade de movimento
    doAddCondition(cid, SPEED_CONDITIONS[proximo])

    -- Taijutsu and agility bonuses
    doAddCondition(cid, ATTRIBUTE_CONDITIONS[proximo])

    -- condi��o de dreno de vida por segundo
    doAddCondition(cid, DRAIN_CONDITIONS[proximo])

    -- condi��o de outfit baseada na voca��o atual
    if OUTFIT_CONDITIONS[proximo] and OUTFIT_CONDITIONS[proximo][vocId] then
        doAddCondition(cid, OUTFIT_CONDITIONS[proximo][vocId])
    end

    -- efeitos e mensagens
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, config.msg)
    doSendMagicEffect(getCreaturePosition(cid), 106) -- Aura de Chakra

    return true
end
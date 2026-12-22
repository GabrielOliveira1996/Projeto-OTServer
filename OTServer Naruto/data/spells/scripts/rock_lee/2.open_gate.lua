-- CONFIGURAÇÃO DOS BÔNUS DE CADA PORTÃO
local CONFIG_PORTOES = {
    [1] = { storage = STORAGE_ROCK_LEE_KAIMON,  speed = 50, club = 2,  hpDrain = -10,  msg = "Kaimon! O Portão da Abertura." },
    [2] = { storage = STORAGE_ROCK_LEE_KYUMON,  speed = 100, club = 4,  hpDrain = -20,  msg = "Ky?mon! O Portão da Energia." },
    [3] = { storage = STORAGE_ROCK_LEE_SEIMON,  speed = 150, club = 8,  hpDrain = -40,  msg = "Seimon! O Portão da Vida." },
    [4] = { storage = STORAGE_ROCK_LEE_SHOMON,  speed = 200, club = 12, hpDrain = -60, msg = "Sh?mon! O Portão da Dor." },
    [5] = { storage = STORAGE_ROCK_LEE_TOMON,   speed = 250, club = 20, hpDrain = -120, msg = "T?mon! O Portão do Encerramento." },
    [6] = { storage = STORAGE_ROCK_LEE_KEIMON,  speed = 300, club = 32, hpDrain = -240, msg = "Keimon! O Portão da Visão." },
    [7] = { storage = STORAGE_ROCK_LEE_KYOMON,  speed = 350, club = 52, hpDrain = -480, msg = "Ky?mon! O Portão da Maravilha." },
    [8] = { storage = STORAGE_ROCK_LEE_SHIMON,  speed = 400, club = 84, hpDrain = -960, msg = "Shimon! O Portão da Morte." },
}

-- vocação => portão => outfit
local OUTFITS_POR_VOCACAO = {
    [49] = { [1] = 373, [2] = 373, [3] = 371, [4] = 371, [5] = 371, [6] = 371, [7] = 341, [8] = 341 }, -- Rock Lee
    [50] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- Shippuden
    [51] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- War
    [52] = { [1] = 374, [2] = 374, [3] = 340, [4] = 340, [5] = 340, [6] = 340, [7] = 339, [8] = 339 }, -- Master
}

local SPEED_CONDITIONS = {}
local CLUB_CONDITIONS = {}
local DRAIN_CONDITIONS = {}
local OUTFIT_CONDITIONS = {}

for i, config in ipairs(CONFIG_PORTOES) do
    SPEED_CONDITIONS[i] = createConditionObject(CONDITION_HASTE)
    setConditionParam(SPEED_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(SPEED_CONDITIONS[i], CONDITION_PARAM_SPEED, config.speed)

    CLUB_CONDITIONS[i] = createConditionObject(CONDITION_ATTRIBUTES)
    setConditionParam(CLUB_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(CLUB_CONDITIONS[i], CONDITION_PARAM_SKILL_CLUB, config.club)

    DRAIN_CONDITIONS[i] = createConditionObject(CONDITION_REGENERATION)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_TICKS, -1)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_HEALTHGAIN, config.hpDrain)
    setConditionParam(DRAIN_CONDITIONS[i], CONDITION_PARAM_HEALTHTICKS, 1000)

    OUTFIT_CONDITIONS[i] = {}
    for vocId, outfits in pairs(OUTFITS_POR_VOCACAO) do
        if outfits[i] then
            local condOutfit = createConditionObject(CONDITION_OUTFIT)
            setConditionParam(condOutfit, CONDITION_PARAM_TICKS, -1)
            addOutfitCondition(condOutfit, {lookType = outfits[i]})
            OUTFIT_CONDITIONS[i][vocId] = condOutfit
        end
    end
end

function onCastSpell(cid, var)
    local vocId = getPlayerVocation(cid)
    local atual = 0

    -- verifica qual é o último portão aberto
    for i = #CONFIG_PORTOES, 1, -1 do
        if getPlayerStorageValue(cid, CONFIG_PORTOES[i].storage) == 1 then
            atual = i
            break
        end
    end

    -- se já estiver no oitavo portão, não pode abrir mais
    if atual == #CONFIG_PORTOES then
        doPlayerSendCancel(cid, "Você já abriu o Portão da Morte, não há mais o que liberar!")
        return false
    end

    local proximo = atual + 1
    local config = CONFIG_PORTOES[proximo]

    -- se subir de portão, desativa o anterior
    if atual > 0 then
        setPlayerStorageValue(cid, CONFIG_PORTOES[atual].storage, 0)
        -- remove condições antigas para adicionar as novas
        doRemoveCondition(cid, CONDITION_HASTE)
        doRemoveCondition(cid, CONDITION_ATTRIBUTES)
        doRemoveCondition(cid, CONDITION_REGENERATION)
        doRemoveCondition(cid, CONDITION_OUTFIT)
    end

    -- ativa o próxim portão
    setPlayerStorageValue(cid, config.storage, 1)
    
    -- condição de velocidade de movimento
    doAddCondition(cid, SPEED_CONDITIONS[proximo])

    -- condição de velocidade de ataque (club)
    doAddCondition(cid, CLUB_CONDITIONS[proximo])

    -- condição de dreno de vida por segundo
    doAddCondition(cid, DRAIN_CONDITIONS[proximo])

    -- condição de outfit baseada na vocação atual
    if OUTFIT_CONDITIONS[proximo] and OUTFIT_CONDITIONS[proximo][vocId] then
        doAddCondition(cid, OUTFIT_CONDITIONS[proximo][vocId])
    end

    -- efeitos e mensagens
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, config.msg)
    doSendMagicEffect(getCreaturePosition(cid), 106) -- Aura de Chakra

    return true
end
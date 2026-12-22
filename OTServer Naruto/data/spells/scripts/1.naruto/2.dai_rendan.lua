local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)

-- Apenas vocacoes base do Naruto (1..4) e Sanin Mode (10).
-- Formas da Kyuubi (5, 6, 7, 8, 9, 11, 12, 13) sao bloqueadas.
local ALLOWED_VOCATIONS = {1, 2, 3, 4, 10}
local MAX_CLONE_DISTANCE = 7
local BONUS_PER_EXTRA_CLONE = 0.12 -- +12% por clone adicional (ate +48% com 5 clones)
local MAX_EXTRA_CLONES = 4

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

function onCastSpell(cid, var)
    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local playerVoc = getPlayerVocation(cid)
    local target = getCreatureTarget(cid)
    local playerName = getCreatureName(cid)

    if not isInArray(ALLOWED_VOCATIONS, playerVoc) then
        doPlayerSendCancel(cid, "Kyuubi forms or your current vocation cannot use this jutsu.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Dai Rendan while meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    if target == 0 or not isCreature(target) then
        doPlayerSendCancel(cid, "You need a valid target.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local targetPos = getCreaturePosition(target)
    local playerPos = getCreaturePosition(cid)
    local summons = getCreatureSummons(cid)
    local validClones = {}

    if summons and #summons > 0 then
        for _, summon in ipairs(summons) do
            if isCreature(summon) and getCreatureName(summon) == playerName then
                local isMeditating = getCreatureNoMove(summon)
                local dist = getDistanceBetween(playerPos, getCreaturePosition(summon))
                if not isMeditating and dist <= MAX_CLONE_DISTANCE then
                    table.insert(validClones, summon)
                end
            end
        end
    end

    if #validClones == 0 then
        doPlayerSendCancel(cid, "You need to summon at least one Bunshin.")
        doSendMagicEffect(playerPos, 2)
        return false
    end

    -- Teleporta o primeiro clone valido para o alvo para iniciar o combo
    doTeleportThing(validClones[1], targetPos)
    doSendMagicEffect(targetPos, 2)

    local extraClones = math.min(#validClones - 1, MAX_EXTRA_CLONES)
    local comboMultiplier = 1.0 + (extraClones * BONUS_PER_EXTRA_CLONE)

    local baseMin = (level * 1.8) + (taijutsu * 3.6)
    local baseMax = (level * 3.0) + (taijutsu * 5.4)

    local minDamage = -math.floor(baseMin * comboMultiplier)
    local maxDamage = -math.floor(baseMax * comboMultiplier)

    local effectPos = {x = targetPos.x + 1, y = targetPos.y, z = targetPos.z}
    doSendMagicEffect(effectPos, 80)
    doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, minDamage, maxDamage, 1)

    return true
end
local CONFIG = {
    damageType = COMBAT_PHYSICALDAMAGE,
    teleportEffect = 10,
    biteEffect = 17,
    failEffect = 2,
    biteDelay = 100, -- ms before bite lands
    returnDelay = 400 -- ms before returning to caster
}

local slowCondition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(slowCondition, CONDITION_PARAM_TICKS, 3000)
setConditionFormula(slowCondition, -0.7, 0, -0.7, 0)

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function getMarkingMultiplier(target)
    if type(getMarkedDamageMultiplier) == "function" then
        local multiplier = getMarkedDamageMultiplier(target)
        if type(multiplier) == "number" and multiplier > 0 then
            return multiplier
        end
    end
    return 1.0
end

local function findCompanion(cid)
    local summons = getCreatureSummons(cid)
    local playerName = getPlayerName(cid):lower()

    for _, summon in ipairs(summons) do
        if isCreature(summon) then
            local hasIdentifier = (STORAGE_AKAMARU_IDENTIFIER ~= nil and getCreatureStorage(summon, STORAGE_AKAMARU_IDENTIFIER) == 1)
            local summonName = getCreatureName(summon):lower()
            if hasIdentifier or summonName == "akamaru" or summonName == playerName then
                return summon
            end
        end
    end
    return nil
end

local function returnCompanionToMaster(masterId, companionId)
    if not isCreature(companionId) or not isCreature(masterId) then
        return
    end

    local masterPos = getCreaturePosition(masterId)
    doSendMagicEffect(getCreaturePosition(companionId), CONFIG.teleportEffect)
    doTeleportThing(companionId, masterPos, false)
    doSendMagicEffect(masterPos, CONFIG.teleportEffect)
end

local function executeBite(masterId, companionId, targetId, minDmg, maxDmg)
    if not isCreature(targetId) or not isCreature(companionId) then
        return
    end

    local multiplier = getMarkingMultiplier(targetId)
    local finalMinDmg = -math.floor(math.abs(minDmg) * multiplier)
    local finalMaxDmg = -math.floor(math.abs(maxDmg) * multiplier)

    doTargetCombatHealth(companionId, targetId, CONFIG.damageType, finalMinDmg, finalMaxDmg, CONFIG.biteEffect)
    doAddCondition(targetId, slowCondition)

    addEvent(returnCompanionToMaster, CONFIG.returnDelay, masterId, companionId)
end

function onCastSpell(cid, var)
    if not isCreature(cid) then
        return false
    end

    local casterPos = getThingPos(cid)
    local target = getCreatureTarget(cid)
    if not target or target == 0 or not isCreature(target) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_YOUARENEEDTARGET)
        doSendMagicEffect(casterPos, CONFIG.failEffect)
        return false
    end

    local akamaru = findCompanion(cid)
    if not akamaru then
        doPlayerSendCancel(cid, "You need Akamaru summoned to use this jutsu.")
        doSendMagicEffect(casterPos, CONFIG.failEffect)
        return false
    end

    local targetPos = getCreaturePosition(target)
    local akamaruPos = getCreaturePosition(akamaru)

    doSendMagicEffect(akamaruPos, CONFIG.teleportEffect)
    doTeleportThing(akamaru, targetPos, false)
    doSendMagicEffect(targetPos, CONFIG.teleportEffect)

    local level = getPlayerLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)
    local minDmg = -((taijutsu * 1.5) + (level * 1.0))
    local maxDmg = -((taijutsu * 2.5) + (level * 2.0))

    addEvent(executeBite, CONFIG.biteDelay, cid, akamaru, target, minDmg, maxDmg)
    return true
end
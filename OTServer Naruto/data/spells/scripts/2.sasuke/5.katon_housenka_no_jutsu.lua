local config = {
    shots = 8,
    targetedShots = 4,
    delay = 150,
    effect = 15,
    distEffect = 33,
    damageType = COMBAT_KATON_DAMAGE
}

local function getFireballDamage(cid)
    local lv = getPlayerLevel(cid)
    local mag = getPlayerMagLevel(cid)
    local minVal = math.max(1, (lv * 0.45) + (mag * 1.1) + 8)
    local maxVal = math.max(minVal + 1, (lv * 0.75) + (mag * 1.7) + 18)
    return -math.random(math.floor(minVal), math.floor(maxVal))
end

local function dealAreaScatterDamage(cid, pos, damage, effect)
    local area = {
        {x = 0, y = 0}
    }
    for _, offset in ipairs(area) do
        local checkPos = {x = pos.x + offset.x, y = pos.y + offset.y, z = pos.z}
        local creature = getTopCreature(checkPos).uid
        if isCreature(creature) and creature ~= cid and getCreatureMaster(creature) ~= cid then
            doTargetCombatHealth(cid, creature, config.damageType, damage, damage, effect)
        else
            doSendMagicEffect(checkPos, effect)
        end
    end
end

local function executeHousenka(cid, targetId, staticPos, count)
    if not isCreature(cid) then return end

    local dano = getFireballDamage(cid)
    local userPos = getThingPos(cid)

    if count > (config.shots - config.targetedShots) then
        if isCreature(targetId) then
            local currentTargetPos = getThingPos(targetId)
            doSendDistanceShoot(userPos, currentTargetPos, config.distEffect)
            doTargetCombatHealth(cid, targetId, config.damageType, dano, dano, config.effect)
        else
            doSendDistanceShoot(userPos, staticPos, config.distEffect)
            dealAreaScatterDamage(cid, staticPos, dano, config.effect)
        end
    else
        local randomPos = {
            x = staticPos.x + math.random(-1, 1),
            y = staticPos.y + math.random(-1, 1),
            z = staticPos.z
        }
        doSendDistanceShoot(userPos, randomPos, config.distEffect)
        dealAreaScatterDamage(cid, randomPos, dano, config.effect)
    end

    if count > 1 then
        addEvent(executeHousenka, config.delay, cid, targetId, staticPos, count - 1)
    end
end

function onCastSpell(cid, var)
    local target = getCreatureTarget(cid)
    if not isCreature(target) and var and variantToNumber then
        target = variantToNumber(var)
    end

    if not isCreature(target) then
        doPlayerSendCancel(cid, "You need a target.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local targetPos = getThingPos(target)
    if not targetPos then return false end

    executeHousenka(cid, target, targetPos, config.shots)
    return true
end
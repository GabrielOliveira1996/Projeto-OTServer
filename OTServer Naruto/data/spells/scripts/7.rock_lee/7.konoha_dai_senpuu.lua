local SOUL_COST = 35
local CENTER_EFFECT = 99
local EFFECT_STEP_DELAY = 25
local DAMAGE_TYPE = COMBAT_PHYSICALDAMAGE
local EFFECT_99_OFFSET = {x = 1, y = 1, z = 0}

local AREA = createCombatArea({
    {1, 1, 1, 1, 1},
    {1, 1, 1, 1, 1},
    {1, 1, 3, 1, 1},
    {1, 1, 1, 1, 1},
    {1, 1, 1, 1, 1}
})

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local fist = getPlayerSkillLevel(cid, SKILL_FIST)
    local minDamage = math.floor((level * 2) + (fist * 3) + 30)
    local maxDamage = math.floor((level * 3) + (fist * 4) + 60)
    return minDamage, maxDamage
end

local function sendEffect(position)
    doSendMagicEffect(position, CENTER_EFFECT)
end

local function playAreaEffects(centerPosition)
    local effectIndex = 0

    for radius = 0, 2 do
        for y = -radius, radius do
            for x = -radius, radius do
                if math.max(math.abs(x), math.abs(y)) == radius then
                    effectIndex = effectIndex + 1
                    local effectPosition = {
                        x = centerPosition.x + x + EFFECT_99_OFFSET.x,
                        y = centerPosition.y + y + EFFECT_99_OFFSET.y,
                        z = centerPosition.z + EFFECT_99_OFFSET.z
                    }
                    addEvent(sendEffect, (effectIndex - 1) * EFFECT_STEP_DELAY, effectPosition)
                end
            end
        end
    end
end

function onCastSpell(cid, var)
    if getPlayerSoul(cid) < SOUL_COST then
        doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Soul points to use Konoha Dai Senpuu.")
        doSendMagicEffect(getCreaturePosition(cid), CONST_ME_POFF)
        return false
    end

    local centerPosition = getCreaturePosition(cid)
    local minDamage, maxDamage = getDamage(cid)

    doPlayerAddSoul(cid, -SOUL_COST)
    playAreaEffects(centerPosition)

    return doAreaCombatHealth(
        cid,
        DAMAGE_TYPE,
        centerPosition,
        AREA,
        -minDamage,
        -maxDamage,
        CONST_ME_NONE
    )
end

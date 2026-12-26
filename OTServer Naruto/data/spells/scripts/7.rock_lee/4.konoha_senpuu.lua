local SOUL_COST = 20
local CENTER_EFFECT = 99
local DAMAGE_TYPE = COMBAT_PHYSICALDAMAGE
local EFFECT_99_OFFSET = {x = 1, y = 1, z = 0} -- Relative to the caster's position.

local AREA = createCombatArea({
    {1, 1, 1},
    {1, 3, 1},
    {1, 1, 1}
})

local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local fist = getPlayerSkillLevel(cid, SKILL_FIST)
    local minDamage = math.floor(level + (fist * 1.5) + 10)
    local maxDamage = math.floor((level * 1.5) + (fist * 2.5) + 20)
    return minDamage, maxDamage
end

function onCastSpell(cid, var)
    if getPlayerSoul(cid) < SOUL_COST then
        doPlayerSendCancel(cid, "You need at least " .. SOUL_COST .. " Soul points to use Konoha Senpuu.")
        doSendMagicEffect(getCreaturePosition(cid), CONST_ME_POFF)
        return false
    end

    local centerPosition = getCreaturePosition(cid)
    local effectPosition = {
        x = centerPosition.x + EFFECT_99_OFFSET.x,
        y = centerPosition.y + EFFECT_99_OFFSET.y,
        z = centerPosition.z + EFFECT_99_OFFSET.z
    }
    local minDamage, maxDamage = getDamage(cid)

    doPlayerAddSoul(cid, -SOUL_COST)
    doSendMagicEffect(effectPosition, CENTER_EFFECT)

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

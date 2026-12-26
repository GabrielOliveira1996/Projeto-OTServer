local TOKEN_STORAGE = STORAGE_TENTEN_TWIN_RISING_DRAGONS_EVOLUTION_TOKEN
local SCROLL_RISING_EFFECT = 83
local SHURIKEN_EFFECT = 65
local EXPLOSIVE_EFFECT = 67
local PROJECTILE_INTERVAL = 75
local PROJECTILE_COUNT = 60
local AREA_RADIUS = 2
local CROSS_OFFSETS = {
    {x = 0, y = 0},
    {x = -1, y = 0},
    {x = 1, y = 0},
    {x = 0, y = -1},
    {x = 0, y = 1}
}

local function nextToken(cid)
    local token = getPlayerStorageValue(cid, TOKEN_STORAGE)
    if token < 0 then token = 0 end
    token = token + 1
    setPlayerStorageValue(cid, TOKEN_STORAGE, token)
    return token
end

local function isEventActive(cid, token, casterName)
    return isPlayer(cid)
        and getCreatureName(cid) == casterName
        and getPlayerStorageValue(cid, TOKEN_STORAGE) == token
end

local function rainProjectile(cid, token, casterName, damage, projectileNumber)
    if not isEventActive(cid, token, casterName) then return end

    local center = getThingPos(cid)
    local randomCenter = {
        x = center.x + math.random(-AREA_RADIUS, AREA_RADIUS),
        y = center.y + math.random(-AREA_RADIUS, AREA_RADIUS),
        z = center.z
    }
    local crossRotation = math.random(0, 1)

    for i = 1, #CROSS_OFFSETS do
        local offset = CROSS_OFFSETS[i]
        if crossRotation == 1 then
            offset = {x = -offset.y, y = offset.x}
        end

        local impactPosition = {
            x = randomCenter.x + offset.x,
            y = randomCenter.y + offset.y,
            z = randomCenter.z
        }
        impactPosition.x = math.max(center.x - AREA_RADIUS, math.min(center.x + AREA_RADIUS, impactPosition.x))
        impactPosition.y = math.max(center.y - AREA_RADIUS, math.min(center.y + AREA_RADIUS, impactPosition.y))

        local isExplosive = math.random(1, 2) == 2
        local effect = isExplosive and EXPLOSIVE_EFFECT or SHURIKEN_EFFECT
        local damageType = isExplosive and COMBAT_KATON_DAMAGE or COMBAT_PHYSICALDAMAGE

        doSendMagicEffect(impactPosition, effect)

        local target = getTopCreature(impactPosition).uid
        if isCreature(target) and target ~= cid and not isNpc(target)
            and getCreatureMaster(target) ~= cid then
            doTargetCombatHealth(cid, target, damageType, -damage, -damage, CONST_ME_NONE)
        end
    end

    if projectileNumber < PROJECTILE_COUNT then
        addEvent(
            rainProjectile,
            PROJECTILE_INTERVAL,
            cid,
            token,
            casterName,
            damage,
            projectileNumber + 1
        )
    end
end

function onCastSpell(cid, var)
    local token = nextToken(cid)
    local casterName = getCreatureName(cid)
    local baseDamage = getPlayerLevel(cid) + getPlayerSkillLevel(cid, SKILL_DISTANCE)
    local damage = math.max(1, math.floor(baseDamage * 1.8))

    doSendMagicEffect(getThingPos(cid), SCROLL_RISING_EFFECT)
    addEvent(rainProjectile, PROJECTILE_INTERVAL, cid, token, casterName, damage, 1)
    return true
end

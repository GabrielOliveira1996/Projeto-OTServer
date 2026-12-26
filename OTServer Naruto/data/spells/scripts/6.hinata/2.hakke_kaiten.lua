local DURATION_SECONDS = 3
local PULSE_INTERVAL = 300
local PULSE_COUNT = 6
local EFFECT_KAITEN = 54
local BYAKUGAN_STORAGE = STORAGE_HINATA_BYAKUGAN_ACTIVE

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
setCombatParam(combat, COMBAT_PARAM_HITCOLOR, TEXTCOLOR_LIGHTBLUE)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, 1)
setCombatArea(combat, createCombatArea({
    {1, 1, 1},
    {1, 3, 1},
    {1, 1, 1}
}))

function onGetKaitenFormulaValues(cid, level, magLevel)
    local taijutsu = getPlayerSkillLevel(cid, SKILL_FIST)
    local ninjutsu = getPlayerMagLevel(cid)
    local baseDamage = level + taijutsu + ninjutsu
    local multiplier = 1
    if getPlayerStorageValue(cid, BYAKUGAN_STORAGE) > 0 then
        multiplier = multiplier + getHinataByakuganDamageBonus(cid)
    end

    local minDamage = math.max(1, math.floor(baseDamage * 0.5 * multiplier))
    local maxDamage = math.max(minDamage, math.floor(baseDamage * 0.75 * multiplier))
    return -minDamage, -maxDamage
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetKaitenFormulaValues")

local function canPushTo(target, position)
    local tileThing = getTileThingByPos({
        x = position.x,
        y = position.y,
        z = position.z,
        stackpos = 0
    })
    if not tileThing or tileThing.itemid == 0 then return false end

    local tileInfo = getTileInfo(position)
    if not tileInfo or tileInfo.protection then return false end
    return doTileQueryAdd(target, position) == RETURNVALUE_NOERROR
end

local function pushTargets(cid, center)
    for dx = -1, 1 do
        for dy = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                local position = {x = center.x + dx, y = center.y + dy, z = center.z}
                local target = getTopCreature(position).uid
                if isCreature(target) and target ~= cid and not isNpc(target) then
                    local targetPosition = getThingPos(target)
                    local targetInfo = getTileInfo(targetPosition)
                    if targetInfo and not targetInfo.protection then
                        local awayX = targetPosition.x > center.x and 1 or (targetPosition.x < center.x and -1 or 0)
                        local awayY = targetPosition.y > center.y and 1 or (targetPosition.y < center.y and -1 or 0)
                        local destinations = {
                            {x = targetPosition.x + awayX, y = targetPosition.y + awayY, z = targetPosition.z}
                        }

                        if awayX ~= 0 and awayY ~= 0 then
                            table.insert(destinations, {x = targetPosition.x + awayX, y = targetPosition.y, z = targetPosition.z})
                            table.insert(destinations, {x = targetPosition.x, y = targetPosition.y + awayY, z = targetPosition.z})
                        end

                        for _, destination in ipairs(destinations) do
                            if canPushTo(target, destination) then
                                doTeleportThing(target, destination, true)
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

local function isKaitenActive(cid, token)
    return isPlayer(cid)
        and getPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_TOKEN) == token
        and getPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_RESIST_UNTIL) > os.time()
end

local function executePulse(cid, token, pulse)
    if not isKaitenActive(cid, token) then return end

    local center = getThingPos(cid)
    local effectPosition = {x = center.x - -1, y = center.y - -1, z = center.z}
    doSendMagicEffect(effectPosition, EFFECT_KAITEN)
    doCombat(cid, combat, positionToVariant(center))
    if pulse == PULSE_COUNT then
        pushTargets(cid, center)
    end

    if pulse < PULSE_COUNT then
        addEvent(executePulse, PULSE_INTERVAL, cid, token, pulse + 1)
    end
end

function onCastSpell(cid, var)
    local casterInfo = getTileInfo(getThingPos(cid))
    if casterInfo and casterInfo.protection then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_NOTPOSSIBLE)
        return false
    end

    local token = getPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_TOKEN)
    if token < 0 then token = 0 end
    token = token + 1
    setPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_TOKEN, token)
    setPlayerStorageValue(cid, STORAGE_HINATA_KAITEN_RESIST_UNTIL, os.time() + DURATION_SECONDS)

    executePulse(cid, token, 1)
    return true
end

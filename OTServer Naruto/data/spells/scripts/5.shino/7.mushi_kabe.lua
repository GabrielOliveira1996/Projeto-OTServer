local duration = 5
local effect = 14

local slow = createConditionObject(CONDITION_PARALYZE)
setConditionParam(slow, CONDITION_PARAM_TICKS, 2000)
setConditionParam(slow, CONDITION_PARAM_SPEED, -400)
setConditionFormula(slow, -0.7, 0, -0.7, 0)

local function applyBarrierEffect(pos, casterId, manaDrain, minDamage, maxDamage)
    if not isCreature(casterId) then return end
    
    doSendMagicEffect(pos, effect)
    
    local spectators = getSpectators(pos, 0, 0, false)
    
    if spectators and #spectators > 0 then
        for _, victim in ipairs(spectators) do
            if isCreature(victim) then
                local victimPos = getThingPos(victim)
                if victimPos.x == pos.x and victimPos.y == pos.y and victimPos.z == pos.z then
                    if victim ~= casterId and getCreatureMaster(victim) ~= casterId then
                        doTargetCombatMana(0, victim, -manaDrain, -manaDrain, 2)
                        doAddCondition(victim, slow)
                        doTargetCombatHealth(casterId, victim, COMBAT_DEATHDAMAGE, -minDamage, -maxDamage, 0)
                    end
                end
            end
        end
    end
end

function onCastSpell(cid, var)
    local pPos = getThingPos(cid)
    local lookDir = getCreatureLookDirection(cid)
    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local manaDrain = (magicLevel * 3) + 50
    local minDamage = (level * 4.5) + (magicLevel * 4.5) + 80
    local maxDamage = (level * 7.0) + (magicLevel * 7.0) + 120
    local barrierTiles = {}

    if lookDir == NORTH or lookDir == SOUTH then
        for x = -2, 2 do
            for y = 1, 2 do
                local offset = (lookDir == NORTH) and -y or y
                table.insert(barrierTiles, {x = pPos.x + x, y = pPos.y + offset, z = pPos.z})
            end
        end
    else
        for y = -2, 2 do
            for x = 1, 2 do
                local offset = (lookDir == WEST) and -x or x
                table.insert(barrierTiles, {x = pPos.x + offset, y = pPos.y + y, z = pPos.z})
            end
        end
    end

    for i = 0, duration - 1 do
        addEvent(function()
            if isCreature(cid) then
                for _, pos in ipairs(barrierTiles) do
                    applyBarrierEffect(pos, cid, manaDrain, minDamage, maxDamage)
                end
            end
        end, i * 1000)
    end

    return true
end
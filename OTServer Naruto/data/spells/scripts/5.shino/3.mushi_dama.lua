local condition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(condition, CONDITION_PARAM_TICKS, 2000)
setConditionParam(condition, CONDITION_PARAM_SPEED, -100)

function onCastSpell(cid, var)
    local summons = getCreatureSummons(cid)
    local kikaichus = {}
    for _, summon in ipairs(summons or {}) do
        if isCreature(summon) then
            local isKikaichu = string.match(getCreatureName(summon):lower(), "^kikaichu%[%d+%]$")
            local transformedTier = getCreatureStorage(summon, STORAGE_SHINO_MUSHI_BUNSHIN_TIER)
            if isKikaichu or (transformedTier and transformedTier > 0) then
                table.insert(kikaichus, summon)
            end
        end
    end

    if #kikaichus == 0 then
        doPlayerSendCancel(cid, "You need at least one Kikaichu to use Mushi Dama.")
        return false
    end

    local level = getPlayerLevel(cid)
    local magicLevel = getPlayerMagLevel(cid)
    local min = (level * 3) + (magicLevel * 3)
    local max = (level * 4.5) + (magicLevel * 5)

    for _, summon in ipairs(kikaichus) do
        local position = getThingPos(summon)
        doSendMagicEffect(position, 14)

        local spectators = getSpectators(position, 1, 1, false)
        for _, target in ipairs(spectators or {}) do
            if isCreature(target) and target ~= cid and getCreatureMaster(target) ~= cid then
                doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE, -min, -max, 14)
                doAddCondition(target, condition)
            end
        end
    end

    return true
end
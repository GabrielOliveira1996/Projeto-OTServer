function onCastSpell(cid, var)
    local summons = getCreatureSummons(cid)
    local level = getPlayerLevel(cid)

    if level < 1 then
        doPlayerSendCancel(cid, "You need to be at least level 1 to summon a Kikaichu.")
        return false
    end

    local maxKikaichus = math.min(4, math.floor(level / 100) + 1)
    local kikaichus = {}
    for _, summon in ipairs(summons or {}) do
        if isCreature(summon) then
            local summonName = getCreatureName(summon):lower()
            local transformedTier = getCreatureStorage(summon, STORAGE_SHINO_MUSHI_BUNSHIN_TIER)
            if string.match(summonName, "^kikaichu%[%d+%]$") or (transformedTier and transformedTier > 0) then
                table.insert(kikaichus, summon)
            end
        end
    end

    local kikaichuCount = #kikaichus
    if kikaichuCount >= maxKikaichus then
        for _, summon in ipairs(kikaichus) do
            doSendMagicEffect(getThingPos(summon), 10)
            doRemoveCreature(summon)
        end
        return true
    end

    local summonAmount = maxKikaichus - kikaichuCount
    local monsterIndex = math.min(60, math.floor((level - 1) / 5) + 1)
    local monsterName = "Kikaichu[" .. monsterIndex .. "]"
    local totalManaCost = 0
    if monsterIndex > 2 then
        totalManaCost = math.floor((monsterIndex - 2) * 300 / 58 + 0.5)
    end

    if getPlayerMana(cid) < totalManaCost then
        doPlayerSendCancel(cid, "Not enough chakra.")
        return false
    end

    local playerSpeed = getCreatureSpeed(cid)
    local spawnPosition = getThingPos(cid)
    local createdSummons = {}
    for i = 1, summonAmount do
        local creature = doCreateMonster(monsterName, spawnPosition)
        if not creature then
            for _, createdCreature in ipairs(createdSummons) do
                doRemoveCreature(createdCreature)
            end
            doPlayerSendCancel(cid, "Unable to summon all Kikaichu here.")
            return false
        end

        doConvinceCreature(cid, creature)
        doChangeSpeed(creature, playerSpeed - getCreatureSpeed(creature))
        registerCreatureEvent(creature, "KikaichuSpeed")
        if monsterIndex >= 21 then
            registerCreatureEvent(creature, "summon1")
        end

        doSendMagicEffect(getThingPos(creature), 10)
        table.insert(createdSummons, creature)
    end

    doPlayerRemoveMana(cid, totalManaCost)
    return true
end
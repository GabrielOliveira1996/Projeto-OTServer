function onCastSpell(cid, var)
    local playerLevel = getPlayerLevel(cid)
    local playerName = getCreatureName(cid):lower()
    local summons = getCreatureSummons(cid)
    local getSkill = getPlayerSkillLevel(cid, 6)
    local voc = getPlayerVocation(cid)

    -- Block Kyuubi Chakra Mode (voc 9) from using this jutsu
    local fourthTailVocations = 9
    if voc == fourthTailVocations then
        doPlayerSendCancel(cid, "This form does not allow the use of this jutsu.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Bunshin no Jutsu while meditating.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    local LAST_BUNSHIN_LEVEL = 10

    local MaxSummon = 4
    if playerLevel >= 40 then
        MaxSummon = 4
    elseif playerLevel >= 30 then
        MaxSummon = 4
    elseif playerLevel >= 20 then
        MaxSummon = 4
    end

    local currentBunshinCount = 0
    if summons and #summons > 0 then
        for i = 1, #summons do
            local summon = summons[i]
            if getCreatureName(summon):lower() == playerName then
                currentBunshinCount = currentBunshinCount + 1
            end
        end
    end

    if currentBunshinCount >= MaxSummon then
        doPlayerSendCancel(cid, "Your current level allows only " .. MaxSummon .. " Bunshins.")
        doSendMagicEffect(getThingPos(cid), 2)
        return false
    end

    -- Chakra control requirement to summon Bunshins in Kyuubi forms
    local reqs = {[5] = 10, [6] = 15, [7] = 20, [8] = 20}
    if reqs[voc] and getSkill < reqs[voc] then
        doPlayerSendCancel(cid, "You cannot control your chakra to create Bunshins in this form.")
        doSendMagicEffect(getThingPos(cid), 73)
        return false
    end

    local bunshinNumber = math.floor(playerLevel / 10)
    if bunshinNumber < 1 then bunshinNumber = 1 end
    if bunshinNumber > LAST_BUNSHIN_LEVEL then bunshinNumber = LAST_BUNSHIN_LEVEL end

    local monsterToSummon = bunshinNumber .. "bunshin"

    -- Spawn position
    local playerpos = getPlayerPosition(cid)
    local spawnPos = getClosestFreeTile(cid, playerpos)

    if not spawnPos or (getTilePzInfo(spawnPos)) then
        doPlayerSendCancel(cid, "There is not enough room to summon a Bunshin.")
        doSendMagicEffect(playerpos, 2)
        return false
    end

    -- Clone creation
    local clone = createBunshin(monsterToSummon, spawnPos, cid)

    if isCreature(clone) then
        doConvinceCreature(cid, clone)
        doSendMagicEffect(spawnPos, 10)
        return true
    else
        doPlayerSendCancel(cid, "Failed to create Bunshin.")
        return false
    end
end
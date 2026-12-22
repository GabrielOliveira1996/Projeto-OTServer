KIBA_MARK_STORAGE = STORAGE_DYNAMIC_MARKING_END or 98108
KIBA_MARK_DAMAGE_MULTIPLIER = 1.25 -- +25% damage on marked targets

function getMarkedDamageMultiplier(target)
    if not target or not isCreature(target) then
        return 1.0
    end

    local expiresAt = -1
    if isPlayer(target) then
        expiresAt = getPlayerStorageValue(target, KIBA_MARK_STORAGE)
    else
        expiresAt = getCreatureStorage(target, KIBA_MARK_STORAGE)
    end

    if expiresAt and expiresAt >= os.time() then
        return KIBA_MARK_DAMAGE_MULTIPLIER
    end

    return 1.0
end
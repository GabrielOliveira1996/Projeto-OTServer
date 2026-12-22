function onThink(cid, interval)
    local master = getCreatureMaster(cid)
    if master == cid or not isCreature(master) then
        return true
    end

    local speedDifference = getCreatureSpeed(master) - getCreatureSpeed(cid)
    if speedDifference ~= 0 then
        doChangeSpeed(cid, speedDifference)
    end

    return true
end

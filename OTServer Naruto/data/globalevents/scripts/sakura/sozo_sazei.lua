local CONFIG = {
    storage = 305,
    heal = 500,
    mana_drain = 600,
    effect = 12,
    stop_effect = 2,
    min_mana_percent = 0.05
}

function onThink(interval)
    for _, cid in ipairs(getPlayersOnline()) do
        if isCreature(cid) and getPlayerStorageValue(cid, CONFIG.storage) == 1 then
            local currentMana = getCreatureMana(cid)
            local maxMana = getCreatureMaxMana(cid)
            local pos = getThingPos(cid)

            if currentMana < (maxMana * CONFIG.min_mana_percent) then
                setPlayerStorageValue(cid, CONFIG.storage, -1)
                doPlayerSendTextMessage(cid, MESSAGE_STATUS_WARNING, "Sozo Saisei deactivated due to low chakra.")
                doSendMagicEffect(pos, CONFIG.stop_effect)
            else
                -- Maximum 50% discount from chakra control
                local chakraControl = (SKILL_CONTROL ~= nil and getPlayerSkillLevel(cid, SKILL_CONTROL)) or 0
                local minManaAllowed = math.ceil(CONFIG.mana_drain / 2)
                local finalManaDrain = math.max(minManaAllowed, CONFIG.mana_drain - chakraControl)

                doPlayerRemoveMana(cid, finalManaDrain)
                doCreatureAddHealth(cid, CONFIG.heal)
                doSendMagicEffect(pos, CONFIG.effect)
            end
        end
    end
    return true
end
local config = {
    chance_quebrar = 25,
    efeito_tiro = CONST_ANI_BOLT,
    efeito_impacto = 0,
    cooldown = 1,
    storage_exhaust = STORAGE_COOLDOWN_WEAPON_DISTANCE,
    range = 5
}

function onUse(cid, item, fromPosition, itemEx, toPosition)
    local ring = getPlayerSlotItem(cid, CONST_SLOT_RING)
    local cooldown = config.cooldown
    if ring.itemid == 2166 or ring.itemid == 2203 then
        cooldown = 0.5
    end

    local ammoSlot = getPlayerSlotItem(cid, CONST_SLOT_AMMO)
    local isInsideAmmo = false

    if item.uid == ammoSlot.uid then
        isInsideAmmo = true
    elseif isContainer(ammoSlot.uid) then
        local size = getContainerSize(ammoSlot.uid)
        for i = 0, (size - 1) do
            local slotItem = getContainerItem(ammoSlot.uid, i)
            if slotItem.uid == item.uid then
                isInsideAmmo = true
                break
            end
        end
    end

    if not isInsideAmmo then
        doPlayerSendCancel(cid, "Este item deve estar no slot de municao ou em uma bolsa na municao.")
        return true
    end

    if exhaustion.check(cid, config.storage_exhaust) then
        doPlayerSendCancel(cid, "Aguarde " .. exhaustion.get(cid, config.storage_exhaust) .. " segundo(s) para usar o Tetsu no Toge novamente.")
        return true
    end

    local target = itemEx.uid
    if not isCreature(target) then
        target = getCreatureTarget(cid)
    end

    if not isCreature(target) or target == cid then
        doPlayerSendCancel(cid, "Voce precisa de um alvo selecionado.")
        return true
    end

    if getDistanceBetween(getThingPos(cid), getThingPos(target)) > config.range then
        doPlayerSendCancel(cid, "O alvo esta muito longe.")
        return true
    end

    local skill = getPlayerSkillLevel(cid, SKILL_DISTANCE)
    local level = getPlayerLevel(cid)
    local min = 50 + (skill * 2.8) + (level * 1.2)
    local max = 90 + (skill * 3.5) + (level * 1.8)
    doTargetCombatHealth(cid, target, COMBAT_PHYSICALDAMAGE, -min, -max, config.efeito_impacto)
    doSendDistanceShoot(getThingPos(cid), getThingPos(target), config.efeito_tiro)

    exhaustion.set(cid, config.storage_exhaust, cooldown)
    if math.random(1, 100) <= config.chance_quebrar then
        doRemoveItem(item.uid, 1)
    end

    return true
end

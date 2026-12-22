local damage_type = COMBAT_FUUTON_DAMAGE
local effect_impacto = 39
local effect_duplicado = 32
local custo_soul = 15
local BLOCKED_KYUUBI_VOC = 9

local area_centro = {
    {x = 0, y = 0}
}

local area_expandida = {
    {x = -1, y = -1}, {x = 0, y = -1}, {x = 1, y = -1},
    {x = -1, y = 0},  {x = 0, y = 0},  {x = 1, y = 0},
    {x = -1, y = 1},  {x = 0, y = 1},  {x = 1, y = 1}
}

local function getTaijutsuSkill(cid)
    if SKILL_TAIJUTSU ~= nil then
        return getPlayerSkillLevel(cid, SKILL_TAIJUTSU)
    end
    return getPlayerSkillLevel(cid, SKILL_FIST)
end

local function executeDamage(cid, area, dmgType, pos)
    if not isCreature(cid) then return false end

    local level = getPlayerLevel(cid)
    local maglevel = getPlayerMagLevel(cid)
    local taijutsu = getTaijutsuSkill(cid)

    local min = (level * 1.9) + (maglevel * 6.0) + (taijutsu * 2.2) + 95
    local max = (level * 2.8) + (maglevel * 8.8) + (taijutsu * 3.2) + 165

    for _, offset in ipairs(area) do
        local checkPos = {x = pos.x + offset.x, y = pos.y + offset.y, z = pos.z}
        local target = getTopCreature(checkPos).uid
        if isCreature(target) and target ~= cid then
            local master = getCreatureMaster(target)
            if master ~= cid then
                doTargetCombatHealth(cid, target, dmgType, -min, -max, effect_impacto)
            end
        end
    end
end

function onCastSpell(cid, var)
    local vocation = getPlayerVocation(cid)
    local sanin_mode_check = (vocation == NARUTO_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_VOCATION or vocation == NARUTO_KYUUBI_SANIN_KAGE_VOCATION)

    if STORAGE_PLAYER_MEDITATING and getPlayerStorageValue(cid, STORAGE_PLAYER_MEDITATING) == 1 then
        doPlayerSendCancel(cid, "You are focused and cannot use Senpo Oodama Rasengan while meditating.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    if vocation == BLOCKED_KYUUBI_VOC then
        doPlayerSendCancel(cid, "This form does not allow the use of this jutsu.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    if sanin_mode_check and getPlayerSoul(cid) < custo_soul then
        doPlayerSendCancel(cid, "You need at least " .. custo_soul .. " Nature Chakra to use this technique.")
        doSendMagicEffect(getCreaturePosition(cid), 2)
        return false
    end

    if sanin_mode_check then
        doPlayerAddSoul(cid, -custo_soul)
        doSendMagicEffect(getCreaturePosition(cid), 13)
    end

    local p = getCreaturePosition(cid)
    local look = getCreatureLookDirection(cid)
    local pos_dano = {x = p.x, y = p.y, z = p.z}

    if look == 0 then pos_dano.y = p.y - 1
    elseif look == 1 then pos_dano.x = p.x + 1
    elseif look == 2 then pos_dano.y = p.y + 1
    elseif look == 3 then pos_dano.x = p.x - 1
    end

    local pos_anim1 = {x = p.x, y = p.y, z = p.z}
    local pos_anim2 = {x = p.x, y = p.y, z = p.z}

    if look == 0 then
        pos_anim1.y = p.y
        pos_anim1.x = p.x + 2
        pos_anim2.y = p.y
        pos_anim2.x = p.x
    elseif look == 1 then
        pos_anim1.x = p.x + 2
        pos_anim1.y = p.y
        pos_anim2.x = p.x + 2
        pos_anim2.y = p.y + 2
    elseif look == 2 then
        pos_anim1.y = p.y + 2
        pos_anim1.x = p.x
        pos_anim2.y = p.y + 2
        pos_anim2.x = p.x + 2
    elseif look == 3 then
        pos_anim1.x = p.x
        pos_anim1.y = p.y
        pos_anim2.x = p.x
        pos_anim2.y = p.y + 2
    end

    doSendMagicEffect(pos_anim1, effect_duplicado)
    doSendMagicEffect(pos_anim2, effect_duplicado)

    executeDamage(cid, area_centro, damage_type, pos_dano)
    addEvent(executeDamage, 600, cid, area_centro, damage_type, pos_dano)
    addEvent(executeDamage, 1200, cid, area_centro, damage_type, pos_dano)
    addEvent(executeDamage, 1800, cid, area_expandida, damage_type, pos_dano)
    addEvent(executeDamage, 2200, cid, area_expandida, damage_type, pos_dano)
    addEvent(executeDamage, 2600, cid, area_expandida, damage_type, pos_dano)

    return true
end
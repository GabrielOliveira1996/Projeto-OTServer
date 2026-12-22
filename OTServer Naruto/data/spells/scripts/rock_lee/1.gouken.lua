
local EFFECT_DASH = 72       -- efeito visual
local COMBAT_TYPE = COMBAT_PHYSICALDAMAGE -- tipo de dano

local OFFSET_X = 1  -- valores positivos movem para a direita, negativos para a esquerda
local OFFSET_Y = 1  -- valores positivos movem para baixo, negativos para cima


local function getDamage(cid)
    local level = getPlayerLevel(cid)
    local fist = getPlayerSkillLevel(cid, SKILL_FIST)
    local minDamage = (level * 1.0) + (fist * 1.5) + 5
    local maxDamage = (level * 1.5) + (fist * 2.5) + 20
    return -minDamage, -maxDamage
end

local area_Horizontal = {
    {1, 1, 1}
}

local area_Vertical = {
    {1},
    {1},
    {1}
}

function onCastSpell(cid, var)
    local energy = 10 
    if getPlayerSoul(cid) < energy then
        doPlayerSendCancel(cid, "Você precisa de " .. energy .. " pontos de energia necessários.")
        return false
    end

    doPlayerAddSoul(cid, -energy) 
    
    local playerPos = getCreaturePosition(cid)
    local direction = getCreatureLookDirection(cid)
    
    local centerPos = getPosByDir(playerPos, direction, 1)
    
    local effectPos = {
        x = centerPos.x + OFFSET_X, 
        y = centerPos.y + OFFSET_Y, 
        z = centerPos.z
    }
    
    doSendMagicEffect(effectPos, EFFECT_DASH)
    
    local selectedArea = area_Horizontal
    if direction == NORTH or direction == SOUTH then
        selectedArea = area_Horizontal
    else
        selectedArea = area_Vertical
    end

    for y_offset, row in ipairs(selectedArea) do
        for x_offset, value in ipairs(row) do
            if value == 1 then
                local checkPos = {x = centerPos.x, y = centerPos.y, z = centerPos.z}
                
                if direction == NORTH or direction == SOUTH then
                    checkPos.x = checkPos.x + (x_offset - 2)
                else
                    checkPos.y = checkPos.y + (y_offset - 2)
                end
                
                local tile = getTileThingByPos(checkPos)
                if tile.uid > 0 then
                    local target = getTopCreature(checkPos).uid
                    if isCreature(target) and target ~= cid then
                        local minDmg, maxDmg = getDamage(cid)
                        doTargetCombatHealth(cid, target, COMBAT_TYPE, minDmg, maxDmg, CONST_ME_NONE)
                    end
                end
            end
        end
    end
    
    return true
end
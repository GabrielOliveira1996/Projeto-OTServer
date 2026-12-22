local HEAL_RADIUS = 7

local combat = createCombatObject()
setCombatParam(combat, COMBAT_PARAM_TYPE, COMBAT_HEALING)
setCombatParam(combat, COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
setCombatParam(combat, COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(cid, level, maglevel)
    local min = (level * 2.0) + (maglevel * 3.5)
    local max = (level * 2.5) + (maglevel * 5.5)
    return min, max
end

setCombatCallback(combat, CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

function onCastSpell(cid, var)
    if not isCreature(cid) then return false end

    local center = getThingPos(cid)
    local party = getPlayerParty(cid)

    if not party then
        return doCombat(cid, combat, positionToVariant(center))
    end

    local members = getPartyMembers(party)
    local affected = false
    local casterHealed = false

    if members and #members > 0 then
        for _, member in ipairs(members) do
            if isCreature(member) then
                if member == cid then
                    casterHealed = true
                end

                local memberPos = getThingPos(member)
                if memberPos.z == center.z and getDistanceBetween(center, memberPos) <= HEAL_RADIUS then
                    doCombat(cid, combat, numberToVariant(member))
                    doSendMagicEffect(memberPos, CONST_ME_MAGIC_BLUE)
                    affected = true
                end
            end
        end
    end

    if not casterHealed then
        doCombat(cid, combat, positionToVariant(center))
        affected = true
    end

    return affected
end
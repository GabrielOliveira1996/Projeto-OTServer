local applyingBonus = {}

function onStatsChange(cid, attacker, type, combat, value)
	if applyingBonus[cid] then
		return true
	end

	if type ~= STATSCHANGE_HEALTHLOSS or not isCreature(cid) or not isCreature(attacker) then
		return true
	end

	local markEnd = getCreatureStorage(cid, STORAGE_SHINO_SHINKON_MARK_UNTIL)
	if markEnd <= os.time() then
		return true
	end

	local markOwner = getCreatureStorage(cid, STORAGE_SHINO_SHINKON_MARK_OWNER)
	local ownerToken = getCreatureStorage(cid, STORAGE_SHINO_SHINKON_MARK_OWNER_TOKEN)
	if not isPlayer(markOwner)
		or getPlayerStorageValue(markOwner, STORAGE_SHINO_SHINKON_OWNER_TOKEN) ~= ownerToken then
		return true
	end

	local attackerName = getCreatureName(attacker):lower()
	if not attackerName:find("kikaichu") or getCreatureMaster(attacker) ~= markOwner then
		return true
	end

	local bonusValue = math.floor(value * 2)
	applyingBonus[cid] = true
	doTargetCombatHealth(attacker, cid, combat, -bonusValue, -bonusValue, CONST_ME_NONE)
	applyingBonus[cid] = nil
	return false
end
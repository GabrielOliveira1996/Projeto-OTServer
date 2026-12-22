local MARK_DURATION = 10
local MARK_EFFECT = 14 -- efeito da marca/pulso

local function clearMark(targetId, endTime)
	if not isCreature(targetId) then
		return
	end
	if endTime and getCreatureStorage(targetId, STORAGE_SHINO_SHINKON_MARK_UNTIL) ~= endTime then
		return
	end

	doCreatureSetStorage(targetId, STORAGE_SHINO_SHINKON_MARK_UNTIL, -1)
	doCreatureSetStorage(targetId, STORAGE_SHINO_SHINKON_MARK_OWNER, -1)
	doCreatureSetStorage(targetId, STORAGE_SHINO_SHINKON_MARK_OWNER_TOKEN, -1)
	unregisterCreatureEvent(targetId, "ShinoKikaichuMarkDamage")
end

local function pulseMark(targetId, endTime, ownerId, ownerToken)
	if not isCreature(targetId) then
		return
	end
	if getCreatureStorage(targetId, STORAGE_SHINO_SHINKON_MARK_UNTIL) ~= endTime
		or getCreatureStorage(targetId, STORAGE_SHINO_SHINKON_MARK_OWNER) ~= ownerId
		or getCreatureStorage(targetId, STORAGE_SHINO_SHINKON_MARK_OWNER_TOKEN) ~= ownerToken then
		return
	end
	if not isPlayer(ownerId)
		or getPlayerStorageValue(ownerId, STORAGE_SHINO_SHINKON_OWNER_TOKEN) ~= ownerToken then
		clearMark(targetId, endTime)
		return
	end
	if os.time() >= endTime then
		clearMark(targetId, endTime)
		return
	end

	doSendMagicEffect(getCreaturePosition(targetId), 14)
	addEvent(pulseMark, 1000, targetId, endTime, ownerId, ownerToken)
end

local function isShinoKikaichu(summon)
	if not isMonster(summon) then
		return false
	end
	local name = getCreatureName(summon):lower()
	return name:find("kikaichu") ~= nil
end

function onCastSpell(cid, var)
	local target = variantToNumber(var)
	if not isCreature(target) or target == cid then
		doPlayerSendCancel(cid, "Select a valid target.")
		return false
	end

	local endTime = os.time() + MARK_DURATION
	local ownerToken = getPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_OWNER_TOKEN)
	if ownerToken < 0 then
		ownerToken = 0
		setPlayerStorageValue(cid, STORAGE_SHINO_SHINKON_OWNER_TOKEN, ownerToken)
	end

	registerCreatureEvent(target, "ShinoKikaichuMarkDamage")
	doCreatureSetStorage(target, STORAGE_SHINO_SHINKON_MARK_UNTIL, endTime)
	doCreatureSetStorage(target, STORAGE_SHINO_SHINKON_MARK_OWNER, cid)
	doCreatureSetStorage(target, STORAGE_SHINO_SHINKON_MARK_OWNER_TOKEN, ownerToken)

	local targetPos = getCreaturePosition(target)
	doSendMagicEffect(targetPos, MARK_EFFECT)
	doSendAnimatedText(targetPos, "MARKED!", COLOR_PURPLE)

	-- Inicia o pulso visual da marca
	addEvent(pulseMark, 1000, target, endTime, cid, ownerToken)

	-- Ataque coordenado de todos os Kikaichus ativos
	local summons = getCreatureSummons(cid)
	local level = getPlayerLevel(cid)
	local ml = getPlayerMagLevel(cid)

	local baseMin = (level * 0.9) + (ml * 1.4) + 30
	local baseMax = (level * 1.2) + (ml * 1.9) + 50

	local hitCount = 0
	for _, summon in ipairs(summons) do
		if isCreature(summon) and isShinoKikaichu(summon) then
			hitCount = hitCount + 1
			local sPos = getCreaturePosition(summon)
			local bonusMult = 1 + ((hitCount - 1) * 0.15) -- cada Kikaichu extra bate +15%

			doTargetCombatHealth(
				summon,
				target,
				COMBAT_DEATHDAMAGE,
				-(baseMin * bonusMult),
				-(baseMax * bonusMult),
				MARK_EFFECT
			)
		end
	end

	return true
end
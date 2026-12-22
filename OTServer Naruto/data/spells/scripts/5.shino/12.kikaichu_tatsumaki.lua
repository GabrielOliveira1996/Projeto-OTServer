local TORNADO_EFFECT = 14
local HIT_EFFECT = 38

local slowCondition = createConditionObject(CONDITION_PARALYZE)
setConditionParam(slowCondition, CONDITION_PARAM_TICKS, 2000)
setConditionFormula(slowCondition, -0.35, 0, -0.35, 0)

-- Raio de cada quadrado concêntrico: 1 = 3x3, 2 = 5x5, 3 = 7x7
local RING_RADII = {1, 2, 3}

-- Aceleração progressiva entre os passos (em ms)
local START_DELAY_STEP = 125
local MIN_DELAY_STEP = 22
local ACCEL_DECREASE = 6

-- Quantidade de ticks extras de borda/splash ao redor do tile principal
local HIT_SPLASH_RADIUS = 1

-- Gera os tiles da borda de um quadrado de raio r em sentido horário,
-- começando pelo ponto cardeal correspondente à direção do Shino.
local function buildSquareRing(radius, dir)
	local perimeter = {}

	-- Topo: (-r, -r) -> (r, -r)
	for x = -radius, radius do
		table.insert(perimeter, {x = x, y = -radius})
	end
	-- Direita: (r, -r+1) -> (r, r)
	for y = -radius + 1, radius do
		table.insert(perimeter, {x = radius, y = y})
	end
	-- Base: (r-1, r) -> (-r, r)
	for x = radius - 1, -radius, -1 do
		table.insert(perimeter, {x = x, y = radius})
	end
	-- Esquerda: (-r, r-1) -> (-r, -r+1)
	for y = radius - 1, -radius + 1, -1 do
		table.insert(perimeter, {x = -radius, y = y})
	end

	-- Encontra o índice inicial na frente do Shino
	local targetOffset = {x = 0, y = -radius}
	if dir == EAST then
		targetOffset = {x = radius, y = 0}
	elseif dir == SOUTH then
		targetOffset = {x = 0, y = radius}
	elseif dir == WEST then
		targetOffset = {x = -radius, y = 0}
	end

	local startIdx = 1
	for i, pt in ipairs(perimeter) do
		if pt.x == targetOffset.x and pt.y == targetOffset.y then
			startIdx = i
			break
		end
	end

	-- Reordena mantendo TODOS os tiles (inclusive os 4 cantos) sem repetir nem omitir
	local ordered = {}
	local total = #perimeter
	for i = 0, total - 1 do
		local idx = ((startIdx - 1 + i) % total) + 1
		table.insert(ordered, perimeter[idx])
	end

	return ordered
end

local function isEnemyTarget(cid, target)
	if not isCreature(target) or target == cid then
		return false
	end
	if isMonster(target) then
		local master = getCreatureMaster(target)
		if master and master == cid then
			return false
		end
	end
	return true
end

local function getTornadoDamage(cid, isTwinEcho)
	local level = getPlayerLevel(cid)
	local ml = getPlayerMagLevel(cid)
	local mult = isTwinEcho and 0.72 or 1.0
	local min = ((level * 1.1) + (ml * 1.8) + 30) * mult
	local max = ((level * 1.5) + (ml * 2.4) + 50) * mult
	return -min, -max
end

-- Varre criaturas no tile (incluindo stackpos mais altos) para evitar miss em mobs empilhados
local function getCreaturesAtTile(pos)
	local found = {}
	local seen = {}

	for stack = 253, 255 do
		local thing = getThingFromPos({x = pos.x, y = pos.y, z = pos.z, stackpos = stack})
		if thing and thing.uid and thing.uid ~= 0 and isCreature(thing.uid) and not seen[thing.uid] then
			seen[thing.uid] = true
			table.insert(found, thing.uid)
		end
	end

	return found
end

local function strikeTile(cid, pos, isTwinEcho, hitSet)
	if not isCreature(cid) then
		return
	end

	doSendMagicEffect(pos, TORNADO_EFFECT)

	local creatures = getCreaturesAtTile(pos)
	for _, target in ipairs(creatures) do
		if isEnemyTarget(cid, target) then
			local key = tostring(target) .. (isTwinEcho and "_b" or "_a")
			if not hitSet[key] then
				hitSet[key] = true
				local min, max = getTornadoDamage(cid, isTwinEcho)
				doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE, min, max, HIT_EFFECT)
				doAddCondition(target, slowCondition)
			end
		end
	end

	-- Pequena borda de impacto para pegar alvos que tangenciam o quadrado em movimento
	if HIT_SPLASH_RADIUS > 0 then
		for dx = -HIT_SPLASH_RADIUS, HIT_SPLASH_RADIUS do
			for dy = -HIT_SPLASH_RADIUS, HIT_SPLASH_RADIUS do
				if math.abs(dx) + math.abs(dy) == 1 then
					local splashPos = {x = pos.x + dx, y = pos.y + dy, z = pos.z}
					for _, target in ipairs(getCreaturesAtTile(splashPos)) do
						if isEnemyTarget(cid, target) then
							local key = tostring(target) .. (isTwinEcho and "_b" or "_a")
							if not hitSet[key] then
								hitSet[key] = true
								local min, max = getTornadoDamage(cid, isTwinEcho)
								doTargetCombatHealth(cid, target, COMBAT_DEATHDAMAGE, min, max * 0.65, HIT_EFFECT)
								doAddCondition(target, slowCondition)
							end
						end
					end
				end
			end
		end
	end
end

function onCastSpell(cid, var)
	local dir = getCreatureLookDirection(cid)

	local currentTime = 0
	local stepInterval = START_DELAY_STEP

	for _, radius in ipairs(RING_RADII) do
		local ring = buildSquareRing(radius, dir)
		local total = #ring
		local halfOffset = math.floor(total / 2)
		local ringHitSet = {} -- evita duplicar o mesmo esquema no mesmo alvo dentro do anel

		for i = 1, total do
			local offsetA = ring[i]
			local idxB = ((i - 1 + halfOffset) % total) + 1
			local offsetB = ring[idxB]

			addEvent(function()
				if not isCreature(cid) then
					return
				end
				local basePos = getCreaturePosition(cid)

				-- Esquema 1: frente/giro principal
				strikeTile(cid, {
					x = basePos.x + offsetA.x,
					y = basePos.y + offsetA.y,
					z = basePos.z
				}, false, ringHitSet)

				-- Esquema 2: gêmeo oposto (180°) expandindo junto no mesmo anel
				strikeTile(cid, {
					x = basePos.x + offsetB.x,
					y = basePos.y + offsetB.y,
					z = basePos.z
				}, true, ringHitSet)
			end, currentTime)

			currentTime = currentTime + stepInterval
			stepInterval = math.max(MIN_DELAY_STEP, stepInterval - ACCEL_DECREASE)
		end
	end

	return true
end
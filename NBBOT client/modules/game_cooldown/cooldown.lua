local ProgressCallback = {
  update = 1,
  finish = 2
}

cooldownWindow = nil
cooldownButton = nil
contentsPanel = nil
cooldownPanel = nil
lastPlayer = nil

cooldown = {}
cooldowns = {}
groupCooldown = {}

local SPELL_COOLDOWN_OPCODE = 101

local function showSpellCooldown(spellId, duration)
  if modules.game_actionbar and modules.game_actionbar.onSpellCooldown then
    modules.game_actionbar.onSpellCooldown(spellId, duration, true)
  end
  onSpellCooldown(spellId, duration)
end

local function showGroupCooldown(groupId, duration)
  if modules.game_actionbar and modules.game_actionbar.onSpellGroupCooldown then
    modules.game_actionbar.onSpellGroupCooldown(groupId, duration)
  end
  onSpellGroupCooldown(groupId, duration)
end

local function clearCooldownWindowStatus(kind, id)
  id = tonumber(id)
  if not id then return end

  if kind == 'G' then
    groupCooldown[id] = false
    local groupName = SpellGroups[id]
    local progressRect = groupName and contentsPanel
        and contentsPanel:getChildById('progressRect' .. groupName)
    if progressRect then
      turnOffCooldown(progressRect)
      progressRect:setPercent(100)
    end
  elseif kind == 'S' then
    cooldown[id] = false
    for progressRect in pairs(cooldowns) do
      if tonumber(progressRect:getId()) == id then
        removeCooldown(progressRect)
      end
    end
  end
end

local function onServerSpellCooldown(protocol, opcode, buffer)
  local legacyName, legacyDuration = buffer:match("^([^|]+)|(%d+)$")
  if legacyName then
    local spellList = modules.game_actionbar and modules.game_actionbar.getPlayerSpellList
        and modules.game_actionbar.getPlayerSpellList()
    if spellList then
      for spellId, spell in pairs(spellList) do
        if spell.name and spell.name:lower() == legacyName:lower() then
          showSpellCooldown(spellId, tonumber(legacyDuration))
          return
        end
      end
    end
    return
  end

  local statusKind, statusId, remaining =
      buffer:match("^R|([GS])|(%d+)|(%d+)$")
  if statusKind then
    statusId = tonumber(statusId)
    remaining = tonumber(remaining)
    if not statusId or not remaining then return end

    if modules.game_actionbar and modules.game_actionbar.onCooldownStatus then
      modules.game_actionbar.onCooldownStatus(statusKind, statusId, remaining)
    end

    if remaining > 0 then
      if statusKind == 'G' then
        onSpellGroupCooldown(statusId, remaining)
      else
        onSpellCooldown(statusId, remaining)
      end
    else
      clearCooldownWindowStatus(statusKind, statusId)
    end
    return
  end

  local kind, payload = buffer:match("^([MSG])|(.+)$")
  if not kind or not payload then return end

  if kind == "M" then
    if modules.game_actionbar and modules.game_actionbar.setSpellCooldownGroup then
      for entry in payload:gmatch("[^,]+") do
        local spellId, groupId, soulCost, tooltipSoulCost, soulTooltipCondition =
            entry:match("^(%d+):(%d+):(%d+):(%d+):(%d+)$")
        if not spellId then
          spellId, groupId, soulCost, tooltipSoulCost =
              entry:match("^(%d+):(%d+):(%d+):(%d+)$")
        end
        if not spellId then
          spellId, groupId, soulCost = entry:match("^(%d+):(%d+):(%d+)$")
        end
        if not spellId then
          spellId, groupId = entry:match("^(%d+):(%d+)$")
        end
        if spellId and groupId then
          modules.game_actionbar.setSpellCooldownGroup(
            tonumber(spellId), tonumber(groupId),
            tonumber(tooltipSoulCost) or tonumber(soulCost),
            tonumber(soulTooltipCondition) or 0)
        end
      end
    end
    return
  end

  local id, duration = payload:match("^(%d+)|(%d+)$")
  id = tonumber(id)
  duration = tonumber(duration)
  if not id or not duration or duration <= 0 then return end

  if kind == "S" then
    showSpellCooldown(id, duration)
  elseif kind == "G" then
    showGroupCooldown(id, duration)
  end
end

function init()
  connect(g_game, { onGameStart = online,
                    onSpellGroupCooldown = onSpellGroupCooldown,
                    onSpellCooldown = onSpellCooldown })
  ProtocolGame.registerExtendedOpcode(SPELL_COOLDOWN_OPCODE, onServerSpellCooldown)
  modules.game_cooldown.onSpellCooldown = onSpellCooldown
  modules.game_cooldown.onSpellGroupCooldown = onSpellGroupCooldown

  cooldownButton = modules.client_topmenu.addRightGameToggleButton('cooldownButton', 
    tr('Cooldowns'), '/images/topbuttons/cooldowns', toggle, false, 5)
  cooldownButton:setOn(true)
  cooldownButton:hide()

  cooldownWindow = g_ui.loadUI('cooldown', modules.game_interface.getRightPanel())
  cooldownWindow:disableResize()
  cooldownWindow:setup()

  contentsPanel = cooldownWindow:getChildById('contentsPanel')
  cooldownPanel = contentsPanel:getChildById('cooldownPanel')

  -- preload cooldown images
  for k,v in pairs(SpelllistSettings) do
    g_textures.preload(v.iconFile)
  end

  if g_game.isOnline() then
    online()
  end
end

function onAction(text)
  if not text or #text == 0 then return end
  local words = text:trim():lower() -- Limpa e coloca em minúsculo para comparar
  
  -- Puxa a lista customizada do outro módulo
  local customSpells = modules.game_actionbar and modules.game_actionbar.customSpells
  
  if customSpells then
    for name, spell in pairs(customSpells) do
      -- Compara se o que você digitou na Hotkey é igual ao "words" da magia
      if spell.words:lower() == words then
        -- No seu caso, o iconId é o 'id' e a duração é o 'exhaustion'
        local iconId = spell.id
        local duration = spell.exhaustion
        
        if iconId and duration then
          print("COOLDOWN CUSTOM: Iniciando para " .. name .. " (" .. duration .. "ms)")
          onSpellCooldown(iconId, duration)
          return -- Encontrou, pode parar de procurar
        end
      end
    end
  end

  print("COOLDOWN ERRO: A palavra '" .. words .. "' nao foi encontrada na lista customSpells.")
end

function terminate()
  disconnect(g_game, { onGameStart = online,
                       onSpellGroupCooldown = onSpellGroupCooldown,
                       onSpellCooldown = onSpellCooldown })
  ProtocolGame.unregisterExtendedOpcode(SPELL_COOLDOWN_OPCODE)
                       
  for key, val in pairs(cooldowns) do
    removeCooldown(key)
  end
  cooldowns = {}

  cooldownWindow:destroy()
  cooldownButton:destroy()
end

function loadIcon(iconId)
  local customSpells = modules.game_actionbar and modules.game_actionbar.getPlayerSpellList
      and modules.game_actionbar.getPlayerSpellList()
  local customSpell = customSpells and (customSpells[iconId] or customSpells[tostring(iconId)])
  local spell, profile, spellName
  local customIconPath, clientIconId

  if customSpell then
    customIconPath = Spells.getJutsuIconPath(customSpell.icon)
    if not customIconPath then return end
    spellName = customSpell.name
  else
    spell, profile, spellName = Spells.getSpellByIcon(iconId)
    if not spellName or not profile then return end

    clientIconId = Spells.getClientId(spellName)
    if not clientIconId then return end
  end

  local icon = cooldownPanel:getChildById(iconId)
  if not icon then
    icon = g_ui.createWidget('SpellIcon')
    icon:setId(iconId)
  end

  if customSpell then
    icon:setImageSource(customIconPath)
    icon:setImageClip(torect('0 0 32 32'))
    icon.spellName = spellName
  else
    local spellSettings = SpelllistSettings[profile]
    icon:setImageSource(spellSettings.iconFile)
    icon:setImageClip(Spells.getImageClip(clientIconId, profile))
    icon.spellName = spellName
  end
  return icon
end

function onMiniWindowClose()
  cooldownButton:setOn(false)
end

function toggle()
  if cooldownButton:isOn() then
    cooldownWindow:close()
    cooldownButton:setOn(false)
  else
    cooldownWindow:open()
    cooldownButton:setOn(true)
  end
end

function online()
  if g_game.getFeature(GameSpellList) then
    cooldownButton:show()
  else
    cooldownButton:hide()
    cooldownWindow:close()
  end

  if not lastPlayer or lastPlayer ~= g_game.getCharacterName() then
    refresh()
    lastPlayer = g_game.getCharacterName()
  end
end

function refresh()
  cooldownPanel:destroyChildren()
end

function removeCooldown(progressRect)
  removeEvent(progressRect.event)
  if progressRect.icon then
    progressRect.icon:destroy()
    progressRect.icon = nil
  end
  cooldowns[progressRect] = nil
  progressRect = nil
end

function turnOffCooldown(progressRect)
  removeEvent(progressRect.event)
  if progressRect.icon then
    progressRect.icon:setOn(false)
    progressRect.icon = nil
  end

  -- create particles
  --[[local particle = g_ui.createWidget('GroupCooldownParticles', progressRect)
  particle:fill('parent')
  scheduleEvent(function() particle:destroy() end, 1000) -- hack until onEffectEnd]]

  cooldowns[progressRect] = nil
  progressRect = nil
end

function initCooldown(progressRect, updateCallback, finishCallback)
  progressRect:setPercent(0)

  progressRect.callback = {}
  progressRect.callback[ProgressCallback.update] = updateCallback
  progressRect.callback[ProgressCallback.finish] = finishCallback

  updateCallback()
end

function updateCooldown(progressRect, duration)
  progressRect:setPercent(progressRect:getPercent() + 10000/duration)

  if progressRect:getPercent() < 100 then
    removeEvent(progressRect.event)

    progressRect.event = scheduleEvent(function() 
      if not progressRect.callback then return end
      progressRect.callback[ProgressCallback.update]() 
    end, 100)
  else
    progressRect.callback[ProgressCallback.finish]()
  end
end

function isGroupCooldownIconActive(groupId)
  return groupCooldown[groupId]
end

function isCooldownIconActive(iconId)
  return cooldown[iconId]
end

function onSpellCooldown(iconId, duration)
  local icon = loadIcon(iconId)
  if not icon then
    return
  end
  icon:setParent(cooldownPanel)

  local progressRect = icon:getChildById(iconId)
  if not progressRect then
    progressRect = g_ui.createWidget('SpellProgressRect', icon)
    progressRect:setId(iconId)
    progressRect.icon = icon
    progressRect:fill('parent')
  else
    progressRect:setPercent(0)
  end
  local spell, profile, spellName = Spells.getSpellByIcon(iconId)
  progressRect:setTooltip(icon.spellName or spellName or '')

  local updateFunc = function()
    updateCooldown(progressRect, duration)
  end
  local finishFunc = function()
    removeCooldown(progressRect)
    cooldown[iconId] = false
  end
  initCooldown(progressRect, updateFunc, finishFunc)
  cooldown[iconId] = true
  cooldowns[progressRect] = true
end

function onSpellGroupCooldown(groupId, duration)
  if not SpellGroups[groupId] then return end

  local icon = contentsPanel:getChildById('groupIcon' .. SpellGroups[groupId])
  local progressRect = contentsPanel:getChildById('progressRect' .. SpellGroups[groupId])
  if icon then
    icon:setOn(true)
    removeEvent(icon.event)
  end

  progressRect.icon = icon
  if progressRect then
    removeEvent(progressRect.event)
    local updateFunc = function()
      updateCooldown(progressRect, duration)
    end
    local finishFunc = function()
      turnOffCooldown(progressRect)
      groupCooldown[groupId] = false
    end
    initCooldown(progressRect, updateFunc, finishFunc)
    groupCooldown[groupId] = true
  end
end

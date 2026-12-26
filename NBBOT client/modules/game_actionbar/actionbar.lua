local actionBars = {}
local settings = {}
local settingsFile = ""
local settingsProfile = nil
local cachedSettings = nil
local window = nil
local mouseGrabberWidget = nil
local lastExecution = 0

local function ensureSettingsFile()
  local profiles = modules.client_profiles
  if profiles and profiles.getSettingsFilePath then
    settingsFile = profiles.getSettingsFilePath("actionbar_v2.json")
  end
  return settingsFile
end

local function normalizeIndexedMap(value)
  local normalized = {}
  if type(value) ~= "table" then return normalized end

  for key, entry in pairs(value) do
    if type(key) == "number" or type(key) == "string" then
      normalized[tostring(key)] = entry
    end
  end
  return normalized
end

local TYPE = {
  BLANK = 0,
  TEXT = 1,
  SPELL = 2,
  ITEM = 3
}

local ACTION = {
  BLANK = 0,
  EQUIP = 1,
  USE = 2,
  USE_SELF = 3,
  USE_TARGET = 4,
  USE_CROSS = 5
}

local cooldownGroupNames = {
  [1] = 'Attack',
  [2] = 'Healing',
  [3] = 'Support',
  [4] = 'Special'
}

local cooldownGroupDescriptions = {
  [1] = 'Shared cooldown for attack spells',
  [2] = 'Shared cooldown for healing spells',
  [3] = 'Shared cooldown for support spells',
  [4] = 'Shared cooldown for special spells'
}

local function getFocusedWidget()
  local focusedWidget = rootWidget and rootWidget:getFocusedChild()
  while focusedWidget and focusedWidget:getFocusedChild() do
    focusedWidget = focusedWidget:getFocusedChild()
  end
  return focusedWidget
end

local function restoreFocus(focusedWidget)
  if not focusedWidget and gameMapPanel and not gameMapPanel:isDestroyed() and gameMapPanel:isVisible() then
    focusedWidget = gameMapPanel
  end

  local focusPath = {}
  while focusedWidget and focusedWidget ~= rootWidget do
    table.insert(focusPath, focusedWidget)
    focusedWidget = focusedWidget:getParent()
  end

  -- UIWidget:focus() only focuses its direct parent, so restore from the root down.
  for i = #focusPath, 1, -1 do
    local widget = focusPath[i]
    if not widget:isDestroyed() and widget:isVisible() and widget:isFocusable() then
      widget:focus()
    end
  end
end

local playerSpells = G.actionbarPlayerSpells or {}
G.actionbarPlayerSpells = nil
local spellUpdateEvent = nil
local spellCooldownEnds = {}
local groupCooldownEnds = {}
local pendingCooldownConfirmations = {}
local refreshCooldownGroupPanels
local clearCooldownWidget
local cooldownGroupPanel = nil
local SPELL_COOLDOWN_OPCODE = 101
local GLOBAL_ATTACK_COOLDOWN_MS = 1000

local function cooldownNow()
  if g_clock and g_clock.realMillis then return g_clock.realMillis() end
  if g_clock and g_clock.millis then return g_clock.millis() end
  if os.msec then return os.msec() end
  return os.time() * 1000
end

local function confirmationKey(kind, id)
  return kind .. ':' .. tostring(tonumber(id) or id)
end

local function clearCooldownConfirmation(kind, id)
  local key = confirmationKey(kind, id)
  local confirmation = pendingCooldownConfirmations[key]
  if confirmation and confirmation.retryEvent then
    removeEvent(confirmation.retryEvent)
  end
  pendingCooldownConfirmations[key] = nil
end

local function requestCooldownConfirmation(kind, id)
  local key = confirmationKey(kind, id)
  local confirmation = pendingCooldownConfirmations[key]
  if not confirmation then
    confirmation = {}
    pendingCooldownConfirmations[key] = confirmation
  elseif confirmation.retryEvent then
    return
  end

  local protocol = g_game.getProtocolGame and g_game.getProtocolGame()
  if protocol and protocol.sendExtendedOpcode then
    protocol:sendExtendedOpcode(SPELL_COOLDOWN_OPCODE,
      'Q|' .. kind .. '|' .. tostring(tonumber(id) or id))
  end

  confirmation.retryEvent = scheduleEvent(function()
    if pendingCooldownConfirmations[key] ~= confirmation then return end
    confirmation.retryEvent = nil
    requestCooldownConfirmation(kind, id)
  end, 1000)
end

local function spellByWords(text)
  local normalized = tostring(text or ''):lower():trim()
  if normalized == '' then return nil end

  for _, spell in pairs(playerSpells) do
    local words = tostring(spell.words or ''):lower():trim()
    if words ~= '' and (normalized == words or normalized:sub(1, #words + 1) == words .. ' ') then
      return spell
    end
  end
end

local function isSpellOnCooldown(text)
  local spell = spellByWords(text)
  if not spell then return false end

  local now = cooldownNow()
  local spellKey = tostring(tonumber(spell.id) or spell.id)
  if pendingCooldownConfirmations[confirmationKey('S', spellKey)] then
    return true
  end
  if (spellCooldownEnds[spellKey] or 0) > now then
    return true
  end

  for _, groupId in ipairs(spell.group or {}) do
    local groupKey = tostring(tonumber(groupId) or groupId)
    if pendingCooldownConfirmations[confirmationKey('G', groupKey)]
        or (groupCooldownEnds[groupKey] or 0) > now then
      return true
    end
  end
  return false
end

local function getPlayerSpellById(spellId)
  local numericId = tonumber(spellId)
  return playerSpells[spellId]
      or (numericId and playerSpells[numericId])
      or playerSpells[tostring(spellId)]
end

local function buildSpellTooltip(spell)
  local mana = tonumber(spell.mana or spell.chakra) or 0
  local soul = tonumber(spell.soul) or 0
  local cooldown = tonumber(spell.cooldown or spell.exhaustion) or 0

  local lines = {
    tr('Spell: %s', spell.name or spell.spellName or spell.id or ''),
    tr('Chakra (Mana): %d', mana),
    tr('Energy (Soul): %d', soul)
  }

  local soulCondition = tonumber(spell.soulTooltipCondition)
  if soulCondition == 1 then
    table.insert(lines, tr('Soul cost applies only in Sage/Sanin forms'))
  elseif soulCondition == 2 then
    table.insert(lines, tr('Costs 1 Soul on activation and every 2 seconds in Sage/Sanin mode'))
  end

  table.insert(lines, tr('Cooldown: %.1fs', cooldown / 1000))
  return table.concat(lines, '\n')
end

local function initializeCooldownGroupIcons(panel)
  if not panel then return end

  for groupId = 1, 4 do
    local groupName = cooldownGroupNames[groupId]
    local icon = panel:getChildById('groupIcon' .. groupName)
    local cooldown = icon and icon:getChildById('cooldown')
    if icon then
      icon:setVisible(true)
      icon:setSize(tosize('22 22'))
      icon:setPhantom(false)
      icon.cooldownOverlay = cooldown
      icon:setTooltip(tr(groupName) .. '\n' .. tr(cooldownGroupDescriptions[groupId]))
    else
      g_logger.error('Actionbar cooldown icon is missing: groupIcon' .. groupName)
    end
    if not cooldown then
      g_logger.error('Actionbar cooldown overlay is missing: cooldown' .. groupName)
    end
  end
end

local function getTopCooldownActionbar()
  for i = 1, 3 do
    local actionbar = actionBars[i]
    if actionbar and not actionbar:isDestroyed()
        and actionbar:isVisible() and isActionBarEnabled(i) then
      return actionbar
    end
  end
end

local function ensureCooldownGroupPanel()
  if cooldownGroupPanel and not cooldownGroupPanel:isDestroyed() then
    return cooldownGroupPanel
  end

  local root = modules.game_interface.getRootPanel()
  if not root then return nil end

  cooldownGroupPanel = g_ui.createWidget('CooldownGroupBar', root)
  if not cooldownGroupPanel then
    g_logger.error('Unable to create the global spell cooldown panel')
    return nil
  end

  cooldownGroupPanel:setId('globalSpellCooldownGroups')
  initializeCooldownGroupIcons(cooldownGroupPanel)
  cooldownGroupPanel:setVisible(false)
  return cooldownGroupPanel
end

local function setSpellIcon(widget, iconId)
  local spellIcon = widget:getChildById('spellIcon')
  if not spellIcon then return false end

  local imagePath = Spells.getJutsuIconPath(iconId)
  spellIcon:setImageSource(imagePath or '')
  spellIcon:setVisible(imagePath ~= nil)
  widget.item:setItemId(0)
  return imagePath ~= nil
end

STATIC_ITEMS = {
  [3552] = {cooldown = 5000}, -- speed shoes
  [3034] = {cooldown = 1000}, -- genin pill
  [3028] = {cooldown = 1000}, -- chunin pill
  [3026] = {cooldown = 1000}, -- jounin pill
  [3008] = {cooldown = 1000}, -- gamakichi pet
  [3025] = {cooldown = 1000}, -- katsuyo pet
}

local STATIC_SPELLS = {
    
}

local function normalizeSpellData(spell)
  if not spell then return end

  if not spell.chakra or spell.chakra == 0 then
      spell.chakra = spell.mana or 20
  end

  if not spell.description or spell.description == '' then
      spell.description = 'Jutsu: ' .. (spell.name or spell.id or 'Desconhecido')
  end
end

-- Tabela para facilitar a ordenação
local playerSpellsList = {}

function onSpellListUpdate(player, spellid, name, words, icon, cooldown, mana, description, level)
  local registryId = (spellid and spellid ~= "") and spellid or name
  if not registryId then return end

  local spell = {
    id = registryId,
    name = name,
    words = words,
    icon = tonumber(icon),
    cooldown = tonumber(cooldown) or 2000,
    mana = tonumber(mana) or 0,
    description = description,
    level = tonumber(level) or 0 -- Nível recebido do servidor
  }
  spell.group = spell.group or {}

  normalizeSpellData(spell)
  playerSpells[registryId] = spell

  -- Organiza a lista para a ActionBar
  playerSpellsList = {}
  for _, s in pairs(playerSpells) do
    table.insert(playerSpellsList, s)
  end

  -- ORDENAÇÃO: Do nível mais baixo para o mais alto
  table.sort(playerSpellsList, function(a, b) return a.level < b.level end)

  if spellUpdateEvent then removeEvent(spellUpdateEvent) end
  spellUpdateEvent = scheduleEvent(function()
    for i = 1, 3 do
      if actionBars[i] then 
         -- Aqui você deve passar a lista ordenada para o setup
         setupActionBar(i, playerSpellsList) 
      end
    end
    spellUpdateEvent = nil
  end, 200)
end

function setSpellCooldownGroup(spellId, groupId, soulCost, soulTooltipCondition)
  spellId = tonumber(spellId)
  groupId = tonumber(groupId)
  if not spellId or not groupId then return end

  local spell = getPlayerSpellById(spellId)
  if spell then
    spell.group = {groupId}
    if soulCost ~= nil then
      spell.soul = soulCost
    end
    spell.soulTooltipCondition = soulTooltipCondition or 0
  end

  for _, actionbar in pairs(actionBars) do
    if actionbar and actionbar.tabBar then
      for _, child in ipairs(actionbar.tabBar:getChildren()) do
        if child.type == TYPE.SPELL and child.spellData
            and tonumber(child.spellData.id) == spellId then
          child.spellData.group = {groupId}
          if soulCost ~= nil then
            child.spellData.soul = soulCost
          end
          child.spellData.soulTooltipCondition = soulTooltipCondition or 0
          local tooltip = buildSpellTooltip(child.spellData)
          child.item:setTooltip(tooltip)
          child:setTooltip(tooltip)
        end
      end
    end
  end
end

function getPlayerSpellList()
    return playerSpells
end

local function isSpell(text)
  if not text or text == "" then return false end
  
  text = text:lower():trim()

  for id, spellData in pairs(playerSpells) do
    local words = spellData.words:lower():trim()
    local data = spellData
    data.spellName = spellData.name 

    if words == text then
      return {data = data}
    end

    if text:find(words, 1, true) == 1 then
      local param = text:sub(#words + 1):trim()
      param = param:gsub('"', ""):gsub("'", "")
      
      return {data = data, param = param}
    end
  end

  return false
end

function init()
  ensureSettingsFile()

  modules.game_actionbar.createActionBar = createActionBar
  modules.game_actionbar.createActionBars = createActionBars
  modules.game_actionbar.setupActionBar = setupActionBar
  modules.game_actionbar.setActionBarEnabled = setActionBarEnabled
  modules.game_actionbar.isActionBarEnabled = isActionBarEnabled
  modules.game_actionbar.debugActionBars = debugActionBars
  modules.game_actionbar.actionBars = actionBars
  modules.game_actionbar.getPlayerSpellList = getPlayerSpellList
  modules.game_actionbar.isSpellOnCooldown = isSpellOnCooldown
  modules.game_actionbar.saveProfile = saveProfile
  modules.game_actionbar.onSpellCooldown = onSpellCooldown
  modules.game_actionbar.onSpellGroupCooldown = onSpellGroupCooldown
  modules.game_actionbar.onCooldownStatus = onCooldownStatus
  modules.game_actionbar.setSpellCooldownGroup = setSpellCooldownGroup
  modules.game_actionbar.settings = settings
  modules.game_actionbar.resetActionBarDefaults = resetActionBarDefaults

  _G.createActionBar = function(i) return modules.game_actionbar.createActionBar(i) end
  _G.setupActionBar = function(i) return modules.game_actionbar.setupActionBar(i) end
  _G.setActionBarEnabled = function(i,v) return modules.game_actionbar.setActionBarEnabled(i,v) end
  _G.debugActionBars = function() return modules.game_actionbar.debugActionBars() end
  _G.resetActionBarDefaults = function() return modules.game_actionbar.resetActionBarDefaults() end

  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onSpellGroupCooldown = onSpellGroupCooldown,
    onSpellCooldown = onSpellCooldown
  })

  connect(LocalPlayer, { 
    onSpellListUpdate = onSpellListUpdate 
  })

  if g_game.isOnline() then
    online()
  end

  if mouseGrabberWidget then
    mouseGrabberWidget:destroy()
  end

  -- ConfiguraÃ§Ã£o do widget de mouse (arrastar itens da barra)
  mouseGrabberWidget = g_ui.createWidget('UIWidget')
  mouseGrabberWidget:setVisible(false)
  mouseGrabberWidget:setFocusable(false)
  mouseGrabberWidget.onMouseRelease = onDropActionButton
end

function terminate()
  local preservedPlayerSpells = g_game.isOnline() and playerSpells or nil

  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onSpellGroupCooldown = onSpellGroupCooldown,
    onSpellCooldown = onSpellCooldown
  })

  disconnect(LocalPlayer, { 
    onSpellListUpdate = onSpellListUpdate 
  })

  _G.createActionBar = nil
  _G.setupActionBar = nil
  _G.setActionBarEnabled = nil
  _G.debugActionBars = nil

  offline()

  G.actionbarPlayerSpells = preservedPlayerSpells
end

local function getActionBarParent(i)
  local root = modules.game_interface.getRootPanel()
  local panel = nil
  local layout = 'actionbar'
  local index = i

  -- 1 a 3: PainÃ©is Inferiores (Bottom)
  if i <= 3 then
    panel = modules.game_interface.gameBottomActionPanel
      or modules.game_interface.gameBottomPanel
      or (modules.game_interface.getBottomActionPanel and modules.game_interface.getBottomActionPanel())
      or (modules.game_interface.getBottomPanel and modules.game_interface.getBottomPanel())
      or root
    layout = 'actionbar'
    index = i

  -- 4 a 6: PainÃ©is Esquerdos (Left)
  elseif i <= 6 then
    panel = modules.game_interface.gameLeftActionPanel
      or modules.game_interface.gameLeftPanels
      or (modules.game_interface.getLeftActionPanel and modules.game_interface.getLeftActionPanel())
      or (modules.game_interface.getLeftPanel and modules.game_interface.getLeftPanel())
      or root
    layout = 'sideactionbar'
    index = i - 3

  -- 7 a 9: PainÃ©is Direitos (Right)
  else
    panel = modules.game_interface.gameRightActionPanel
      or modules.game_interface.gameRightPanels
      or (modules.game_interface.getRightActionPanel and modules.game_interface.getRightActionPanel())
      or (modules.game_interface.getRightPanel and modules.game_interface.getRightPanel())
      or root
    layout = 'sideactionbar'
    index = i - 6
  end

  -- Retorno seguro com fallback para o Root caso o painel especÃ­fico nÃ£o exista
  if panel then
    return panel, index, layout
  end

  -- Fallback absoluto (se tudo falhar, joga na tela principal)
  local fallbackRoot = root or g_ui.getRootWidget()
  return fallbackRoot, index or 1, layout
end

local function createActionBar(i)
  if not i or i > 3 then return nil end

  if actionBars[i] and not actionBars[i]:isDestroyed() then
    return actionBars[i]
  end

  local parent, index, layout = getActionBarParent(i)
  if not parent then
    parent = modules.game_interface.getRootPanel() or g_ui.getRootWidget()
    if not parent then
      actionBars[i] = nil
      return nil
    end
  end

  local targetParent = parent or modules.game_interface.getRootPanel() or g_ui.getRootWidget()

  if parent and parent.setVisible then parent:setVisible(true) end
  if targetParent and targetParent.setVisible then targetParent:setVisible(true) end

  local barWidget = g_ui.loadUI(layout, targetParent)
  if not barWidget then
    barWidget = g_ui.createWidget('Panel', targetParent)
    barWidget:setId('actionbar.' .. i)
    if barWidget.setBackgroundColor then barWidget:setBackgroundColor('#00000000') end
    barWidget:setStyle('border')
  end

  if not barWidget then
    actionBars[i] = nil
    return nil
  end

  if barWidget.setPhantom then barWidget:setPhantom(true) end
  if barWidget.setFocusable then barWidget:setFocusable(false) end
  if barWidget.setOn then barWidget:setOn(true) end
  if barWidget.setOpacity then barWidget:setOpacity(1) end
  if barWidget.raise then barWidget:raise() end

  if not barWidget.tabBar then
    barWidget.tabBar = g_ui.createWidget('Panel', barWidget)
    barWidget.tabBar:setId('tabBar')
    barWidget.tabBar:setLayout({type = 'horizontalBox', spacing = 2})
    barWidget.tabBar:setPadding(4)
  end

  actionBars[i] = barWidget
  actionBars[i]:setId("actionbar." .. i)
  actionBars[i].n = i

  actionBars[i]:setVisible(true)
  actionBars[i]:setOn(true)
  if actionBars[i].setOpacity then actionBars[i]:setOpacity(1) end
  if actionBars[i].raise then actionBars[i]:raise() end

  if layout == 'actionbar' then
    actionBars[i]:setHeight(60)
    actionBars[i]:setWidth(446)
  elseif layout == 'sideactionbar' then
    actionBars[i]:setWidth(40)
    actionBars[i]:setHeight(260)
  end

  local savedPosition = settings.positions and
    (settings.positions[tostring(i)] or settings.positions[i])
  if savedPosition then
    actionBars[i]:setPosition(savedPosition)
  else
    local posX, posY = 0, 0
    if layout == 'actionbar' then
      posX = 10 + (index - 1) * 460
      posY = 10
    elseif layout == 'sideactionbar' then
      posX = 10
      posY = 80 + (index - 1) * 270
    end
    
    if actionBars[i].moveTo then actionBars[i]:moveTo(posX, posY) end
    if actionBars[i].setPosition then pcall(function() actionBars[i]:setPosition({x = posX, y = posY}) end) end
    if actionBars[i].setMargin then actionBars[i]:setMargin(posX, posY, 0, 0) end
  end

  if refreshCooldownGroupPanels then
    refreshCooldownGroupPanels()
  end

  return actionBars[i]
end

function createActionBars()
  local gameInterface = modules.game_interface
  local mapPanel = gameInterface and gameInterface.getMapPanel()

  -- Percorremos atÃ© 10 para garantir que vamos pegar qualquer lixo antigo
  for i = 1, 10 do
    if i <= 3 and isActionBarEnabled(i) then
      -- SÃ³ entra aqui se for Barra 1, 2 ou 3 e estiver ligada nas opÃ§Ãµes
      if not actionBars[i] then
        createActionBar(i)
        setupActionBar(i)
      end
    else
      -- MATA A BARRA NA MEMÃ“RIA LUA
      if actionBars[i] then
        actionBars[i]:destroy()
        actionBars[i] = nil
      end

      -- MATA O WIDGET DIRETO NO MAP PANEL (Onde o "fantasma" mora)
      if mapPanel then
        local oldBar = mapPanel:getChildById('actionbar' .. i)
        if oldBar then
          oldBar:destroy()
        end
      end
      
      -- LIMPA O REGISTRO NO ARQUIVO DE CONFIGURAÃ‡ÃƒO (settings.otml)
      -- Isso impede que elas voltem ao reiniciar o client
      if g_settings.exists('ActionBars') then
        local node = g_settings.getNode('ActionBars')
        if node and node[tostring(i)] then
          node[tostring(i)] = nil
          g_settings.setNode('ActionBars', node)
        end
      end
    end
  end
  g_settings.save()
  if refreshCooldownGroupPanels then
    refreshCooldownGroupPanels()
  end
end

function resetActionBarDefaults()
  settings.bars = {}
  settings.positions = {}

  for i = 1, 9 do
    local enabled = (i <= 3)
    settings.bars[tostring(i)] = enabled
    
    if g_settings and g_settings.setValue then
      g_settings.setValue("actionbar" .. i, enabled)
    end
    
    if actionBars[i] then
      actionBars[i]:destroy()
      actionBars[i] = nil
    end
  end

  save()
  
  createActionBars()
  
end

function isActionBarEnabled(index)
  local settingsKey = "actionbar" .. index
  local value = nil

  if settings then
    if settings.bars and settings.bars[tostring(index)] ~= nil then
      value = settings.bars[tostring(index)]
    elseif settings.bars and settings.bars[index] ~= nil then
      value = settings.bars[index]
    elseif settings[settingsKey] ~= nil then
      value = settings[settingsKey]
    end
  end

  if value == nil and g_settings and g_settings.getValue then
    local gvalue = g_settings.getValue(settingsKey)
    if gvalue ~= nil then
      value = gvalue
    end
  end

  if value == nil then
    value = (index <= 3)
  end

  if type(value) == "string" then
    local low = value:lower()
    value = not (low == "false" or low == "0" or low == "")
  elseif type(value) == "number" then
    value = (value ~= 0)
  end

  return value == true
end

function setActionBarEnabled(index, enabled)
  if index < 1 or index > 9 then return end

  settings["actionbar" .. index] = enabled
  
  if not settings.bars then settings.bars = {} end
  settings.bars[tostring(index)] = enabled

  if g_settings and g_settings.setValue then
    g_settings.setValue("actionbar" .. index, enabled)
  end
  
  save()

  if enabled then
    if not actionBars[index] or actionBars[index]:isDestroyed() then
      createActionBar(index)
    end
    
    if actionBars[index] then
      actionBars[index]:setVisible(true)
      actionBars[index]:setOn(true)
      setupActionBar(index) 
    end
  else
    if actionBars[index] and not actionBars[index]:isDestroyed() then
      actionBars[index]:destroy()
      actionBars[index] = nil
    end
  end

  if type(show) == "function" then
    show()
  end
end

function offline()
  -- Save the active profile before clearing hotkey bindings and widgets.
  save()
  G.actionbarPlayerSpells = nil
  playerSpells = {}
  spellCooldownEnds = {}
  groupCooldownEnds = {}
  for _, confirmation in pairs(pendingCooldownConfirmations) do
    if confirmation.retryEvent then removeEvent(confirmation.retryEvent) end
  end
  pendingCooldownConfirmations = {}

  -- destroy windows
  destroyAssignWindows()
  mouseGrabberWidget:destroy()

  -- remove binds
  for i=1,9 do
    local actionbar = actionBars[i]
    if actionbar and actionbar.tabBar then
      for j, actionButton in ipairs(actionbar.tabBar:getChildren()) do
        local hotkey = actionButton.hotkey and actionButton.hotkey:len() > 0 and actionButton.hotkey or false
        if actionButton.callback and hotkey then
          local gameRootPanel = modules.game_interface.getRootPanel()
          -- IMPORTANTE: Desvincular o KeyDown que criamos
          g_keyboard.unbindKeyDown(hotkey, actionButton.callback, gameRootPanel)
        end
      end

    end
  end

  -- destroy actionbars
  for i=1,9 do
    local panel = actionBars[i]

    if panel and not panel:isDestroyed() then
      panel:destroy()
    end
  end
  actionBars = {}

  if cooldownGroupPanel and not cooldownGroupPanel:isDestroyed() then
    for groupId = 1, 4 do
      clearCooldownWidget(cooldownGroupPanel:getChildById(
        'groupIcon' .. cooldownGroupNames[groupId]))
    end
    cooldownGroupPanel:destroy()
  end
  cooldownGroupPanel = nil
end

function online()
  settingsFile = modules.client_profiles.getSettingsFilePath("actionbar_v2.json")
  -- load settings
  load()

  -- create actionbars
  createActionBars()

  -- show & setup actionbars
  show()

  destroyAssignWindows()
end

function show()
  local root = modules.game_interface.getRootPanel()
  -- Se o root nÃ£o existir, nÃ£o hÃ¡ onde desenhar as barras
  if not root then 
    --print('[ActionBar] Erro: rootPanel nÃ£o encontrado.')
    return 
  end

  local size = root:getSize()
  local screenW = size.width or 1024
  local screenH = size.height or 768
  
  local bottomBarWidth, bottomBarHeight = 446, 60
  local sideBarWidth, sideBarHeight = 40, 260
  local gap = 6
  local bottomMargin = 10

  -- Debug inicial
  --print(string.format('[ActionBar] show(): Tela %dx%d', screenW, screenH))

  -- Verifica se hÃ¡ algo habilitado; se nÃ£o, forÃ§a as 3 primeiras (padrÃ£o)
  local enabledCount = 0
  for i=1, 9 do
    if isActionBarEnabled(i) then enabledCount = enabledCount + 1 end
  end

  if enabledCount == 0 then
    --print('[ActionBar] show(): ForÃ§ando barras 1-3')
    for i=1, 3 do
      if g_settings then g_settings.setValue('actionbar' .. i, true) end
      -- assume-se que isActionBarEnabled lÃª do settings
    end
  end

  local enabledBottomBars = 0
  for i = 1, 3 do
    if isActionBarEnabled(i) then
      enabledBottomBars = enabledBottomBars + 1
    end
  end
  local bottomStackHeight = enabledBottomBars * bottomBarHeight + math.max(0, enabledBottomBars - 1) * gap
  local bottomStackTop = screenH - bottomMargin - bottomStackHeight
  local bottomBarPosition = 0

  -- Loop principal de renderizaÃ§Ã£o e posicionamento
  for i = 1, 9 do
    local enabled = isActionBarEnabled(i)
    
    -- 1. CriaÃ§Ã£o/VerificaÃ§Ã£o
    if enabled and (not actionBars[i] or actionBars[i]:isDestroyed()) then
      createActionBar(i)
    end

    local actionbar = actionBars[i]
    if actionbar then
      actionbar:setVisible(enabled)
      
      if enabled then
        -- 2. GARANTIA DE PAI (Essencial para aparecer)
        if actionbar:getParent() ~= root then
          actionbar:setParent(root)
        end

        if actionbar.breakAnchors then
          actionbar:breakAnchors()
        end
        actionbar:setOpacity(1)
        actionbar:raise() -- Fica por cima de outros elementos de UI

        local x, y = 0, 0

        -- 3. LÃ“GICA DE POSICIONAMENTO
        if i <= 3 then
          bottomBarPosition = bottomBarPosition + 1
          x = (screenW - bottomBarWidth) / 2
          y = bottomStackTop + ((bottomBarPosition - 1) * (bottomBarHeight + gap))
          actionbar:setSize({width = bottomBarWidth, height = bottomBarHeight})
        
        elseif i <= 6 then
          -- Barras Laterais Esquerdas
          x = 10
          y = (screenH * 0.2) + ((i - 4) * (sideBarHeight + gap))
          actionbar:setSize({width = sideBarWidth, height = sideBarHeight})

        else
          -- Barras Laterais Direitas
          x = screenW - sideBarWidth - 10
          y = (screenH * 0.2) + ((i - 7) * (sideBarHeight + gap))
          actionbar:setSize({width = sideBarWidth, height = sideBarHeight})
        end

        -- 4. APLICAÃ‡ÃƒO DA POSIÃ‡ÃƒO
        actionbar:setPosition({x = x, y = y})
        
        -- Inicializa os slots/botÃµes
        setupActionBar(i)
        
        --print(string.format('[ActionBar] Barra %d posicionada em: %d, %d', i, x, y))
      else
        -- Se estiver desabilitada, limpa os filhos para economizar memÃ³ria
        if actionbar.tabBar then
          actionbar.tabBar:destroyChildren()
        end
      end
    end
  end

  if refreshCooldownGroupPanels then
    refreshCooldownGroupPanels()
  end
end

function debugActionBars()
  for i=1,9 do
    local gs = g_settings and g_settings.getValue and g_settings.getValue("actionbar"..i) or "n.a."
    local ss = settings["actionbar"..i]
    local panel = actionBars[i]
    local vis = panel and panel:isVisible() or "nil"

    local parentId = "nil"
    local tabBarCount = "nil"
    local buttonCount = "nil"
    local width = "nil"
    local height = "nil"
    local posx = "nil"
    local posy = "nil"
    if panel then
      if type(panel.getParent) == "function" then
        local ok, p = pcall(panel.getParent, panel)
        if ok and p and type(p.getId) == "function" then
          local ok2, id = pcall(p.getId, p)
          if ok2 and id then parentId = id else parentId = tostring(p)
          end
        end
      end
      if type(panel.getSize) == "function" then
        local ok, s = pcall(panel.getSize, panel)
        if ok and s then width = s.width or s.x or "nil"; height = s.height or s.y or "nil" end
      end
      if type(panel.getPosition) == "function" then
        local ok, p = pcall(panel.getPosition, panel)
        if ok and p then posx = p.x or p[1] or "nil"; posy = p.y or p[2] or "nil" end
      end
      if panel.tabBar and panel.tabBar.getChildren then
        local ok, c = pcall(panel.tabBar.getChildren, panel.tabBar)
        if ok and c then tabBarCount = #c end
      end
      if panel.tabBar and panel.tabBar.getChildren then
        local ok2, c2 = pcall(panel.tabBar.getChildren, panel.tabBar)
        if ok2 and c2 then buttonCount = #c2 end
      end
    end

    --print(string.format("actionbar%d: gs=%s ss=%s visible=%s parent=%s size=%s=%s pos=%s=%s tabbar=%s buttons=%s", i, tostring(gs), tostring(ss), tostring(vis), tostring(parentId), tostring(width), tostring(height), tostring(posx), tostring(posy), tostring(tabBarCount), tostring(buttonCount)))
  end
end

function refresh()
  -- recheck file
  settingsFile = modules.client_profiles.getSettingsFilePath("actionbar_v2.json")

  -- load settings
  load()

  -- setup actionbars
  show()

  destroyAssignWindows()
end

function translateHotkeyDesc(text)
  -- formatting similar to cip Tibia 12
  if not text then 
    return ""
  end

  local values = {
    {"Shift", "S"},
    {"Ctrl", "C"},
    {"+", ""},
    {"PageUp", "PgUp"},
    {"PageDown", "PgDown"},
    {"Enter", "Return"},
    {"Insert", "Ins"},
    {"Delete", "Del"},
    {"Escape", "Esc"}
  }

  for i, v in pairs(values) do
    text = text:gsub(v[1], v[2])
  end

  if text:len() > 6 then
    text = text:sub(text:len()-3,text:len())
    text = "..."..text
  end

  return text
end

function destroyAssignWindows()
  local windows = {
    'assignItemWindow',
    'assignSpellWindow',
    'assignTextWindow',
    'assignHotkeyWindow'
  }

  local rootWidget = g_ui.getRootWidget()
  for i, id in ipairs(windows) do
    local widget = rootWidget[id]

    if widget and not widget:isDestroyed() then
      widget:destroy()
    end
  end
end

function changeLockState(widget)
  local actionbar = widget:getParent():getParent()

  widget:setOn(not widget:isOn())
  widget.image:setOn(widget:isOn())
  actionbar.locked = not widget:isOn()

  settings[actionbar:getId()] = not widget:isOn() or nil
end

function moveActionButtons(widget)
  local dir = widget:getId()
  local actionBar = widget:getParent():getParent()
  local scroll = actionBar.actionScroll
  local buttons = {actionBar.prevPanel.prev, actionBar.prevPanel.first, actionBar.nextPanel.next, actionBar.nextPanel.last}

  if dir == "next" then
    scroll:increment(37)
  elseif dir == "last" then
    scroll:setValue(scroll:getMaximum())
  elseif dir == "prev" then
    scroll:decrement(37)
  else
    scroll:setValue(scroll:getMinimum())
  end

  local prevEnabled = scroll:getValue() > 0
  local nextEnabled = scroll:getValue() < scroll:getMaximum()
  
  buttons[1]:setOn(prevEnabled)
  buttons[2]:setOn(prevEnabled)
  buttons[3]:setOn(nextEnabled)
  buttons[4]:setOn(nextEnabled)
  buttons[1].image:setOn(prevEnabled)
  buttons[2].image:setOn(prevEnabled)
  buttons[3].image:setOn(nextEnabled)
  buttons[4].image:setOn(nextEnabled)
end

function onDropActionButton(self, mousePosition, mouseButton)
  if not g_ui.isMouseGrabbed() then return end
  if not cachedSettings or not cachedSettings.widget then
    g_mouse.popCursor('target')
    self:ungrabMouse()
    return
  end

  local clickedWidget = modules.game_interface.getRootPanel():recursiveGetChildByPos(mousePosition, false)
  if clickedWidget and clickedWidget:getParent() and clickedWidget:getParent():getStyleName():find('ActionButton') then
    if cachedSettings then
      clickedWidget = clickedWidget:getParent()
      if clickedWidget ~= cachedSettings.widget then
        local clickedHotkey = clickedWidget.hotkey
        local cachedHotkey = cachedSettings.widget.hotkey

        settings[cachedSettings.id] = settings[clickedWidget:getId()]
        settings[clickedWidget:getId()] = cachedSettings.data
        
        local clickedTill = clickedWidget.cooldownTill or 0
        local clickedStart = clickedWidget.cooldownStart or 0
        local cachedTill = cachedSettings.widget.cooldownTill or 0
        local cachedStart = cachedSettings.widget.cooldownStart or 0

        cachedSettings.widget.cooldownTill = clickedTill
        cachedSettings.widget.cooldownStart = clickedStart
        clickedWidget.cooldownTill = cachedTill
        clickedWidget.cooldownStart = cachedStart

        -- hotkeys remain unchanged
        settings[cachedSettings.id] = settings[cachedSettings.id] or {}
        settings[cachedSettings.id].hotkey = cachedHotkey
        settings[clickedWidget:getId()] = settings[clickedWidget:getId()] or {}
        settings[clickedWidget:getId()].hotkey = clickedHotkey

        updateCooldown(clickedWidget)
        updateCooldown(cachedSettings.widget)
        setupButton(cachedSettings.widget)
        setupButton(clickedWidget)
      end
    end
  end

  cachedSettings.widget.item:setBorderColor('#00000000')
  cachedSettings = nil
  g_mouse.popCursor('target')
  self:ungrabMouse()
end

function setupActionBar(n)
  local actionbar = actionBars[n]
  if not actionbar then return end

  actionbar:setId('actionBarPanel' .. n)
  
  -- Garante que a barra esteja no RootPanel e limpa posições antigas
  if not actionbar.tabBar then
    actionbar.tabBar = g_ui.createWidget('Panel', actionbar)
    actionbar.tabBar:setId('tabBar')
    actionbar.tabBar:setLayout({type = 'horizontalBox', spacing = 2})
    actionbar.tabBar:setPadding(4)
  end

  actionbar.tabBar:destroyChildren()

  if not isActionBarEnabled(n) then
    actionbar:setVisible(false)
    return
  end

  local slotCount = 12

  if n == 1 and not settings.actionbar1DefaultHotkeysInitialized then
    for i = 1, slotCount do
      local widgetId = n .. "." .. i
      local config = settings[widgetId]
      if type(config) ~= 'table' then
        config = {}
        settings[widgetId] = config
      end
      if config.hotkey == nil or config.hotkey == '' then
        config.hotkey = "F" .. i
      end
    end
    settings.actionbar1DefaultHotkeysInitialized = true
    save()
  end

  for i = 1, slotCount do
    local layout = n < 4 and 'ActionButton' or 'SideActionButton'
    local widget = g_ui.createWidget(layout, actionbar.tabBar)
    widget:setId(actionbar.n .. "." .. i)

    setupButton(widget)
  end

  actionbar:setVisible(true)
end

function setupButton(widget)
  local id = widget:getId()
  local config = settings[id]
  
  -- Reset
  widget.item:setShowCount(false)
  widget.item:removeTooltip()
  widget:removeTooltip()
  local spellIcon = widget:getChildById('spellIcon')
  if spellIcon then
    spellIcon:setImageSource('')
    spellIcon:setVisible(false)
  end
  widget.item.onDrop = function(itemWidget, draggedWidget, mousePos, forced)
    if not UIItem.onDrop(itemWidget, draggedWidget, mousePos, forced) then
      return false
    end

    local droppedItem = itemWidget:getItem()
    if not droppedItem then
      return true
    end

    local currentConfig = settings[id] or {}
    settings[id] = {
      type = TYPE.ITEM,
      itemId = droppedItem:getId(),
      action = currentConfig.type == TYPE.ITEM and currentConfig.action or ACTION.USE,
      hotkey = currentConfig.hotkey or widget.hotkey or ""
    }

    setupButton(widget)
    save()
    return true
  end
  widget.type = TYPE.BLANK
  widget.text:setText("")
  widget.item:setItemId(0)
  widget.item:setOn(false)
  widget.spellData = nil
  widget.hotkey = config and config.hotkey or ""
  widget.callback = nil

  -- Limpeza de CD
  local cd = widget.cooldownOverlay or widget:recursiveGetChildById('cooldown')
  if cd then cd:setVisible(false) end
  if widget.cooldownEvent then
    removeEvent(widget.cooldownEvent)
    widget.cooldownEvent = nil
  end

  -- Carrega Configuração
  if config and config.type then
    widget.item:setOn(true)
    widget.type = config.type
    widget.action = config.action
    
    if config.type == TYPE.ITEM then
      widget.item:setItemId(config.itemId or 0)
    elseif config.type == TYPE.SPELL and config.spellData then
      -- Busca dados atualizados, mas preserva o PARAM salvo
      local currentSpell = getPlayerSpellById(config.spellData.id) or config.spellData
      if not currentSpell.icon or tonumber(currentSpell.icon) == nil then
        widget.type = TYPE.BLANK
        widget.item:setOn(false)
      else
        widget.spellData = {}
        for k,v in pairs(currentSpell) do widget.spellData[k] = v end
        widget.spellData.param = config.spellData.param
        widget.spellData.words = config.spellData.words or widget.spellData.words

        setSpellIcon(widget, currentSpell.icon)
        local tooltip = buildSpellTooltip(widget.spellData)
        widget.item:setTooltip(tooltip)
        widget:setTooltip(tooltip)
        widget.text:setText(currentSpell.name or '')
      end
    elseif config.type == TYPE.SPELL then
      widget.type = TYPE.BLANK
      widget.item:setOn(false)
    elseif config.type == TYPE.TEXT then
      widget.text:setText(config.sayText or "")
    end
  end

  -- Registra Hotkey e Mouse
  setupAction(widget)

  if widget.hotkeyLabel then
    widget.hotkeyLabel:setText(translateHotkeyDesc(widget.hotkey))
  end

  widget.onMouseRelease = function(self, mousePos, mouseButton)
    if mouseButton == MouseRightButton then 
      local previousFocus = getFocusedWidget()

      local menu = g_ui.createWidget('PopupMenu')
      menu:setGameMenu(true)
      menu:addOption(tr('Assign Spell'), function() assignSpell(widget) end)
      menu:addOption(tr('Assign Object'), function() assignItem(widget) end)
      menu:addOption(tr('Assign Hotkey'), function() assignHotkey(widget) end)
      if widget.type > 0 then
        menu:addSeparator()
        menu:addOption(tr('Clear Action'), function() resetSlot(widget) end)
      end
      connect(menu, { onDestroy = function()
        restoreFocus(previousFocus)
      end })
      menu:display(mousePos)
    elseif mouseButton == MouseLeftButton then
      if self.callback then self.callback() end
    end
    return true
  end
end

function resetSlot(widget)
  if not widget then return end

  local widgetId = widget:getId()
  
  local currentHotkey = nil
  if settings[widgetId] and settings[widgetId].hotkey then
    currentHotkey = settings[widgetId].hotkey
  end

  if currentHotkey and currentHotkey:len() > 0 then
    g_keyboard.unbindKeyDown(currentHotkey)
  end

  if currentHotkey and currentHotkey:len() > 0 then
    settings[widgetId] = { hotkey = currentHotkey }
  else
    settings[widgetId] = nil
  end

  setupButton(widget)
  
  save()
end

function assignItem(widget)
  if not widget then return end
  destroyAssignWindows()
  
  local radio = UIRadioGroup.create()
  local item = widget.item:getItem()
  local id = widget.item:getItemId()

  -- se o id for 0 tenta selecionar um item com o aim
  if id == 0 then
    local function onMouseRelease(self, mousePos, mouseButton)
      if mouseButton == MouseLeftButton then
        -- tenta pegar o item diretamente de um container
        local item = modules.game_interface.getRootPanel():recursiveGetChildByPos(mousePos)
        
        -- se não encontrou de forma direta, é usado o seletor de itens por posição
        if item and item:getClassName() ~= 'UIItem' then
           item = nil -- reseta para tentar a busca profunda
        end

        -- busca alternativa: varre os widgets sob o mouse atrás de um item
        if not item then
            local widgets = rootWidget:recursiveGetChildrenByPos(mousePos)
            for _, w in pairs(widgets) do
                if w.getItem and w:getItem() then
                    item = w:getItem()
                    break
                end
            end
        else
            item = item:getItem()
        end

        if item then
          local selectedId = item:getId()

          widget.item:setItemId(selectedId)
          id = selectedId 
          
          scheduleEvent(function() 
            assignItem(widget) 
          end, 100)
        end
      end
      
      -- limpeza
      g_mouse.popCursor()
      self:ungrabMouse()
      self:destroy()
      return true
    end

    local grabber = g_ui.createWidget('UIWidget', rootWidget)
    grabber:fill('parent')
    grabber.onMouseRelease = onMouseRelease
    
    grabber.onMousePress = function(self, mousePos, mouseButton)
        if mouseButton == MouseRightButton then
            g_mouse.popCursor()
            self:ungrabMouse()
            self:destroy()
        end
    end
    
    g_mouse.pushCursor('target')
    grabber:grabMouse()
    
    radio:destroy()
    return
  end

  -- criação o da Janela
  window = g_ui.loadUI('object', g_ui.getRootWidget())
  if not window then 
    radio:destroy()
    return 
  end

  window:show()
  window:raise()
  window:focus()
  window:setText("Atribuir objeto ao botão de ação " .. widget:getId())
  window:setId("assignItemWindow")

  -- seleção de Item
  window.select.onClick = function()
    if modules.game_itemselector then
      modules.game_itemselector.show(window.item)
    end
  end

  -- lógica de atualização dos checks
  window.item:setShowCount(false)
  window.item.onItemChange = function(itemWidget)
    local selectedItem = itemWidget:getItem()
    if not selectedItem then return end

    for i, child in ipairs(window.checks:getChildren()) do
      radio:addWidget(child)

      if selectedItem:getId() < 100 then
        child:setEnabled(false)
      elseif i < 4 then -- opções de Use (Self, Target, Cross)
        local multiUse = selectedItem:isMultiUse()
        child:setEnabled(multiUse)
        if multiUse and i == 3 then radio:selectWidget(child) end
      elseif g_game.getClientVersion() >= 910 then
        child:setEnabled(true) -- Equip/Use padrão
        if i == 4 then radio:selectWidget(child) end
      else
        child:setVisible(false)
      end
    end

    window.buttonOk:setEnabled(true)
    window.buttonApply:setEnabled(true)
  end

  -- inicializa com o item atual do widget
  window.item:setItemId(id)

  -- restaurar a ação selecionada anteriormente
  local actionType = widget.action or 0
  if actionType > ACTION.BLANK then
    local targetId = "use"
    if actionType == ACTION.USE_SELF then targetId = "useSelf"
    elseif actionType == ACTION.USE_TARGET then targetId = "useTarget"
    elseif actionType == ACTION.USE_CROSS then targetId = "useCross"
    elseif actionType == ACTION.EQUIP then targetId = "equip"
    end

    for _, child in ipairs(window.checks:getChildren()) do
      if child:getId() == targetId then
        radio:selectWidget(child)
        break
      end
    end
  end

  -- função de salvamento
  local okFunc = function(shouldDestroy)
    local widgetId = widget:getId()
    -- preserva a hotkey existente
    local hotkey = settings[widgetId] and settings[widgetId].hotkey

    -- limpa a hotkey antiga temporariamente para evitar conflito no re-bind
    if hotkey and hotkey:len() > 0 then
      g_keyboard.unbindKeyDown(hotkey)
    end

    -- salva as novas configurações
    settings[widgetId] = {
      hotkey = hotkey,
      itemId = window.item:getItemId(),
      type = TYPE.ITEM
    }

    local selected = radio:getSelectedWidget()
    local selectedId = selected and selected:getId() or "use"

    if selectedId == "useSelf" then settings[widgetId].action = ACTION.USE_SELF
    elseif selectedId == "useTarget" then settings[widgetId].action = ACTION.USE_TARGET
    elseif selectedId == "useCross" then settings[widgetId].action = ACTION.USE_CROSS
    elseif selectedId == "equip" then settings[widgetId].action = ACTION.EQUIP
    else settings[widgetId].action = ACTION.USE
    end
    
    if shouldDestroy then
      window:destroy()
      radio:destroy()
      window = nil

      -- impede a quera de foco do personagem
      rootWidget:ungrabMouse() 
      
      local rootPanel = modules.game_interface.getRootPanel()
      if rootPanel then
          rootPanel:focus()
      end
      
      local map = gameMapPanel or rootWidget:recursiveGetChildById('gameMapPanel')
      if map then 
          map:focus() 
      end
    end

    setupButton(widget)
    save()
  end

  -- callbacks de fechamento
  local cancelFunc = function()
    if window then
      window:destroy()
      window = nil
    end

    if radio then
      radio:destroy()
    end

    resetSlot(widget)

    rootWidget:ungrabMouse() 
    
    local rootPanel = modules.game_interface.getRootPanel()
    if rootPanel then
        rootPanel:focus()
    end
    
    local map = gameMapPanel or rootWidget:recursiveGetChildById('gameMapPanel')
    if map then 
        map:focus() 
    end
  end

  window.buttonOk.onClick = function() okFunc(true) end
  window.buttonApply.onClick = function() okFunc(false) end
  window.buttonClose.onClick = cancelFunc
  window.onEscape = cancelFunc
  window.onEnter = function() okFunc(true) end

  local actionbar = widget:getParent():getParent()
  if actionbar and actionbar.locked then
    cancelFunc()
  end
end

function assignSpell(widget)
  if not widget then return end
  destroyAssignWindows()
  
  local assignWindow = g_ui.loadUI('spell', g_ui.getRootWidget())
  if not assignWindow then return end
  
  assignWindow:setId("assignSpellWindow")
  assignWindow:show()
  assignWindow:raise()
  assignWindow:focus()

  local spellList = assignWindow:getChildById('spellList')
  if not spellList then assignWindow:destroy() return end
  spellList:destroyChildren()

  local jutsus = {}
  for _, data in pairs(playerSpells) do table.insert(jutsus, data) end
  
  -- Ordenação por Nível
  table.sort(jutsus, function(a, b) 
    local lvlA = tonumber(a.level) or 0
    local lvlB = tonumber(b.level) or 0
    if lvlA == lvlB then return (a.name or "") < (b.name or "") end
    return lvlA < lvlB 
  end)

  local radioGroup = UIRadioGroup.create()
  local addedSpells = {}
  local localPlayer = g_game.getLocalPlayer()
  local playerLevel = localPlayer and localPlayer:getLevel() or 0

  for _, spell in ipairs(jutsus) do
    local sName = spell.name or ""
    local sLevel = tonumber(spell.level) or 0 

    if sName ~= "" and not addedSpells[sName] then
      local label = g_ui.createWidget('SpellPreview', spellList)
      label.spellData = spell
      label:setText(sName)
      
      local icon = label:getChildById('image')
      if icon then
        local imagePath = Spells.getJutsuIconPath(spell.icon)
        icon:setImageSource(imagePath or '')
        icon:setVisible(imagePath ~= nil)
      end

      -- lógica de seleção
      label.onCheckChange = function(self, checked)
        if not checked then return end
        
        local details = assignWindow:getChildById('spellDetails')
        if not details then return end

        local fName = details:getChildById('spellName')
        local fLevel = details:getChildById('spellLevel')
        
        if fName then fName:setText(sName) end
        if fLevel then 
          fLevel:setText('(Lvl: ' .. sLevel .. ')')
          fLevel:setColor(playerLevel < sLevel and '#FF0000' or '#00FF00')
        end

        details:getChildById('spellDescription'):setText(
          tr('Description:') .. '\n' .. Spells.getLocalizedDescription(spell.id, spell.description))
        details:getChildById('spellChakra'):setText('Mana: ' .. (spell.mana or 0))
        details:getChildById('spellCooldown'):setText(string.format('Cooldown: %.1fs', (tonumber(spell.cooldown) or 0) / 1000))
      end

      radioGroup:addWidget(label)
      addedSpells[sName] = true
    end
  end

  local function safeDestroy()
    if not assignWindow then return end
    if radioGroup then radioGroup:destroy() end
    assignWindow:destroy()
    assignWindow = nil

    rootWidget:ungrabMouse() 
    
    local rootPanel = modules.game_interface.getRootPanel()
    if rootPanel then
        rootPanel:focus()
    end
    
    local map = gameMapPanel or rootWidget:recursiveGetChildById('gameMapPanel')
    if map then 
        map:focus() 
    end
  end

  -- botão ok
  assignWindow.buttonOk.onClick = function()
    local selected = radioGroup:getSelectedWidget()
    if selected and selected.spellData then
      local s = selected.spellData
      local widgetId = widget:getId()
      
      -- BUSCA O TEXTO PELO ID CORRETO DO SEU OTUI (paramText)
      local paramInput = assignWindow:getChildById('paramText')
      local extraText = paramInput and paramInput:getText() or ""
      
      local hotkey = ""
      if settings[widgetId] then hotkey = settings[widgetId].hotkey or "" end

      settings[widgetId] = {
        type = TYPE.SPELL,
        hotkey = hotkey,
        spellData = {
          id = s.id,
          name = s.name,
          words = s.words,
          param = extraText,
          cooldown = tonumber(s.cooldown) or 0,
          icon = tonumber(s.icon),
          level = tonumber(s.level) or 0
        }
      }
      setupButton(widget)
      save()
    end
    safeDestroy()
  end

  if assignWindow.buttonApply then
    assignWindow.buttonApply.onClick = assignWindow.buttonOk.onClick
  end

  assignWindow.buttonClose.onClick = safeDestroy
  assignWindow.onEscape = safeDestroy

  -- Seleciona o primeiro item da lista
  local first = spellList:getChildByIndex(1)
  if first then radioGroup:selectWidget(first) end
end

function assignHotkey(widget)
  local previousFocus = getFocusedWidget()
  destroyAssignWindows()

  -- create window
  window = g_ui.loadUI('hotkey', g_ui.getRootWidget())
  if not window then return end
  window:show()
  window:raise()
  window:focus()

  local barN = widget:getParent():getParent().n
  local barDesc
  if barN < 4 then
    barDesc = "Bottom"
  elseif barN < 7 then
    barDesc = "Left"
  else
    barDesc = "Right"
  end

  -- things
  barDesc = barDesc.." Action Bar: Action Button "..widget:getId()
  window:setText('Edit Hotkey for "'..barDesc)
  window.desc:setText(window.desc:getText()..barDesc..'"')
  window.display:setText(widget.hotkey or "")
  
  -- hotkey
  window:grabKeyboard()
  window.onKeyDown = function(window, keyCode, keyboardModifiers)
    local keyCombo = determineKeyComboDesc(keyCode, keyboardModifiers)
    window.display:setText(keyCombo)
    return true
  end

  local closeWindow = function()
    if not window or window:isDestroyed() then return end
    local hotkeyWindow = window
    window = nil
    hotkeyWindow:ungrabKeyboard()
    hotkeyWindow:destroy()
    restoreFocus(previousFocus)
  end

  local okFunc = function() 
    local hotkey = window.display:getText()
    local widgetId = widget:getId()
    local currentSettings = settings[widgetId] or {}

    if widget.hotkey and widget.hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyDown(widget.hotkey, widget.callback, gameRootPanel)
    end
    currentSettings.hotkey = hotkey
    settings[widgetId] = currentSettings

    closeWindow()
    setupButton(widget)
    save()
  end
  local clearFunc = function() 
    window.display:setText('')
    local hotkey = window.display:getText()

    if widget.hotkey and widget.hotkey:len() > 0 and widget.callback then
      local gameRootPanel = modules.game_interface.getRootPanel()
      g_keyboard.unbindKeyDown(widget.hotkey, widget.callback, gameRootPanel)
    end
    local widgetId = widget:getId()
    local currentSettings = settings[widgetId] or {}
    currentSettings.hotkey = hotkey
    settings[widgetId] = currentSettings
  
    closeWindow()
    setupButton(widget)
    save()
  end
  local closeFunc = function() 
    closeWindow()
    setupButton(widget)
  end

  window.buttonOk.onClick = okFunc
  window.buttonClear.onClick = clearFunc
  window.buttonClose.onClick = closeFunc

  local actionbar = widget:getParent():getParent()
  if actionbar.locked then
    closeFunc()
  end
end

function setupAction(widget)
  if not widget or not widget.item or widget.type == TYPE.BLANK then 
    return
  end

  -- Criamos a lógica de execução dentro do callback direto para evitar conflitos
  widget.callback = function()
    if (widget.cooldownTill or 0) > cooldownNow() then return end

    if widget.type == TYPE.SPELL and widget.spellData then
      local s = widget.spellData
      -- Limpa as palavras de possíveis aspas extras para não bugar o talk
      local cleanWords = tostring(s.words or ''):gsub('"', ''):trim()
      if cleanWords ~= '' then
        if s.param and s.param:len() > 0 then
          g_game.talk(cleanWords .. ' "' .. s.param .. '"')
        else
          g_game.talk(cleanWords)
        end
      end

    elseif widget.type == TYPE.ITEM then
      local itemId = widget.item:getItemId()
      if not itemId or itemId <= 0 then return end

      if widget.action == ACTION.EQUIP then
        if g_game.getClientVersion() >= 910 then
          local item = Item.create(itemId)
          g_game.equipItem(item)
        end
      elseif widget.action == ACTION.USE then
        g_game.useInventoryItem(itemId)
      elseif widget.action == ACTION.USE_SELF then
        g_game.useInventoryItemWith(itemId, g_game.getLocalPlayer())
      elseif widget.action == ACTION.USE_TARGET then
        local attackingCreature = g_game.getAttackingCreature()
        if not attackingCreature then
          local item = Item.create(itemId)
          modules.game_interface.startUseWith(item)
        else
          g_game.useInventoryItemWith(itemId, attackingCreature)
        end
      elseif widget.action == ACTION.USE_CROSS then
        local item = Item.create(itemId)
        modules.game_interface.startUseWith(item)
      end

      local itemCooldown = STATIC_ITEMS[itemId]
      if itemCooldown then
        startCooldown(widget, itemCooldown.cooldown)
      end
    
    elseif widget.type == TYPE.TEXT then
       if modules.game_interface.isChatVisible() then
        if widget.autoSay then
          modules.game_console.sendMessage(widget.sayText)
        else
          modules.game_console.setTextEditText(widget.sayText)
        end
      elseif widget.autoSay then
        g_game.talk(widget.sayText)
      end
    end
  end

  if widget.hotkey and widget.hotkey:len() > 0 then
    local gameRootPanel = modules.game_interface.getRootPanel()
    g_keyboard.unbindKeyDown(widget.hotkey)
    g_keyboard.bindKeyDown(widget.hotkey, widget.callback, gameRootPanel)
  end
end

function onSpellCooldown(iconId, duration, updateGroupCooldown)
  iconId = tonumber(iconId)
  duration = tonumber(duration)
  if not iconId or not duration or duration <= 0 then return end

  local now = cooldownNow()
  if updateGroupCooldown ~= false then
    local spell = getPlayerSpellById(iconId)
    for _, groupId in ipairs(spell and spell.group or {}) do
      groupId = tonumber(groupId)
      local groupName = groupId and cooldownGroupNames[groupId]
      local groupKey = tostring(groupId)
      local groupDuration = groupId == 1 and GLOBAL_ATTACK_COOLDOWN_MS or duration
      if groupName and (groupCooldownEnds[groupKey] or 0) <= now then
        onSpellGroupCooldown(groupId, groupDuration)
      end
    end
  end

  clearCooldownConfirmation('S', iconId)
  local spellKey = tostring(iconId)
  spellCooldownEnds[spellKey] = now + duration
  for i=1,9 do
    local actionbar = actionBars[i]
    if actionbar and actionbar.tabBar then
      for j, child in ipairs(actionbar.tabBar:getChildren()) do
        if child.type == TYPE.SPELL and child.spellData
            and tonumber(child.spellData.id) == iconId then
          startCooldown(child, duration, 'S', iconId)
        end
      end
    end
  end
end

function onSpellGroupCooldown(groupId, duration)
  groupId = tonumber(groupId)
  duration = tonumber(duration)
  if not groupId or not duration or duration <= 0 then return end

  clearCooldownConfirmation('G', groupId)
  local groupKey = tostring(groupId)
  groupCooldownEnds[groupKey] = cooldownNow() + duration

  if refreshCooldownGroupPanels then
    refreshCooldownGroupPanels()
  end

  for i=1,9 do
    local actionbar = actionBars[i]
    if actionbar and actionbar.tabBar then
      for j, child in ipairs(actionbar.tabBar:getChildren()) do
        if child.type == 2 and child.spellData and child.spellData.group then
          for k, group in ipairs(child.spellData.group) do
            if groupId == group then
              startCooldown(child, duration, 'G', groupId)
            end
          end
        end
      end
    end
  end
end

clearCooldownWidget = function(widget)
  if not widget then return end
  if widget.cooldownEvent then
    removeEvent(widget.cooldownEvent)
    widget.cooldownEvent = nil
  end

  local cd = widget.cooldownOverlay or widget:recursiveGetChildById('cooldown')
  if cd then
    cd:setText('')
    cd:setPercent(100)
    cd:setVisible(false)
  end
  widget.cooldownStart = nil
  widget.cooldownTill = nil
end

function onCooldownStatus(kind, id, remaining)
  id = tonumber(id)
  remaining = tonumber(remaining)
  if not id or not remaining or remaining < 0 then return end

  clearCooldownConfirmation(kind, id)

  if remaining > 0 then
    if kind == 'G' then
      onSpellGroupCooldown(id, remaining)
    elseif kind == 'S' then
      onSpellCooldown(id, remaining, false)
    end
    return
  end

  if kind == 'G' then
    local groupKey = tostring(id)
    groupCooldownEnds[groupKey] = nil
    if refreshCooldownGroupPanels then
      refreshCooldownGroupPanels()
    end

    for i=1,9 do
      local actionbar = actionBars[i]
      if actionbar and actionbar.tabBar then
        for _, child in ipairs(actionbar.tabBar:getChildren()) do
          if child.type == TYPE.SPELL and child.spellData and child.spellData.group then
            for _, groupId in ipairs(child.spellData.group) do
              if tonumber(groupId) == id then
                clearCooldownWidget(child)
                break
              end
            end
          end
        end
      end
    end
  elseif kind == 'S' then
    local spellKey = tostring(id)
    spellCooldownEnds[spellKey] = nil
    for i=1,9 do
      local actionbar = actionBars[i]
      if actionbar and actionbar.tabBar then
        for _, child in ipairs(actionbar.tabBar:getChildren()) do
          if child.type == TYPE.SPELL and child.spellData
              and tonumber(child.spellData.id) == id then
            clearCooldownWidget(child)
          end
        end
      end
    end
  end
end

function startCooldown(widget, duration, confirmationKind, confirmationId)
  duration = tonumber(duration)
  if not widget or not duration or duration <= 0 then return end
  
  local cd = widget.cooldownOverlay or widget:recursiveGetChildById('cooldown')
  if not cd then return end

  if widget.cooldownEvent then 
    removeEvent(widget.cooldownEvent)
    widget.cooldownEvent = nil
  end

  cd:setVisible(true)
  cd:setPercent(0)

  local now = cooldownNow()
  local start = now
  local finish = now + duration
  widget.cooldownStart = start
  widget.cooldownTill = finish
  
  local function update()
    local now = cooldownNow()
    local remaining = widget.cooldownTill - now

    if remaining > 0 then
      cd:setPercent(100 * (1 - remaining / duration))
      cd:setText(string.format("%.1f", remaining / 1000))
      widget.cooldownEvent = scheduleEvent(update, 30)
    else
      widget.cooldownEvent = nil
      cd:setPercent(99.9)
      cd:setText('')
      if confirmationKind then
        requestCooldownConfirmation(confirmationKind, confirmationId)
      else
        clearCooldownWidget(widget)
      end
    end
  end

  update()
end

refreshCooldownGroupPanels = function()
  local topActionbar = getTopCooldownActionbar()
  local panel = ensureCooldownGroupPanel()
  local now = cooldownNow()

  if not panel then return end
  if not topActionbar then
    panel:setVisible(false)
    return
  end

  local position = topActionbar:getPosition()
  local size = topActionbar:getSize()
  panel:setPosition({
    x = position.x + (size.width - 110) / 2,
    y = position.y - 29
  })
  panel:setVisible(true)
  panel:raise()

  for groupId = 1, 4 do
    local groupName = cooldownGroupNames[groupId]
    local icon = panel:getChildById('groupIcon' .. groupName)
    local overlay = icon and icon:getChildById('cooldown')
    if icon and overlay then
      icon.cooldownOverlay = overlay
      local remaining = (groupCooldownEnds[tostring(groupId)] or 0) - now
      if remaining > 0 then
        startCooldown(icon, remaining, 'G', groupId)
      else
        clearCooldownWidget(icon)
      end
    end
  end
end

function updateCooldown(action)
  if not action or not action.cooldownTill then return end
  local timeleft = action.cooldownTill - g_clock.millis()
  if timeleft <= 50 then
    action.cooldown:setPercent(100)
    action.cooldownEvent = nil
    action.cooldown:setText("")
    return
  end
  local duration = action.cooldownTill - action.cooldownStart
  local formattedText
  if timeleft > 60000 then
    formattedText = math.floor(timeleft / 60000) .. "m"
  else
    formattedText = timeleft/1000
    formattedText = math.floor(formattedText * 10) / 10
    formattedText = math.floor(formattedText) .. "." .. math.floor(formattedText * 10) % 10
  end

  local retry
  if timeleft > 60000 then
    retry = math.min(math.floor(timeleft * 0.1), 60 * 1000) -- max 1min
    retry = math.max(retry, 100) -- min 100
  elseif timeleft > 1000 then
    retry = 100
  else
    retry = 30
  end
  action.cooldown:setText(formattedText) 
  action.cooldown:setPercent(100 - math.floor(100 * timeleft / duration))
  action.cooldownEvent = scheduleEvent(function() updateCooldown(action) end, retry)
end

function saveProfile(profileIndex)
  profileIndex = tonumber(profileIndex)
  if not profileIndex or profileIndex < 1 or profileIndex > 10 then
    return save()
  end
  if settingsProfile ~= profileIndex then
    return false
  end

  local profileDir = "/settings/profile_" .. profileIndex
  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  if not g_resources.directoryExists(profileDir) then
    g_resources.makeDir(profileDir)
  end

  local filePath = profileDir .. "/actionbar_v2.json"
  local status, result = pcall(function() return json.encode(settings, 2) end)
  if not status then
    return g_logger.error("Error while saving action bar settings: " .. tostring(result))
  end
  if not g_resources.writeFileContents(filePath, result) then
    return g_logger.error("Could not save action bar settings to " .. filePath .. ".")
  end
  return true
end

function save()
  local activeProfile = tonumber(g_settings.getNumber("profile")) or 1
  if settingsProfile ~= activeProfile then
    return false
  end

  local filePath = ensureSettingsFile()
  if not filePath or filePath == '' then
    return g_logger.error("Cannot save actionbar settings: profile settings path is unavailable.")
  end

  local status, result = pcall(function() return json.encode(settings, 2) end)
  if not status then
      return g_logger.error(
                 "Error while saving action bar settings. Data won't be saved. Details: " ..
                     result)
  end

  if result:len() > 100 * 1024 * 1024 then
      return g_logger.error(
                 "Something went wrong, file is above 100MB, won't be saved")
  end

  if not g_resources.writeFileContents(filePath, result) then
    return g_logger.error("Could not save action bar settings to " .. filePath .. ".")
  end
  return true
end

function load()
  local filePath = ensureSettingsFile()
  if not filePath or filePath == '' then
    return g_logger.error("Cannot load actionbar settings: profile settings path is unavailable.")
  end

  local loadedSuccessfully = false
  if g_resources.fileExists(filePath) then
      local status, result = pcall(function()
          return json.decode(g_resources.readFileContents(filePath))
      end)
      if not status or type(result) ~= "table" then
          g_logger.error("Error while reading action bar settings file: " .. tostring(result))
          settings = {}
      else
          settings = result
          loadedSuccessfully = true
      end
  else
      settings = {}
      loadedSuccessfully = true
  end

  if type(settings) ~= "table" then
    settings = {}
  end
  if type(settings.bars) ~= "table" then
    settings.bars = {}
  else
    settings.bars = normalizeIndexedMap(settings.bars)
  end
  if type(settings.positions) ~= "table" then
    settings.positions = {}
  else
    settings.positions = normalizeIndexedMap(settings.positions)
  end
  settingsProfile = loadedSuccessfully and (tonumber(g_settings.getNumber("profile")) or 1) or nil
end
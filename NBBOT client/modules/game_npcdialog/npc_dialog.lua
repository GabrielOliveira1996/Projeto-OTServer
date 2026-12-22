local DIALOG_OPCODE = 197
local SERVER_MENU_NPC = 'iruka'
local NPC_PORTRAITS = {
  ['iruka'] = 'iruka.png',
  ['iruka[saga 2]'] = 'iruka.png',
  ['mizuki'] = 'mizuki.png',
  ['mizuki[saga 2]'] = 'mizuki.png',
  ['mizuki1'] = 'mizuki.png'
}

local dialogWindow
local activeNpcName
local activeNpcId
local closingNpcName
local closingEvent
local pendingEvent
local recentNpcSpeech
local recentNpcSpeechEvent
local optionCommands = {}
local awaitingMenu = false
local awaitingGreeting = false
local dialogueHistory = {}
local clearOptions
local setOptionsHint
local addSpokenOptions

local function cancelEvent(event)
  if event then
    removeEvent(event)
  end
end

local function sameName(first, second)
  return first and second and first:lower() == second:lower()
end

local function sendNpcMessage(npcName, npcId, message)
  if not npcName or not npcId or not message then return end
  g_game.talkPrivate(MessageModes.NpcTo, npcName,
    '!npcdialog:' .. tostring(npcId) .. ':' .. message)
end

local function getDialogTextWidget()
  if not dialogWindow then return nil end
  return dialogWindow:recursiveGetChildById('dialogText')
end

local function appendDialogue(text)
  local textWidget = getDialogTextWidget()
  if not textWidget or not text or text == '' then return end

  if awaitingGreeting then
    dialogueHistory = {}
    awaitingGreeting = false
  end

  table.insert(dialogueHistory, text)
  textWidget:setText(table.concat(dialogueHistory, '\n\n'))
end

local function clearRecentNpcSpeech()
  recentNpcSpeech = nil
  cancelEvent(recentNpcSpeechEvent)
  recentNpcSpeechEvent = nil
end

local function appendNpcSpeech(message, mode)
  local text = message:gsub('[{}]', '')
  local isDuplicate = recentNpcSpeech and recentNpcSpeech.text == text and recentNpcSpeech.mode ~= mode and
      (recentNpcSpeech.mode == MessageModes.Say or mode == MessageModes.Say)
  if not sameName(activeNpcName, SERVER_MENU_NPC) then
    if not isDuplicate then
      clearOptions()
    end
    local optionCount = addSpokenOptions(message)
    if optionCount > 0 then
      setOptionsHint('Escolha uma opcao:')
    elseif not isDuplicate then
      setOptionsHint('Nenhuma opcao para esta fala. Voce ainda pode conversar pelo chat.')
    end
  end

  if isDuplicate then
    clearRecentNpcSpeech()
    return
  end

  clearRecentNpcSpeech()
  recentNpcSpeech = { text = text, mode = mode }
  recentNpcSpeechEvent = scheduleEvent(function()
    recentNpcSpeech = nil
    recentNpcSpeechEvent = nil
  end, 300)
  if awaitingGreeting then
    awaitingMenu = false
    cancelEvent(pendingEvent)
    pendingEvent = nil
  end
  appendDialogue(text)
end

clearOptions = function()
  optionCommands = {}
  if not dialogWindow then return end

  local optionsPanel = dialogWindow:recursiveGetChildById('optionsPanel')
  if optionsPanel then
    optionsPanel:destroyChildren()
  end
end

setOptionsHint = function(text)
  if not dialogWindow then return end

  local label = dialogWindow:recursiveGetChildById('optionsLabel')
  if label then
    label:setText(text)
  end
end

local function createDialogWindow(npcName)
  local rootPanel = modules.game_interface.getRootPanel()
  if not rootPanel then
    g_logger.error('Unable to open the NPC dialogue window: game interface is unavailable.')
    return false
  end

  dialogWindow = g_ui.loadUI('npcdialog', rootPanel)
  if not dialogWindow then
    g_logger.error('Unable to load the NPC dialogue window.')
    return false
  end

  local nameLabel = dialogWindow:recursiveGetChildById('npcNameLabel')
  if nameLabel then
    nameLabel:setText(npcName)
  end

  local portraitImage = dialogWindow:recursiveGetChildById('npcPortraitImage')
  local portraitFile = NPC_PORTRAITS[npcName:lower()]
  if portraitImage and portraitFile then
    local portraitPath = '/images/portraits/' .. portraitFile
    if g_resources.fileExists(portraitPath) then
      portraitImage:setImage(portraitPath)
    else
      g_logger.error('Missing NPC portrait: ' .. portraitPath)
    end
  end

  local textWidget = getDialogTextWidget()
  if textWidget then
    textWidget:setText('Aguardando resposta de ' .. npcName .. '...')
  end

  setOptionsHint('Aguardando opcoes de dialogo...')
  return true
end

local function splitFields(buffer)
  local fields = {}
  for field in (buffer .. '\t'):gmatch('(.-)\t') do
    table.insert(fields, field)
  end
  return fields
end

local function addOption(command, label)
  if not dialogWindow or not command or command == '' or not label or label == '' then
    return false
  end

  local commandKey = command:lower()
  if optionCommands[commandKey] then return false end

  local optionsPanel = dialogWindow:recursiveGetChildById('optionsPanel')
  if not optionsPanel then return false end

  optionCommands[commandKey] = true
  local button = g_ui.createWidget('NpcDialogOptionButton', optionsPanel)
  button:setText(label)
  button.onClick = function()
    if not activeNpcName or not activeNpcId then return end

    button:setEnabled(false)
    appendDialogue('Voce: ' .. label)
    if not sameName(activeNpcName, SERVER_MENU_NPC) then
      local buttons = optionsPanel:getChildren()
      for _, optionButton in ipairs(buttons) do
        optionButton:setEnabled(false)
      end
      setOptionsHint('Aguardando resposta...')
    end
    sendNpcMessage(activeNpcName, activeNpcId, command)
  end
  return true
end

addSpokenOptions = function(message)
  local count = 0
  for option in message:gmatch('{([^{}]+)}') do
    local command = option:match('^%s*(.-)%s*$')
    if command and command ~= '' then
      local label = command:sub(1, 1):upper() .. command:sub(2)
      if addOption(command, label) then
        count = count + 1
      end
    end
  end
  return count
end

local function onExtendedOpcode(protocol, opcode, buffer)
  if opcode ~= DIALOG_OPCODE then return end

  local fields = splitFields(buffer)
  if fields[1] ~= 'menu' or not fields[2] then return end
  if not dialogWindow or not sameName(activeNpcName, fields[2]) then return end

  awaitingMenu = false
  cancelEvent(pendingEvent)
  pendingEvent = nil
  clearOptions()

  local optionCount = 0
  for i = 3, #fields, 2 do
    if addOption(fields[i], fields[i + 1]) then
      optionCount = optionCount + 1
    end
  end

  if optionCount == 0 then
    setOptionsHint('Nao ha outras opcoes disponiveis.')
  else
    setOptionsHint('Escolha uma opcao:')
  end
end

local function onTalk(name, level, mode, message)
  if not dialogWindow or not sameName(activeNpcName, name) then return end

  if mode == MessageModes.NpcFrom or
     mode == MessageModes.NpcFromStartBlock or
     mode == MessageModes.Say then
    appendNpcSpeech(message, mode)
  end
end

local function onGameEnd()
  modules.game_npcdialog.close(false)
end

local function close(sendFarewell)
  local npcName = activeNpcName
  local npcId = activeNpcId
  activeNpcName = nil
  activeNpcId = nil
  clearRecentNpcSpeech()
  awaitingMenu = false
  awaitingGreeting = false
  dialogueHistory = {}

  cancelEvent(pendingEvent)
  pendingEvent = nil

  if dialogWindow then
    clearOptions()
    dialogWindow:destroy()
    dialogWindow = nil
  else
    optionCommands = {}
  end

  if sendFarewell and npcName and g_game.isOnline() then
    closingNpcName = npcName
    cancelEvent(closingEvent)
    closingEvent = scheduleEvent(function()
      closingNpcName = nil
      closingEvent = nil
    end, 2000)
    sendNpcMessage(npcName, npcId, 'bye')
  else
    closingNpcName = nil
    cancelEvent(closingEvent)
    closingEvent = nil
  end
end

local function start(npc)
  if not npc or not npc.isNpc or not npc:isNpc() or not npc.getName or not npc.getId or
      not npc:getName() or not npc:getId() then
    return false
  end

  local npcId = npc:getId()
  if not npcId then return false end

  if dialogWindow and sameName(activeNpcName, npc:getName()) and activeNpcId == npcId then
    dialogWindow:raise()
    return true
  end

  close(activeNpcName ~= nil)
  activeNpcName = npc:getName()
  activeNpcId = npcId
  clearRecentNpcSpeech()
  awaitingMenu = true
  awaitingGreeting = true
  dialogueHistory = {}

  if not createDialogWindow(activeNpcName) then
    activeNpcName = nil
    activeNpcId = nil
    awaitingMenu = false
    return false
  end

  pendingEvent = scheduleEvent(function()
    pendingEvent = nil
    if dialogWindow and awaitingMenu then
      awaitingMenu = false
      appendDialogue(activeNpcName .. ' nao respondeu. Aproxime-se e tente novamente.')
      setOptionsHint('Nenhuma opcao recebida.')
    end
  end, 5000)

  sendNpcMessage(activeNpcName, activeNpcId, 'hi')
  return true
end

local function isHandlingNpc(name)
  return sameName(activeNpcName, name) or sameName(closingNpcName, name)
end

local function isDialogOpen()
  return dialogWindow ~= nil and sameName(activeNpcName, SERVER_MENU_NPC)
end

function init()
  modules.game_npcdialog.start = start
  modules.game_npcdialog.close = close
  modules.game_npcdialog.isHandlingNpc = isHandlingNpc
  modules.game_npcdialog.isDialogOpen = isDialogOpen

  ProtocolGame.registerExtendedOpcode(DIALOG_OPCODE, onExtendedOpcode)
  connect(g_game, {
    onTalk = onTalk,
    onGameEnd = onGameEnd
  })
end

function terminate()
  disconnect(g_game, {
    onTalk = onTalk,
    onGameEnd = onGameEnd
  })
  ProtocolGame.unregisterExtendedOpcode(DIALOG_OPCODE)
  close(false)

  modules.game_npcdialog.start = nil
  modules.game_npcdialog.close = nil
  modules.game_npcdialog.isHandlingNpc = nil
  modules.game_npcdialog.isDialogOpen = nil
end

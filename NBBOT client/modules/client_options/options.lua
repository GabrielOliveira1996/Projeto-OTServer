local defaultOptions = {
  layout = DEFAULT_LAYOUT, -- set in init.lua
  vsync = true,
  showFps = true,
  showPing = true,
  fullscreen = false,
  classicView = not g_app.isMobile(),
  cacheMap = g_app.isMobile(),
  classicControl = not g_app.isMobile(),
  smartWalk = false,
  dash = false,
  autoChaseOverride = true,
  showStatusMessagesInConsole = true,
  showEventMessagesInConsole = true,
  showInfoMessagesInConsole = true,
  showTimestampsInConsole = true,
  showLevelsInConsole = true,
  showPrivateMessagesInConsole = true,
  showPrivateMessagesOnScreen = true,
  rightPanels = 1,
  leftPanels = g_app.isMobile() and 1 or 2,
  containerPanel = 8,
  backgroundFrameRate = 60,
  enableAudio = true,
  enableMusicSound = false,
  musicSoundVolume = 100,
  botSoundVolume = 100,
  enableLights = false,
  floorFading = 500,
  crosshair = 2,
  ambientLight = 20,
  optimizationLevel = 1,
  displayNames = true,
  displayHealth = true,
  displayMana = true,
  displayHealthOnTop = false,
  showHealthManaCircle = false,
  hidePlayerBars = false,
  highlightThingsUnderCursor = true,
  topHealtManaBar = true,
  displayText = true,
  dontStretchShrink = false,
  turnDelay = 30,
  hotkeyDelay = 30,
    
  wsadWalking = false,
  walkFirstStepDelay = 200,
  walkTurnDelay = 100,
  walkStairsDelay = 50,
  walkTeleportDelay = 200,
  walkCtrlTurnDelay = 150,

  topBar = true,

  actionbar1 = true,
  actionbar2 = false,
  actionbar3 = false,
  actionbar4 = false,
  actionbar5 = false,
  actionbar6 = false,
  actionbar7 = false,
  actionbar8 = false,
  actionbar9 = false,

  actionbarLock = false,

  profile = 1,
  
  antialiasing = true
}

local optionsWindow
local optionsButton
local optionsTabBar
local options = {}
local extraOptions = {}
local generalPanel
local interfacePanel
local consolePanel
local graphicsPanel
local audioPanel
local customPanel
local extrasPanel
local audioButton

function init()

  for k,v in pairs(defaultOptions) do
    g_settings.setDefault(k, v)
    options[k] = v
  end
  for _, v in ipairs(g_extras.getAll()) do
	  extraOptions[v] = g_extras.get(v)
    g_settings.setDefault("extras_" .. v, extraOptions[v])
  end

  optionsWindow = g_ui.displayUI('options')
  optionsWindow:hide()

  optionsTabBar = optionsWindow:getChildById('optionsTabBar')
  optionsTabBar:setContentWidget(optionsWindow:getChildById('optionsTabContent'))

  g_keyboard.bindKeyDown('Ctrl+Shift+F', function() toggleOption('fullscreen') end)
  g_keyboard.bindKeyDown('Ctrl+N', toggleDisplays)

  generalPanel = g_ui.loadUI('game')
  optionsTabBar:addTab(tr('Game'), generalPanel, '/images/optionstab/game')
  
  interfacePanel = g_ui.loadUI('interface')
  optionsTabBar:addTab(tr('Interface'), interfacePanel, '/images/optionstab/game')  

  consolePanel = g_ui.loadUI('console')
  optionsTabBar:addTab(tr('Console'), consolePanel, '/images/optionstab/console')

  graphicsPanel = g_ui.loadUI('graphics')
  optionsTabBar:addTab(tr('Graphics'), graphicsPanel, '/images/optionstab/graphics')

  audioPanel = g_ui.loadUI('audio')
  optionsTabBar:addTab(tr('Audio'), audioPanel, '/images/optionstab/audio')


  extrasPanel = g_ui.createWidget('OptionPanel')
  for _, v in ipairs(g_extras.getAll()) do
    local extrasButton = g_ui.createWidget('OptionCheckBox')
    extrasButton:setId(v)
    extrasButton:setText(g_extras.getDescription(v))
    extrasPanel:addChild(extrasButton)
  end
  if not g_game.getFeature(GameNoDebug) and not g_app.isMobile() then
    optionsTabBar:addTab(tr('Extras'), extrasPanel, '/images/optionstab/extras')
  end

  customPanel = g_ui.loadUI('custom')
  optionsTabBar:addTab(tr('Custom'), customPanel, '/images/optionstab/features')

  optionsButton = modules.client_topmenu.addLeftButton('optionsButton', tr('Options'), '/images/topbuttons/options', toggle)
  audioButton = modules.client_topmenu.addLeftButton('audioButton', tr('Audio'), '/images/topbuttons/audio', function() toggleOption('enableAudio') end)
  if g_app.isMobile() then
    audioButton:hide()
  end
  
  addEvent(function() setup() end)
  
  connect(g_game, { onGameStart = online,
                     onGameEnd = offline })                    
end

function terminate()
  disconnect(g_game, { onGameStart = online,
                     onGameEnd = offline })  

  g_keyboard.unbindKeyDown('Ctrl+Shift+F')
  g_keyboard.unbindKeyDown('Ctrl+N')
  optionsWindow:destroy()
  optionsButton:destroy()
  audioButton:destroy()
end

function setup()
  -- load options
  for k,v in pairs(defaultOptions) do
    if k == "profile" then
      options.profile = tonumber(g_settings.getNumber(k)) or 1
      local profileWidget = customPanel:recursiveGetChildById(k)
      if profileWidget then
        profileWidget:setCurrentIndex(options.profile, true)
      end
      local profileNameWidget = customPanel:recursiveGetChildById("profileName")
      if profileNameWidget then
        profileNameWidget:setText(modules.client_profiles.getProfileName(options.profile))
      end
    elseif type(v) == 'boolean' then
      setOption(k, g_settings.getBoolean(k), true, true, true)
    elseif type(v) == 'number' then
      setOption(k, g_settings.getNumber(k), true, true, true)
    elseif type(v) == 'string' then
      setOption(k, g_settings.getString(k), true, true, true)
    end
  end
  
  for _, v in ipairs(g_extras.getAll()) do
    g_extras.set(v, g_settings.getBoolean("extras_" .. v))
    local widget = extrasPanel:recursiveGetChildById(v)
    if widget then
      widget:setChecked(g_extras.get(v))
    end
  end  
  
  if g_game.isOnline() then
    online()
  end  

  options['ambientLight'] = 20
  options['light'] = true
end

function toggle()
  if optionsWindow:isVisible() then
    hide()
  else
    show()
  end
end

function show()
  optionsWindow:show()
  optionsWindow:raise()
  optionsWindow:focus()
end

function hide()
  optionsWindow:hide()

  if not g_game.isOnline() or not modules.game_interface then return end

  local gameRootPanel = modules.game_interface.getRootPanel()
  local gameMapPanel = modules.game_interface.getMapPanel()
  if not gameRootPanel or not gameRootPanel:isVisible() then return end

  gameRootPanel:focus()
  if gameMapPanel then gameMapPanel:focus() end
end

function toggleDisplays()
  if options['displayNames'] and options['displayHealth'] and options['displayMana'] then
    setOption('displayNames', false)
  elseif options['displayHealth'] then
    setOption('displayHealth', false)
    setOption('displayMana', false)
  else
    if not options['displayNames'] and not options['displayHealth'] then
      setOption('displayNames', true)
    else
      setOption('displayHealth', true)
      setOption('displayMana', true)
    end
  end
end

function toggleOption(key) 
  setOption(key, not getOption(key))
end

function setOption(key, value, force, suppressSave, suppressActionBarUpdate)
  if extraOptions[key] ~= nil then
    g_extras.set(key, value)
    g_settings.set("extras_" .. key, value)
    if key == "debugProxy" and modules.game_proxy then
      if value then
        modules.game_proxy.show()
      else
        modules.game_proxy.hide()      
      end
    end
    return
  end
  
  if modules.game_interface == nil then
    return
  end
   
  if not force and options[key] == value then return end
  local gameMapPanel = modules.game_interface.getMapPanel()

  if key == 'vsync' then
    g_window.setVerticalSync(value)
  elseif key == 'showFps' then
    modules.client_topmenu.setFpsVisible(value)
    if modules.game_stats and modules.game_stats.ui.fps then
      modules.game_stats.ui.fps:setVisible(value)
    end
  elseif key == 'showPing' then
    modules.client_topmenu.setPingVisible(value)
    if modules.game_stats and modules.game_stats.ui.ping then
      modules.game_stats.ui.ping:setVisible(value)
    end
  elseif key == 'fullscreen' then
    g_window.setFullscreen(value)
  elseif key == 'enableAudio' then
    if g_sounds ~= nil then
      g_sounds.setAudioEnabled(value)
    end
    if value then
      audioButton:setIcon('/images/topbuttons/audio')
    else
      audioButton:setIcon('/images/topbuttons/audio_mute')
    end
  elseif key == 'enableMusicSound' then
    if g_sounds ~= nil then
      g_sounds.getChannel(SoundChannels.Music):setEnabled(value)
    end
  elseif key == 'musicSoundVolume' then
    if g_sounds ~= nil then
      g_sounds.getChannel(SoundChannels.Music):setGain(value/100)
    end
    audioPanel:getChildById('musicSoundVolumeLabel'):setText(tr('Music volume: %d', value))
  elseif key == 'botSoundVolume' then
    if g_sounds ~= nil then
      g_sounds.getChannel(SoundChannels.Bot):setGain(value/100)
    end
    audioPanel:getChildById('botSoundVolumeLabel'):setText(tr('Bot sound volume: %d', value))    
  elseif key == 'showHealthManaCircle' then
    modules.game_healthinfo.healthCircle:setVisible(value)
    modules.game_healthinfo.healthCircleFront:setVisible(value)
    modules.game_healthinfo.manaCircle:setVisible(value)
    modules.game_healthinfo.manaCircleFront:setVisible(value)
  elseif key == 'backgroundFrameRate' then
    local text, v = value, value
    if value <= 0 or value >= 201 then text = 'max' v = 0 end
    graphicsPanel:getChildById('backgroundFrameRateLabel'):setText(tr('Game framerate limit: %s', text))
    g_app.setMaxFps(v)
  elseif key == 'enableLights' then
    --gameMapPanel:setDrawLights(value and options['ambientLight'] < 100)
    --graphicsPanel:getChildById('ambientLight'):setEnabled(value)
    --graphicsPanel:getChildById('ambientLightLabel'):setEnabled(value)
    gameMapPanel:setDrawLights(true)
  elseif key == 'floorFading' then
    gameMapPanel:setFloorFading(value)
    interfacePanel:getChildById('floorFadingLabel'):setText(tr('Floor fading: %s ms', value))
  elseif key == 'crosshair' then
    if value == 1 then
      gameMapPanel:setCrosshair("")    
    elseif value == 2 then
      gameMapPanel:setCrosshair("/images/crosshair/default.png")        
    elseif value == 3 then
      gameMapPanel:setCrosshair("/images/crosshair/full.png")    
    end
  elseif key == 'ambientLight' then
    --graphicsPanel:getChildById('ambientLightLabel'):setText(tr('Ambient light: %s%%', value))
    --gameMapPanel:setMinimumAmbientLight(value/100)
    --gameMapPanel:setDrawLights(options['enableLights'] and value < 100)
    gameMapPanel:setMinimumAmbientLight(0.20) -- 0.20 equivale a 20%
    gameMapPanel:setDrawLights(true)
  elseif key == 'optimizationLevel' then
    g_adaptiveRenderer.setLevel(value - 2)
  elseif key == 'displayNames' then
    gameMapPanel:setDrawNames(value)
  elseif key == 'displayHealth' then
    gameMapPanel:setDrawHealthBars(value)
  elseif key == 'displayMana' then
    gameMapPanel:setDrawManaBar(value)
  elseif key == 'displayHealthOnTop' then
    gameMapPanel:setDrawHealthBarsOnTop(value)
  elseif key == 'hidePlayerBars' then
    gameMapPanel:setDrawPlayerBars(value)
  elseif key == 'topHealtManaBar' then
    modules.game_healthinfo.healthInfoWindow:setVisible(value and g_game.isOnline())
  elseif key == 'displayText' then
    gameMapPanel:setDrawTexts(value)
  elseif key == 'dontStretchShrink' then
    addEvent(function()
      modules.game_interface.updateStretchShrink()
    end)
  elseif key == 'dash' then
    if value then
      g_game.setMaxPreWalkingSteps(2)
    else 
      g_game.setMaxPreWalkingSteps(1)    
    end
  elseif key == 'wsadWalking' then
    --if modules.game_console and modules.game_console.consoleToggleChat:isChecked() ~= value then
      --modules.game_console.consoleToggleChat:setChecked(value)
    --end
  elseif key == 'hotkeyDelay' then
    generalPanel:getChildById('hotkeyDelayLabel'):setText(tr('Hotkey delay: %s ms', value))  
  elseif key == 'walkFirstStepDelay' then
    generalPanel:getChildById('walkFirstStepDelayLabel'):setText(tr('Walk delay after first step: %s ms', value))  
  elseif key == 'walkTurnDelay' then
    generalPanel:getChildById('walkTurnDelayLabel'):setText(tr('Walk delay after turn: %s ms', value))  
  elseif key == 'walkStairsDelay' then
    generalPanel:getChildById('walkStairsDelayLabel'):setText(tr('Walk delay after floor change: %s ms', value))  
  elseif key == 'walkTeleportDelay' then
    generalPanel:getChildById('walkTeleportDelayLabel'):setText(tr('Walk delay after teleport: %s ms', value))  
  elseif key == 'walkCtrlTurnDelay' then
    generalPanel:getChildById('walkCtrlTurnDelayLabel'):setText(tr('Walk delay after ctrl turn: %s ms', value))  
  elseif key == "antialiasing" then
    g_app.setSmooth(value)
  end

  -- change value for keybind updates
  for _,panel in pairs(optionsTabBar:getTabsPanel()) do
    local widget = panel:recursiveGetChildById(key)
    if widget then
      if widget:getStyle().__class == 'UICheckBox' then
        widget:setChecked(value)
      elseif widget:getStyle().__class == 'UIScrollBar' then
        widget:setValue(value)
      elseif widget:getStyle().__class == 'UIComboBox' then
        if type(value) == "string" then
          widget:setCurrentOption(value, true)
          break
        end
        if value == nil or value < 1 then 
          value = 1
        end
        if widget.currentIndex ~= value then
          widget:setCurrentIndex(value, true)
        end
      end      
      break
    end
  end
  
  if key == "profile" and tonumber(value) then
    local oldProfile = tonumber(options.profile) or g_settings.getNumber("profile") or 1
    local newProfile = tonumber(value) or 1

    if oldProfile ~= newProfile and not suppressSave then
      modules.client_profiles.saveProfileOptions(oldProfile, options)
      if modules.game_actionbar and modules.game_actionbar.saveProfile then
        modules.game_actionbar.saveProfile(oldProfile)
      end
    end

    g_settings.set("profile", newProfile)
    options.profile = newProfile
    modules.client_profiles.onProfileChange(false, true)

    if g_game.isOnline() and modules.game_actionbar and modules.game_actionbar.refresh then
      modules.game_actionbar.refresh()
    end

    local savedOptions = modules.client_profiles.getProfileOptions(newProfile)
    if type(savedOptions) == "table" then
      for savedKey, savedValue in pairs(savedOptions) do
        if savedKey ~= "profile" then
          setOption(savedKey, savedValue, true, true)
        end
      end
    end
    g_settings.save()

    if customPanel then
      local profileNameWidget = customPanel:recursiveGetChildById("profileName")
      if profileNameWidget then
        profileNameWidget:setText(modules.client_profiles.getProfileName(newProfile))
      end
    end
  else
    g_settings.set(key, value)
    options[key] = value
    if not suppressSave then
      g_settings.save()
    end

    if not suppressSave and modules.client_profiles and modules.client_profiles.saveProfileOptions then
      local activeProfile = tonumber(g_settings.getNumber("profile")) or 1
      modules.client_profiles.saveProfileOptions(activeProfile, options)
    end
  end
  
  if key == 'classicView' or key == 'rightPanels' or key == 'leftPanels' or key == 'cacheMap' then
    modules.game_interface.refreshViewMode()    
  else
    local actionbarIndex = key:match("^actionbar([1-9])$")
    if actionbarIndex and modules.game_actionbar and not suppressActionBarUpdate and g_game.isOnline() then
      local index = tonumber(actionbarIndex)
      local currentEnabled = modules.game_actionbar.isActionBarEnabled
        and modules.game_actionbar.isActionBarEnabled(index)
      if modules.game_actionbar.setActionBarEnabled then
        if currentEnabled ~= (value == true) then
          modules.game_actionbar.setActionBarEnabled(index, value == true)
        end
      elseif modules.game_actionbar.show then
        modules.game_actionbar.show()
      end
    end
  end

  if key == 'topBar' then
    modules.game_topbar.show()
  end
end

function getOption(key)
  return options[key]
end

function applyProfile(index)
  index = tonumber(index) or g_settings.getNumber("profile") or 1
  g_settings.set("profile", index)
  options.profile = index

  local savedOptions = modules.client_profiles.getProfileOptions(index)
  if type(savedOptions) == "table" then
    for key, value in pairs(savedOptions) do
      if key ~= "profile" then
        setOption(key, value, true, true)
      end
    end
  end

  g_settings.save()
end

function saveCurrentProfile(index)
  index = tonumber(index) or tonumber(g_settings.getNumber("profile")) or 1
  if modules.client_profiles and modules.client_profiles.saveProfileOptions then
    modules.client_profiles.saveProfileOptions(index, options)
  end
  if modules.game_actionbar and modules.game_actionbar.saveProfile then
    modules.game_actionbar.saveProfile(index)
  end
  g_settings.save()
end

function addTab(name, panel, icon)
  optionsTabBar:addTab(name, panel, icon)
end

function addButton(name, func, icon)
  optionsTabBar:addButton(name, func, icon)
end

-- hide/show

function online()
  setLightOptionsVisibility(not g_game.getFeature(GameForceLight))
  g_app.setSmooth(g_settings.getBoolean("antialiasing"))
end

function offline()
  setLightOptionsVisibility(true)
  local activeProfile = tonumber(g_settings.getNumber("profile")) or 1
  if modules.client_profiles and modules.client_profiles.saveProfileOptions then
    modules.client_profiles.saveProfileOptions(activeProfile, options)
  end
  if modules.game_actionbar and modules.game_actionbar.saveProfile then
    modules.game_actionbar.saveProfile(activeProfile)
  end
  g_settings.save()
end

-- classic view

-- graphics
function setLightOptionsVisibility(value)
  --graphicsPanel:getChildById('enableLights'):setEnabled(value)
  --graphicsPanel:getChildById('ambientLightLabel'):setEnabled(value)
  --graphicsPanel:getChildById('ambientLight'):setEnabled(value)  
  --interfacePanel:getChildById('floorFading'):setEnabled(value)
  --interfacePanel:getChildById('floorFadingLabel'):setEnabled(value)
  --interfacePanel:getChildById('floorFadingLabel2'):setEnabled(value)  
end

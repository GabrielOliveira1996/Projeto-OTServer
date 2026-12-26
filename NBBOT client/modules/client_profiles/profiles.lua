local settings = {}
local profileNames = {}
local profileOptions = {}
ChangedProfile = false
local profileNamesFile = "/settings/profile_names.json"
local profileOptionsFile = "/settings/profile_options.json"

function init()
  load()

  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline
  })

end

function terminate()
  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline
  })
end

-- loads settings on character login
function online()
  ChangedProfile = false

  -- startup arguments has higher priority than settings
  local index = getProfileFromStartupArgument()
  if index then
    setProfileOption(index)
  end

  if not index then
    setProfileOption(getProfileFromSettings() or 1)
  end
end

function setProfileOption(index)
  local currentProfile = g_settings.getNumber('profile')
  currentProfile = tostring(currentProfile) 
  index = tostring(index)

  if currentProfile ~= index then
    ChangedProfile = true
    return modules.client_options.setOption('profile', index, false, true)
  end

  scheduleEvent(function()
    if modules.client_options and modules.client_options.applyProfile then
      modules.client_options.applyProfile(tonumber(index))
    end
  end, 50)

end

-- load profile number from settings
function getProfileFromSettings()
  -- settings should save per character, return if not online
  if not g_game.isOnline() then return end

  local index = g_game.getCharacterName()
  local savedData = settings[index]

  return savedData
end

-- option to launch client with hardcoded profile
function getProfileFromStartupArgument()
    local startupOptions = string.split(g_app.getStartupOptions(), " ")
    if #startupOptions < 2 then
        return false
    end

    for index, option in ipairs(startupOptions) do
        if option == "--profile" then
            local profileIndex = startupOptions[index + 1]
            if profileIndex == nil then
              return g_logger.info("Startup arguments incomplete: missing profile index.")
            end

            g_logger.info("Startup options: Forced profile: "..profileIndex)
            -- set value in options
            return profileIndex
        end
    end

    return false
end

-- returns string path ie. "/settings/1/actionbar.json"
function getSettingsFilePath(fileNameWithFormat)
  local currentProfile = g_settings.getNumber('profile')
  local profileDir = "/settings/profile_"..currentProfile

  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  if not g_resources.directoryExists(profileDir) then
    g_resources.makeDir(profileDir)
  end

  return profileDir.."/"..fileNameWithFormat
end

function getProfileName(index)
  index = tonumber(index) or g_settings.getNumber('profile')
  if index < 1 or index > 10 then
    index = 1
  end
  local name = profileNames[tostring(index)]
  if type(name) ~= "string" or name:trim() == "" then
    name = "Profile " .. index
  end
  return name
end

function getProfileNames()
  local names = {}
  for i = 1, 10 do
    names[i] = getProfileName(i)
  end
  return names
end

function setProfileName(index, name)
  index = tonumber(index)
  name = tostring(name or ""):trim()
  if not index or index < 1 or index > 10 then
    return false
  end
  if name == "" then
    name = "Profile " .. index
  end
  if name:len() > 32 then
    name = name:sub(1, 32)
  end
  profileNames[tostring(index)] = name
  return saveProfileNames()
end

function renameCurrentProfile(name)
  return setProfileName(g_settings.getNumber('profile'), name)
end

local function loadProfileNames()
  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  if not g_resources.fileExists(profileNamesFile) then
    profileNames = {}
    return
  end

  local status, result = pcall(function()
    return json.decode(g_resources.readFileContents(profileNamesFile))
  end)
  if status and type(result) == "table" then
    profileNames = result
  else
    profileNames = {}
    g_logger.error("Could not load profile names from " .. profileNamesFile .. ".")
  end
end

function saveProfileNames()
  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  local status, result = pcall(function()
    return json.encode(profileNames, 2)
  end)
  if not status then
    g_logger.error("Error while saving profile names.")
    return false
  end
  if not g_resources.writeFileContents(profileNamesFile, result) then
    g_logger.error("Could not save profile names to " .. profileNamesFile .. ".")
    return false
  end
  return true
end

function saveProfileOptions(index, options)
  index = tonumber(index)
  if not index or index < 1 or index > 10 or type(options) ~= "table" then
    return false
  end

  local snapshot = {}
  for key, value in pairs(options) do
    if key ~= "profile" and type(value) ~= "table" then
      snapshot[key] = value
    end
  end
  profileOptions[tostring(index)] = snapshot

  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  local status, result = pcall(function()
    return json.encode(profileOptions, 2)
  end)
  if not status then
    g_logger.error("Error while saving profile options.")
    return false
  end
  if not g_resources.writeFileContents(profileOptionsFile, result) then
    g_logger.error("Could not save profile options to " .. profileOptionsFile .. ".")
    return false
  end
  return true
end

function getProfileOptions(index)
  index = tonumber(index) or g_settings.getNumber("profile")
  if not index or index < 1 or index > 10 then
    index = 1
  end
  local saved = profileOptions[tostring(index)]
  return type(saved) == "table" and saved or nil
end

local function loadProfileOptions()
  if not g_resources.directoryExists("/settings/") then
    g_resources.makeDir("/settings/")
  end
  if not g_resources.fileExists(profileOptionsFile) then
    profileOptions = {}
    return
  end
  local status, result = pcall(function()
    return json.decode(g_resources.readFileContents(profileOptionsFile))
  end)
  if status and type(result) == "table" then
    profileOptions = result
  else
    profileOptions = {}
    g_logger.error("Could not load profile options from " .. profileOptionsFile .. ".")
  end
end

function copyProfile(sourceIndex, destinationIndex)
  sourceIndex = tonumber(sourceIndex)
  destinationIndex = tonumber(destinationIndex)
  if not sourceIndex or not destinationIndex or
     sourceIndex < 1 or sourceIndex > 10 or
     destinationIndex < 1 or destinationIndex > 10 then
    return false
  end

  local sourceDir = "/settings/profile_" .. sourceIndex
  local destinationDir = "/settings/profile_" .. destinationIndex
  local sourceFile = sourceDir .. "/actionbar_v2.json"

  if not g_resources.directoryExists(destinationDir) then
    g_resources.makeDir(destinationDir)
  end

  local contents = "{}"
  if g_resources.fileExists(sourceFile) then
    contents = g_resources.readFileContents(sourceFile)
  else
    g_logger.error("Could not copy profile: source action bar file is missing.")
    return false
  end
  if not g_resources.writeFileContents(destinationDir .. "/actionbar_v2.json", contents) then
    g_logger.error("Could not save copied action bar settings.")
    return false
  end

  local sourceOptions = getProfileOptions(sourceIndex)
  if type(sourceOptions) == "table" then
    local destinationOptions = {}
    for key, value in pairs(sourceOptions) do
      destinationOptions[key] = value
    end
    profileOptions[tostring(destinationIndex)] = destinationOptions
  else
    profileOptions[tostring(destinationIndex)] = {}
  end
  local status, result = pcall(function()
    return json.encode(profileOptions, 2)
  end)
  if not status then
    g_logger.error("Could not encode copied profile options: " .. tostring(result))
    return false
  end
  if not g_resources.writeFileContents(profileOptionsFile, result) then
    g_logger.error("Could not save copied profile options.")
    return false
  end
  g_settings.save()
  return true
end

function offline()
  onProfileChange(true)
end

-- profile change callback (called in options), saves settings & reloads given module configs
function onProfileChange(offline, skipActionBarReload)
  if not offline then
    if not g_game.isOnline() then return end
  -- had to apply some delay
    scheduleEvent(function()
      collectiveReload(skipActionBarReload)
    end, 100)
  end

  local currentProfile = g_settings.getNumber('profile')
  local index = g_game.getCharacterName()
  
  if index then
    settings[index] = currentProfile
    save()
  end
end

-- collection of refresh functions from different modules
function collectiveReload(skipActionBarReload)
  modules.game_topbar.refresh(true)
  if not skipActionBarReload then
    modules.game_actionbar.refresh(true)
  end
  modules.game_bot.refresh()
end

-- json handlers
function load()
  loadProfileNames()
  loadProfileOptions()
  local file = "/settings/profiles.json"
  if g_resources.fileExists(file) then
    local status, result = pcall(function()
        return json.decode(g_resources.readFileContents(file))
    end)
    if not status then
        return onError(
                   "Error while reading profiles file. To fix this problem you can delete storage.json. Details: " ..
                       result)
    end
    settings = result
  end
end

function save()
  local file = "/settings/profiles.json"
  local status, result = pcall(function() return json.encode(settings, 2) end)
  if not status then
      return onError(
                 "Error while saving profile settings. Data won't be saved. Details: " ..
                     result)
  end
  if result:len() > 100 * 1024 * 1024 then
      return onError(
                 "Something went wrong, file is above 100MB, won't be saved")
  end
  if not g_resources.writeFileContents(file, result) then
    g_logger.error("Could not save profile settings to " .. file .. ".")
    return false
  end
  return true
end
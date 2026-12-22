buttonsWindow = nil
contentsPanel = nil

local function createUtilityButton(id, description, icon, callback, index)
  local button = g_ui.createWidget('GameNavigationButton', contentsPanel.buttons)
  button:setId(id)
  button:setTooltip(description)
  button:setIcon(resolvepath(icon, 3))
  button.index = index
  button.onMouseRelease = function(widget, mousePos, mouseButton)
    if widget:containsPoint(mousePos) and mouseButton ~= MouseMidButton and mouseButton ~= MouseTouch then
      callback()
      return true
    end
  end
  button.onTouchRelease = button.onMouseRelease
  return button
end

function init()
  local rootPanel = modules.game_interface.getRootPanel()
  if not rootPanel then return end

  buttonsWindow = g_ui.loadUI('buttons', rootPanel)
  if not buttonsWindow then return end
  contentsPanel = buttonsWindow

  createUtilityButton('navigationOptionsButton', tr('Options'), '/images/topbuttons/options',
    function() modules.client_options.toggle() end, 1000000)
  createUtilityButton('navigationExitButton', tr('Exit'), '/images/topbuttons/logout',
    function() modules.game_interface.tryLogout(true) end, 1000001)
  updateOrder()
end

function terminate()
  if buttonsWindow then
    buttonsWindow:destroy()
    buttonsWindow = nil
    contentsPanel = nil
  end
end

function takeButtons(buttons)
  if not contentsPanel or not contentsPanel.buttons then return end
  for i, button in ipairs(buttons) do
    takeButton(button, true)
  end
  updateOrder()
end

function takeButton(button, dontUpdateOrder)
  if not button or not contentsPanel or not contentsPanel.buttons then return end

  button:setStyle('GameNavigationButton')
  button:setText('')
  button:setParent(contentsPanel.buttons)
  if not dontUpdateOrder then
    updateOrder()
  end
end

function updateOrder()
  if not contentsPanel or not contentsPanel.buttons then return end

  local children = contentsPanel.buttons:getChildren()
  local originalOrder = {}
  local regularButtons = {}
  local optionsButton = contentsPanel.buttons:getChildById('navigationOptionsButton')
  local exitButton = contentsPanel.buttons:getChildById('navigationExitButton')

  for i, child in ipairs(children) do
    originalOrder[child] = i
    if child ~= optionsButton and child ~= exitButton then
      table.insert(regularButtons, child)
    end
  end

  table.sort(regularButtons, function(a, b)
    local aIndex = a.index or 1000
    local bIndex = b.index or 1000
    if aIndex == bIndex then
      return originalOrder[a] < originalOrder[b]
    end
    return aIndex < bIndex
  end)

  if optionsButton then
    table.insert(regularButtons, optionsButton)
  end
  if exitButton then
    table.insert(regularButtons, exitButton)
  end

  contentsPanel.buttons:reorderChildren(regularButtons)
end

function getButton(id)
  if not contentsPanel or not contentsPanel.buttons then return nil end
  return contentsPanel.buttons:recursiveGetChildById(id)
end
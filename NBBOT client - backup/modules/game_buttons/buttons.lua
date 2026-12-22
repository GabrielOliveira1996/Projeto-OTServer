buttonsWindow = nil
contentsPanel = nil

function init()
  local rootPanel = modules.game_interface.getRootPanel()
  if not rootPanel then return end

  buttonsWindow = g_ui.loadUI('buttons', rootPanel)
  if not buttonsWindow then return end
  contentsPanel = buttonsWindow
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

  local label = button:getTooltip() or ""
  label = label:gsub("%s*%b()", ""):trim()
  button:setStyle('GameNavigationButton')
  button:setText(label)
  button:setParent(contentsPanel.buttons)
  if not dontUpdateOrder then
    updateOrder()
  end
end

function updateOrder()
   if not contentsPanel or not contentsPanel.buttons then return end

   local children = contentsPanel.buttons:getChildren()
   table.sort(children, function(a, b)
    return (a.index or 1000) < (b.index or 1000)
   end)
   contentsPanel.buttons:reorderChildren(children)
end

function getButton(id)
  if not contentsPanel or not contentsPanel.buttons then return nil end
  return contentsPanel.buttons:recursiveGetChildById(id)
end
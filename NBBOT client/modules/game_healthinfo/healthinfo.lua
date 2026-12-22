-- Health Info & Circles Logic
-- Corrigido para esconder o conjunto (cor + fundo) e evitar erros no options.lua

Icons = {}
Icons[PlayerStates.Poison] = { tooltip = tr('You are poisoned'), path = '/images/game/states/poisoned', id = 'condition_poisoned' }
Icons[PlayerStates.Burn] = { tooltip = tr('You are burning'), path = '/images/game/states/burning', id = 'condition_burning' }
Icons[PlayerStates.Energy] = { tooltip = tr('You are electrified'), path = '/images/game/states/electrified', id = 'condition_electrified' }
Icons[PlayerStates.Drunk] = { tooltip = tr('You are drunk'), path = '/images/game/states/drunk', id = 'condition_drunk' }
Icons[PlayerStates.ManaShield] = { tooltip = tr('You are protected by a magic shield'), path = '/images/game/states/magic_shield', id = 'condition_magic_shield' }
Icons[PlayerStates.Paralyze] = { tooltip = tr('You are paralysed'), path = '/images/game/states/slowed', id = 'condition_slowed' }
Icons[PlayerStates.Haste] = { tooltip = tr('You are hasted'), path = '/images/game/states/haste', id = 'condition_haste' }
Icons[PlayerStates.Swords] = { tooltip = tr('You may not logout during a fight'), path = '/images/game/states/logout_block', id = 'condition_logout_block' }
Icons[PlayerStates.Drowning] = { tooltip = tr('You are drowning'), path = '/images/game/states/drowning', id = 'condition_drowning' }
Icons[PlayerStates.Freezing] = { tooltip = tr('You are freezing'), path = '/images/game/states/freezing', id = 'condition_freezing' }
Icons[PlayerStates.Dazzled] = { tooltip = tr('You are dazzled'), path = '/images/game/states/dazzled', id = 'condition_dazzled' }
Icons[PlayerStates.Cursed] = { tooltip = tr('You are cursed'), path = '/images/game/states/cursed', id = 'condition_cursed' }
Icons[PlayerStates.PartyBuff] = { tooltip = tr('You are strengthened'), path = '/images/game/states/strengthened', id = 'condition_strengthened' }
Icons[PlayerStates.PzBlock] = { tooltip = tr('You may not logout or enter a protection zone'), path = '/images/game/states/protection_zone_block', id = 'condition_protection_zone_block' }
Icons[PlayerStates.Pz] = { tooltip = tr('You are within a protection zone'), path = '/images/game/states/protection_zone' }
Icons[PlayerStates.Bleeding] = { tooltip = tr('You are bleeding'), path = '/images/game/states/bleeding', id = 'condition_bleeding' }
Icons[PlayerStates.Hungry] = { tooltip = tr('You are hungry'), path = '/images/game/states/hungry', id = 'condition_hungry' }

-- Vari√°veis de controle de UI
healthInfoWindow = nil
healthBar = nil
manaBar = nil
soulLabel = nil
overlay = nil
healthCircleFront = nil
manaCircleFront = nil

-- REFER√äNCIAS GLOBAIS PARA O OPTIONS.LUA
topHealthBar = nil
topManaBar = nil
healthCircle = nil
manaCircle = nil
local soulBarImagePath = nil

local function setHudBar(bar, value, maximum, text)
    if not bar then return 0 end

    local fill = bar:getChildById('fill')
    local valueLabel = bar:getChildById('value')
    if valueLabel then valueLabel:setText(text) end
    if not fill then return 0 end

    value = math.max(0, tonumber(value) or 0)
    maximum = tonumber(maximum) or 0
    local percent = maximum > 0 and math.min(value / maximum, 1) or 0
    local fillWidth = math.floor(bar:getWidth() * percent + 0.5)

    if fillWidth <= 0 then
        fill:hide()
    else
        fill:show()
        fill:setImageRect({ x = 0, y = 0, width = fillWidth, height = fill:getHeight() })
    end

    return percent * 100
end

function init()
    connect(g_game, { onGameStart = onGameStart, onGameEnd = offline })
    connect(LocalPlayer, { onVocationChange = onVocationChange })

    healthInfoWindow = g_ui.loadUI('healthinfo', rootWidget)
    healthInfoWindow:hide()

    healthBar = healthInfoWindow:recursiveGetChildById('healthBar')
    manaBar = healthInfoWindow:recursiveGetChildById('manaBar')
    soulLabel = healthInfoWindow:recursiveGetChildById('soulBar')

    topHealthBar = healthBar
    topManaBar = manaBar

    overlay = g_ui.createWidget('HealthOverlay', modules.game_interface.getMapPanel())
    overlay:hide()
    
    healthCircleFront = overlay:getChildById('healthCircleFront')
    manaCircleFront = overlay:getChildById('manaCircleFront')
    healthCircle = overlay
    manaCircle = overlay

    if g_game.isOnline() then onGameStart() end
end

function terminate()
    disconnect(g_game, { onGameStart = onGameStart, onGameEnd = offline })
    disconnect(LocalPlayer, { onVocationChange = onVocationChange })

    offline()
    
    if healthInfoWindow then 
        healthInfoWindow:destroy() 
        healthInfoWindow = nil
    end
    
    if overlay then 
        overlay:destroy() 
        overlay = nil
    end
end

function onGameStart()
    local showHealthHud = modules.client_options.getOption('topHealtManaBar')
    healthInfoWindow:setVisible(showHealthHud ~= false)
    overlay:show()
    
    local localPlayer = g_game.getLocalPlayer()
    if localPlayer then
        connect(localPlayer, { 
            onHealthChange = onHealthChange, 
            onManaChange = onManaChange, 
            onStatesChange = onStatesChange, 
            onSoulChange = onSoulChange
        })
        
        onHealthChange(localPlayer, localPlayer:getHealth(), localPlayer:getMaxHealth())
        onManaChange(localPlayer, localPlayer:getMana(), localPlayer:getMaxMana())
        onStatesChange(localPlayer, localPlayer:getStates(), 0)
        onSoulChange(localPlayer, localPlayer:getSoul())
        
        local nameLabel = healthInfoWindow:getChildById('playerName')
        if nameLabel then nameLabel:setText(localPlayer:getName()) end
    end
end

function offline()
    local localPlayer = g_game.getLocalPlayer()
    if localPlayer then
        disconnect(localPlayer, { 
            onHealthChange = onHealthChange, 
            onManaChange = onManaChange, 
            onStatesChange = onStatesChange, 
            onSoulChange = onSoulChange
        })
    end
    
    if healthInfoWindow then
        healthInfoWindow:hide()
        local condPanel = healthInfoWindow:recursiveGetChildById('conditionPanel')
        if condPanel then
            condPanel:destroyChildren()
            positionConditionIcons()
        end
    end
    
    if overlay then overlay:hide() end
end

function onHealthChange(localPlayer, health, maxHealth)
    health = math.max(0, tonumber(health) or 0)
    maxHealth = math.max(0, tonumber(maxHealth) or 0)
    local healthPercent = setHudBar(healthBar, health, maxHealth,
        string.format("Vida: %d / %d", health, maxHealth))

    local healthText = healthBar and healthBar:getChildById('value')
    if healthText then
        if healthPercent > 60 then healthText:setColor("#FFFFFF")
        elseif healthPercent > 30 then healthText:setColor("#FFFF80")
        else healthText:setColor("#FF8080") end
    end

    if healthCircleFront then
        -- 1. Calculamos o percentual com seguranÁa
        local healthPercent = (maxHealth > 0) and (health / maxHealth) or 0
        healthPercent = math.min(1, math.max(0, healthPercent)) -- Garante entre 0 e 1

        -- 2. Calculamos a altura do clip (Total da imagem È 208)
        local totalHeight = 208
        local Yhppc = math.floor(totalHeight * (1 - healthPercent))
        local clipHeight = totalHeight - Yhppc

        -- 3. SEGURAN«A: Se a altura for 0 (morte), resetamos ou escondemos
        -- Isso evita que o ret‚ngulo de imagem fique "preso" em valores negativos ou nulos
        if clipHeight <= 0 then
            healthCircleFront:setImageClip({ x = 0, y = totalHeight, width = 63, height = 0 })
            healthCircleFront:setVisible(false) 
        else
            local rect = { x = 0, y = Yhppc, width = 63, height = clipHeight }
            healthCircleFront:setVisible(true)
            healthCircleFront:setImageClip(rect)
            healthCircleFront:setImageRect(rect)

            -- Ajuste de cores baseado no percentual (0 a 100)
            local hpDisplayPercent = healthPercent * 100
            if hpDisplayPercent > 92 then healthCircleFront:setImageColor("#00BC00FF")
            elseif hpDisplayPercent > 60 then healthCircleFront:setImageColor("#50A150FF")
            elseif hpDisplayPercent > 30 then healthCircleFront:setImageColor("#A1A100FF")
            elseif hpDisplayPercent > 8 then healthCircleFront:setImageColor("#BF0A0AFF")
            elseif hpDisplayPercent > 3 then healthCircleFront:setImageColor("#910F0FFF")
            else healthCircleFront:setImageColor("#850C0CFF") end
        end
    end
end

function onManaChange(localPlayer, mana, maxMana)
    mana = math.max(0, tonumber(mana) or 0)
    maxMana = math.max(0, tonumber(maxMana) or 0)
    setHudBar(manaBar, mana, maxMana,
        string.format("Chakra: %d / %d", mana, maxMana))

    if manaCircleFront then
        -- 1. Calculamos o percentual com trava de seguran√ßa
        local mpPercent = (maxMana > 0) and (mana / maxMana) or 0
        mpPercent = math.min(1, math.max(0, mpPercent)) -- Garante que fique entre 0 e 1

        -- 2. Calculamos a posi√ß√£o Y do corte
        local totalHeight = 208
        local Ymppc = math.floor(totalHeight * (1 - mpPercent))
        local clipHeight = totalHeight - Ymppc

        -- 3. O PULO DO GATO: Se a altura for 0, o OTClient buga. 
        -- Vamos garantir que se for 0, a imagem nem tente clipar ou use um valor nulo.
        if clipHeight <= 0 then
            manaCircleFront:setImageClip({ x = 0, y = totalHeight, width = 63, height = 0 })
            manaCircleFront:setVisible(false) -- Esconde o c√≠rculo se a mana for 0
        else
            local rect = { x = 0, y = Ymppc, width = 63, height = clipHeight }
            manaCircleFront:setVisible(true)
            manaCircleFront:setImageClip(rect)
            manaCircleFront:setImageRect(rect)
            manaCircleFront:setImageColor("#4444ffff")
        end
    end
end

local function canShowChakraBar(player, soul)
    if not player then return false, "", "" end

    local vocation = tonumber(player:getVocation()) or 0
    if vocation >= 1 and vocation <= 13 then
        return true, "Chakra da Natureza", "/images/hud/bar_nature_chakra_rounded"
    elseif vocation >= 48 and vocation <= 54 then
        return true, "Energia", "/images/hud/bar_energy_rounded"
    end

    local currentSoul = tonumber(soul) or tonumber(player:getSoul()) or 0
    if currentSoul > 0 then
        return true, tr('Soul'), "/images/hud/bar_energy_rounded"
    end

    return false, "", ""
end

function onSoulChange(localPlayer, soul)
    if not localPlayer or not soulLabel then return end
    
    local showBar, barName, imagePath = canShowChakraBar(localPlayer, soul)
    if showBar then
        local currentSoul = math.max(0, tonumber(soul) or localPlayer:getSoul() or 0)
        local maxSoul = 100
        local fill = soulLabel:getChildById('fill')
        if fill and soulBarImagePath ~= imagePath then
            fill:setImageSource(imagePath)
            soulBarImagePath = imagePath
        end

        soulLabel:setVisible(true)
        setHudBar(soulLabel, currentSoul, maxSoul,
            string.format("%s: %d / %d", barName, currentSoul, maxSoul))
    else
        soulLabel:setVisible(false)
    end
end

function onVocationChange(localPlayer)
    if not localPlayer then return end
    onSoulChange(localPlayer, localPlayer:getSoul())
end

function onStatesChange(localPlayer, now, old)
    if now == old then return end
    local bitsChanged = bit32.bxor(now, old)
    for i = 1, 32 do
        local pow = math.pow(2, i-1)
        if pow > bitsChanged then break end
        local bitChanged = bit32.band(bitsChanged, pow)
        if bitChanged ~= 0 then toggleIcon(bitChanged) end
    end
end

function positionConditionIcons()
    if not healthInfoWindow then return end

    local content = healthInfoWindow:recursiveGetChildById('conditionPanel')
    if not content then return end

    local iconWidth = 0
    local children = content:getChildren()
    for index, icon in ipairs(children) do
        icon:setMarginLeft(index == 1 and 0 or 2)
        iconWidth = iconWidth + icon:getWidth() + (index == 1 and 0 or 2)
    end

    content:setWidth(iconWidth)
    content:setMarginLeft(180)
end

function toggleIcon(bitChanged)
    local content = healthInfoWindow:recursiveGetChildById('conditionPanel')
    if not Icons[bitChanged] or not content then return end
    local icon = content:getChildById(Icons[bitChanged].id)
    if icon then
        icon:destroy()
    else
        icon = g_ui.createWidget('ConditionWidget', content)
        icon:setId(Icons[bitChanged].id)
        icon:setImageSource(Icons[bitChanged].path)
        icon:setTooltip(Icons[bitChanged].tooltip)
    end
    positionConditionIcons()
end
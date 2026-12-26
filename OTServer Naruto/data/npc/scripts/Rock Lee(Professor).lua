local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink()
    local npcDir = 2 -- 0: Norte, 1: Leste, 2: Sul, 3: Oeste
    if getCreatureLookDirection(getNpcCid()) ~= npcDir then
        doCreatureSetLookDirection(getNpcCid(), npcDir)
    end
    npcHandler:onThink()
end

function creatureSayCallback(cid, type, msg)
    if not npcHandler:isFocused(cid) then
        return false
    end

    local vocation = getPlayerVocation(cid)
    local rockLeeVocations = {49, 50, 51, 52}
    if msgcontains(msg, 'teach') and isInArray(rockLeeVocations, vocation) then
        doPlayerSendTextMessage(cid, 27, "To learn a jutsu, say 'learn name of the jutsu'.")
        doPlayerSendTextMessage(cid, 27, "Gaiden (Level 10)")
        doPlayerSendTextMessage(cid, 27, "Gouken (Level 10)")
        doPlayerSendTextMessage(cid, 27, "Open Gate (Level 20)")
        doPlayerSendTextMessage(cid, 27, "Close Gate (Level 20)")
        doPlayerSendTextMessage(cid, 27, "Konoha Shoufuu (Level 30)")
    end

if msgcontains(msg, 'learn gaiden') and getPlayerLevel(cid) >= 10 then
    doPlayerLearnInstantSpell(cid, "gaiden")
    doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn gouken') and getPlayerLevel(cid) >= 10 then
    doPlayerLearnInstantSpell(cid, "gouken")
    doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn open gate') and getPlayerLevel(cid) >= 20 then
    doPlayerLearnInstantSpell(cid, "open gate")
    doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn close gate') and getPlayerLevel(cid) >= 20 then
    doPlayerLearnInstantSpell(cid, "close gate")
    doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn konoha shoufuu') and getPlayerLevel(cid) >= 30 then
    doPlayerLearnInstantSpell(cid, "konoha shoufuu")
    doSendMagicEffect(getPlayerPosition(cid), 12)
end
    return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
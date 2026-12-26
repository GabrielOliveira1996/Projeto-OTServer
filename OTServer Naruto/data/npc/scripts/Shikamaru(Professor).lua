local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

function creatureSayCallback(cid, type, msg)
if not npcHandler:isFocused(cid) then
return false
end

if msgcontains(msg, 'teach') and (getPlayerVocation(cid) == 70 or getPlayerVocation(cid) == 71 or getPlayerVocation(cid) == 72 or getPlayerVocation(cid) == 73 or getPlayerVocation(cid) == 74) then
doPlayerSendTextMessage(cid, 27, "Para aprender algum jutsu fale 'learn nome do jutsu'.")
doPlayerSendTextMessage(cid, 27, "Kage Mane No Jutsu(Level 10)")
doPlayerSendTextMessage(cid, 27, "Kage Kibaku Fuuda(Level 30)")
doPlayerSendTextMessage(cid, 27, "Primeiro Treinamento(Level 30)")
doPlayerSendTextMessage(cid, 27, "Kage Koroi(Level 20)")
doPlayerSendTextMessage(cid, 27, "Kage Nui(Level 50)")
doPlayerSendTextMessage(cid, 27, "Kagefumi No Jutsu(Level 80)")
doPlayerSendTextMessage(cid, 27, "Kage Mane Rensa(Level 100)")
doPlayerSendTextMessage(cid, 27, "Kage Shibari(Level 120)")
doPlayerSendTextMessage(cid, 27, "Treinamento Shippuden(Level 90)")
doPlayerSendTextMessage(cid, 27, "Kage Tsugi(Level 150)")
doPlayerSendTextMessage(cid, 27, "Kage Kishabari No Jutsu(Level 200)")
doPlayerSendTextMessage(cid, 27, "Kage Yose(Level 250)")
doPlayerSendTextMessage(cid, 27, "Kage Mane No Yaiba(Level 250)")
doPlayerSendTextMessage(cid, 27, "Terceiro Treinamento(Level 180)")
doPlayerSendTextMessage(cid, 27, "Hokage Advisor Treinamento(Level 250)")
end

if msgcontains(msg, 'learn kage mane no jutsu') and getPlayerLevel(cid) >= 10 then
doPlayerLearnInstantSpell(cid, "kage mane no jutsu")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage kibaku fuuda') and getPlayerLevel(cid) >= 30 then
doPlayerLearnInstantSpell(cid, "kage kibaku fuuda")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'primeiro treinamento') and getPlayerVocation(cid) == 70 and getPlayerLevel(cid) >= 30 then
doPlayerSetVocation(cid, 71)
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage koroi') and getPlayerLevel(cid) >= 20 then
doPlayerLearnInstantSpell(cid, "kage koroi")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage nui') and getPlayerLevel(cid) >= 50 then
doPlayerLearnInstantSpell(cid, "kage nui")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kagefumi no jutsu') and getPlayerLevel(cid) >= 80 then
doPlayerLearnInstantSpell(cid, "kagefumi no jutsu")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn tajuu kage bunshin no jutsu') and getPlayerLevel(cid) >= 75 then
doPlayerLearnInstantSpell(cid, "tajuu kage bunshin no jutsu")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage mane rensa') and getPlayerLevel(cid) >= 100 then
doPlayerLearnInstantSpell(cid, "kage mane rensa")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage yose') and getPlayerLevel(cid) >= 250 then
doPlayerLearnInstantSpell(cid, "kage yose")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage shibari') and getPlayerLevel(cid) >= 120 then
doPlayerLearnInstantSpell(cid, "kage shibari")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'treinamento shippuden') and getPlayerVocation(cid) == 71 and getPlayerLevel(cid) >= 90 then
doPlayerSetVocation(cid, 72)
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage tsugi') and getPlayerLevel(cid) >= 150 then
doPlayerLearnInstantSpell(cid, "kage tsugi")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage kishabari no jutsu') and getPlayerLevel(cid) >= 200 then
doPlayerLearnInstantSpell(cid, "kage kishabari no jutsu")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'learn kage mane no yaiba') and getPlayerLevel(cid) >= 250 then
doPlayerLearnInstantSpell(cid, "kage mane no yaiba")
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'terceiro treinamento') and getPlayerVocation(cid) == 72 and getPlayerLevel(cid) >= 180 then
doPlayerSetVocation(cid, 73)
doSendMagicEffect(getPlayerPosition(cid), 12)
end

if msgcontains(msg, 'hokage advisor treinamento') and getPlayerVocation(cid) == 73 and getPlayerLevel(cid) >= 250 then
doPlayerSetVocation(cid, 74)
doSendMagicEffect(getPlayerPosition(cid), 12)
end
return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
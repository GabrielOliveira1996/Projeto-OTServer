-- Constantes de storage caso ainda nao estejam definidas em data/lib/
EVOLUTION_LEVEL_30  = EVOLUTION_LEVEL_30  or 45030
EVOLUTION_LEVEL_90  = EVOLUTION_LEVEL_90  or 45090
EVOLUTION_LEVEL_130 = EVOLUTION_LEVEL_130 or 45130
EVOLUTION_LEVEL_170 = EVOLUTION_LEVEL_170 or 45170
EVOLUTION_LEVEL_250 = EVOLUTION_LEVEL_250 or 45250

local EVOLUTION_CONFIG = {
    -- Naruto (Base: 1, 2, 3, 4 | Transforms: 5..13)
    {level = 90,  fromVoc = {1, 5, 6},      toVoc = 2}, -- Naruto -> Naruto Shippuden
    {level = 180, fromVoc = {2, 7, 8, 10},  toVoc = 3}, -- Naruto Shippuden -> Naruto War
    {level = 250, fromVoc = {3, 9, 11},     toVoc = 4}, -- Naruto War -> Naruto Hokage

    -- Sasuke (Base: 14, 15, 16, 17, 18 | Transforms: 19..22)
    {level = 90,  fromVoc = {14, 19, 20, 21}, toVoc = 15}, -- Sasuke -> Sasuke Shippuden
    {level = 130, fromVoc = {15, 22},         toVoc = 16}, -- Sasuke Shippuden -> Sasuke Taka Member
    {level = 180, fromVoc = 16,               toVoc = 17}, -- Sasuke Taka Member -> Sasuke War
    {level = 250, fromVoc = 17,               toVoc = 18}, -- Sasuke War -> Sasuke Sasayaki

    -- Sakura (Base: 23, 24, 25, 26, 27 | Transforms: 28..30)
    {level = 30,  fromVoc = 23,       toVoc = 24}, -- Sakura -> Sakura Kunoichi
    {level = 90,  fromVoc = 24,       toVoc = 25}, -- Sakura Kunoichi -> Sakura Shippuden
    {level = 180, fromVoc = {25, 28}, toVoc = 26}, -- Sakura Shippuden -> Sakura War
    {level = 250, fromVoc = {26, 29}, toVoc = 27}, -- Sakura War -> Sakura Shinsu

    -- Kiba (Base: 31, 32, 33, 34, 35)
    {level = 30,  fromVoc = 31, toVoc = 32}, -- Kiba -> Kiba Tracker
    {level = 90,  fromVoc = 32, toVoc = 33}, -- Kiba Tracker -> Kiba Shippuden
    {level = 180, fromVoc = 33, toVoc = 34}, -- Kiba Shippuden -> Kiba War
    {level = 250, fromVoc = 34, toVoc = 35}, -- Kiba War -> Kiba Veteran

    -- Shino (Base: 36, 37, 38, 39, 40)
    {level = 30,  fromVoc = 36, toVoc = 37}, -- Shino -> Shino Tracker
    {level = 90,  fromVoc = 37, toVoc = 38}, -- Shino Tracker -> Shino Shippuden
    {level = 180, fromVoc = 38, toVoc = 39}, -- Shino Shippuden -> Shino War
    {level = 250, fromVoc = 39, toVoc = 40}, -- Shino War -> Shino Master Of Insects

    -- Hinata (Base: 41..45 | Transforms: 46..48)
    {level = 30,  fromVoc = 41,       toVoc = 42}, -- Hinata -> Hinata Kunoichi
    {level = 90,  fromVoc = 42,       toVoc = 43}, -- Hinata Kunoichi -> Hinata Shippuden
    {level = 180, fromVoc = {43, 46}, toVoc = 44}, -- Hinata Shippuden -> Hinata War
    {level = 250, fromVoc = {44, 47}, toVoc = 45}, -- Hinata War -> Hinata Hyuuga Master

    -- Rock Lee (Base: 49, 50, 51, 52 | Transforms: 53..55)
    {level = 90,  fromVoc = {49, 53}, toVoc = 50}, -- Rock Lee -> Rock Lee Shippuden
    {level = 180, fromVoc = 50,       toVoc = 51}, -- Rock Lee Shippuden -> Rock Lee War
    {level = 250, fromVoc = {51, 54}, toVoc = 52}, -- Rock Lee War -> Rock Lee Master

    -- Neji (Base: 56, 57, 58, 59 | Transforms: 60..63)
    {level = 90,  fromVoc = {56, 60}, toVoc = 57}, -- Neji -> Neji Shippuden
    {level = 180, fromVoc = {57, 61}, toVoc = 58}, -- Neji Shippuden -> Neji War
    {level = 250, fromVoc = {58, 62}, toVoc = 59}, -- Neji War -> Neji Hyuuga Prodigy

    -- Tenten (Base: 65, 66, 67, 68, 69)
    {level = 30,  fromVoc = 65, toVoc = 66}, -- Tenten -> Tenten Weapons Apprentice
    {level = 90,  fromVoc = 66, toVoc = 67}, -- Tenten Weapons Apprentice -> Tenten Shippuden
    {level = 180, fromVoc = 67, toVoc = 68}, -- Tenten Shippuden -> Tenten War
    {level = 250, fromVoc = 68, toVoc = 69}, -- Tenten War -> Tenten Sage Tools Master

    -- Shikamaru (Base: 70, 71, 72, 73, 74)
    {level = 30,  fromVoc = 70, toVoc = 71}, -- Shikamaru -> Shikamaru Strategist
    {level = 90,  fromVoc = 71, toVoc = 72}, -- Shikamaru Strategist -> Shikamaru Shippuden
    {level = 180, fromVoc = 72, toVoc = 73}, -- Shikamaru Shippuden -> Shikamaru War
    {level = 250, fromVoc = 73, toVoc = 74}, -- Shikamaru War -> Shikamaru Hokage Advisor

    -- Chouji (Base: 75, 76, 77, 78 | Transforms: 79..82)
    {level = 90,  fromVoc = {75, 79}, toVoc = 76}, -- Chouji -> Chouji Shippuden
    {level = 180, fromVoc = {76, 80}, toVoc = 77}, -- Chouji Shippuden -> Chouji War
    {level = 250, fromVoc = {77, 81}, toVoc = 78}, -- Chouji War -> Chouji Akimichi Head

    -- Ino (Base: 83, 84, 85, 86)
    {level = 90,  fromVoc = 83, toVoc = 84}, -- Ino -> Ino Shippuden
    {level = 180, fromVoc = 84, toVoc = 85}, -- Ino Shippuden -> Ino War
    {level = 250, fromVoc = 85, toVoc = 86}, -- Ino War -> Ino Yamanaka Head

    -- Gaara (Base: 87, 88, 89, 90 | Transforms: 91..93)
    {level = 90,  fromVoc = {87, 91, 92, 93}, toVoc = 88}, -- Gaara -> Gaara Shippuden
    {level = 180, fromVoc = 88,               toVoc = 89}, -- Gaara Shippuden -> Gaara Kazekage
    {level = 250, fromVoc = 89,               toVoc = 90}, -- Gaara Kazekage -> Gaara Sand Sovereign

    -- Kankuro (Base: 94, 95, 96, 97, 98)
    {level = 30,  fromVoc = 94, toVoc = 95}, -- Kankuro -> Kankuro Puppeteer
    {level = 90,  fromVoc = 95, toVoc = 96}, -- Kankuro Puppeteer -> Kankuro Shippuden
    {level = 180, fromVoc = 96, toVoc = 97}, -- Kankuro Shippuden -> Kankuro War
    {level = 250, fromVoc = 97, toVoc = 98}, -- Kankuro War -> Kankuro Master Of Puppets

    -- Temari (Base: 99, 100, 101, 102, 103)
    {level = 30,  fromVoc = 99,  toVoc = 100},  -- Temari -> Temari Wind Adept
    {level = 90,  fromVoc = 100,  toVoc = 101}, -- Temari Wind Adept -> Temari Shippuden
    {level = 180, fromVoc = 101, toVoc = 102}, -- Temari Shippuden -> Temari War
    {level = 250, fromVoc = 102, toVoc = 103}, -- Temari War -> Temari Wind Sovereign
}

local VOCATION_OUTFITS = {
    [0]  = 14,  -- game master

    -- naruto
    [1]  = 352, -- naruto classic
    [2]  = 353, -- naruto shippuden
    [3]  = 353, -- naruto war
    [4]  = 349, -- naruto hokage

    -- sasuke
    [14] = 358, -- sasuke classic
    [15] = 359, -- sasuke shippuden
    [16] = 172, -- sasuke taka member
    [17] = 359, -- sasuke war
    [18] = 347, -- sasuke sasayaki

    -- sakura
    [23] = 387, -- sakura classic
    [24] = 50,  -- sakura kunoichi
    [25] = 69,  -- sakura shippuden
    [26] = 346, -- sakura war
    [27] = 344, -- sakura shinsu

    -- kiba
    [31] = 18,  -- kiba classic
    [32] = 386, -- kiba tracker
    [33] = 93,  -- kiba shippuden
    [34] = 25,  -- kiba war
    [35] = 92,  -- kiba veteran

    -- shino
    [36] = 174, -- shino classic
    [37] = 174, -- shino tracker
    [38] = 175, -- shino shippuden
    [39] = 175, -- shino war
    [40] = 175, -- shino master of insects

    -- hinata
    [41] = 184, -- hinata classic
    [42] = 184, -- hinata kunoichi (same base outfit)
    [43] = 185, -- hinata shippuden
    [44] = 193, -- hinata war
    [45] = 192, -- hinata hyuuga master

    -- rock lee
    [49] = 373, -- rock lee classic
    [50] = 374, -- rock lee shippuden
    [51] = 374, -- rock lee war
    [52] = 374, -- rock lee master

    -- neji (substitua pelos lookTypes do seu cliente quando quiser)
    [56] = 57, -- neji
    [57] = 68, -- neji shippuden
    [58] = 171, -- neji war
    [59] = 171, -- neji hyuuga prodigy

    -- tenten
    [65] = 190, -- tenten
    [66] = 390, -- tenten weapons apprentice
    [67] = 191, -- tenten shippuden
    [68] = 191, -- tenten war
    [69] = 191, -- tenten sage tools master

    -- shikamaru
    [70] = 6, -- shikamaru
    [71] = 388, -- shikamaru strategist
    [72] = 5, -- shikamaru shippuden
    [73] = 5, -- shikamaru war
    [74] = 5, -- shikamaru hokage advisor

    -- chouji
    [75] = 180, -- chouji
    [76] = 181, -- chouji shippuden
    [77] = 181, -- chouji war
    [78] = 181, -- chouji akimichi head

    -- ino
    [83] = 176, -- ino
    [84] = 177, -- ino shippuden
    [85] = 177, -- ino war
    [86] = 177, -- ino yamanaka head

    -- gaara
    [87] = 8, -- gaara
    [88] = 59, -- gaara shippuden
    [89] = 162, -- gaara kazekage
    [90] = 162, -- gaara sand sovereign

    -- kankuro
    [94] = 4, -- kankuro
    [95] = 385, -- kankuro puppeteer
    [96] = 163, -- kankuro shippuden
    [97] = 163, -- kankuro war
    [98] = 163, -- kankuro master of puppets

    -- temari
    [99]  = 389, -- temari
    [100]  = 389, -- temari wind adept
    [101] = 389, -- temari shippuden
    [102] = 173, -- temari war
    [103] = 173, -- temari wind sovereign
}

local VOCATION_BONUS = {
    -- naruto
    ["Naruto Shippuden"]            = {hp = 400, mp = 400, storage = EVOLUTION_LEVEL_90},
    ["Naruto War"]                  = {hp = 750, mp = 750, storage = EVOLUTION_LEVEL_170},
    ["Naruto Hokage"]               = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- sasuke
    ["Sasuke Shippuden"]            = {hp = 325, mp = 325, storage = EVOLUTION_LEVEL_90},
    ["Sasuke Taka Member"]          = {hp = 325, mp = 325, storage = EVOLUTION_LEVEL_130},
    ["Sasuke War"]                  = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Sasuke Sasayaki"]             = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- sakura
    ["Sakura Kunoichi"]             = {hp = 150, mp = 150, storage = EVOLUTION_LEVEL_30},
    ["Sakura Shippuden"]            = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_90},
    ["Sakura War"]                  = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Sakura Shinsu"]               = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- kiba
    ["Kiba Tracker"]                = {hp = 150, mp = 150, storage = EVOLUTION_LEVEL_30},
    ["Kiba Shippuden"]              = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_90},
    ["Kiba War"]                    = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Kiba Veteran"]                = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- shino
    ["Shino Tracker"]               = {hp = 150, mp = 150, storage = EVOLUTION_LEVEL_30},
    ["Shino Shippuden"]             = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_90},
    ["Shino War"]                   = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Shino Master Of Insects"]     = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- hinata
    ["Hinata Kunoichi"]             = {hp = 150, mp = 150, storage = EVOLUTION_LEVEL_30},
    ["Hinata Shippuden"]            = {hp = 400, mp = 400, storage = EVOLUTION_LEVEL_90},
    ["Hinata War"]                  = {hp = 750, mp = 750, storage = EVOLUTION_LEVEL_170},
    ["Hinata Hyuuga Master"]        = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- rock lee
    ["Rock Lee Shippuden"]          = {hp = 500, mp = 0,   storage = EVOLUTION_LEVEL_90},
    ["Rock Lee War"]                = {hp = 500, mp = 0,   storage = EVOLUTION_LEVEL_170},
    ["Rock Lee Master"]             = {hp = 500, mp = 0,   storage = EVOLUTION_LEVEL_250},

    -- neji
    ["Neji Shippuden"]              = {hp = 400, mp = 400, storage = EVOLUTION_LEVEL_90},
    ["Neji War"]                    = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Neji Hyuuga Prodigy"]         = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- tenten
    ["Tenten Weapons Apprentice"]   = {hp = 150, mp = 150, storage = EVOLUTION_LEVEL_30},
    ["Tenten Shippuden"]            = {hp = 450, mp = 450, storage = EVOLUTION_LEVEL_90},
    ["Tenten War"]                  = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_170},
    ["Tenten Sage Tools Master"]    = {hp = 500, mp = 500, storage = EVOLUTION_LEVEL_250},

    -- shikamaru
    ["Shikamaru Strategist"]        = {hp = 120, mp = 180, storage = EVOLUTION_LEVEL_30},
    ["Shikamaru Shippuden"]         = {hp = 300, mp = 600, storage = EVOLUTION_LEVEL_90},
    ["Shikamaru War"]               = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_170},
    ["Shikamaru Hokage Advisor"]    = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_250},

    -- chouji
    ["Chouji Shippuden"]            = {hp = 550, mp = 250, storage = EVOLUTION_LEVEL_90},
    ["Chouji War"]                  = {hp = 650, mp = 350, storage = EVOLUTION_LEVEL_170},
    ["Chouji Akimichi Head"]        = {hp = 650, mp = 350, storage = EVOLUTION_LEVEL_250},

    -- ino
    ["Ino Shippuden"]               = {hp = 300, mp = 600, storage = EVOLUTION_LEVEL_90},
    ["Ino War"]                     = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_170},
    ["Ino Yamanaka Head"]           = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_250},

    -- gaara
    ["Gaara Shippuden"]             = {hp = 250, mp = 650, storage = EVOLUTION_LEVEL_90},
    ["Gaara Kazekage"]              = {hp = 300, mp = 700, storage = EVOLUTION_LEVEL_170},
    ["Gaara Sand Sovereign"]        = {hp = 300, mp = 700, storage = EVOLUTION_LEVEL_250},

    -- kankuro
    ["Kankuro Puppeteer"]           = {hp = 120, mp = 180, storage = EVOLUTION_LEVEL_30},
    ["Kankuro Shippuden"]           = {hp = 300, mp = 600, storage = EVOLUTION_LEVEL_90},
    ["Kankuro War"]                 = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_170},
    ["Kankuro Master Of Puppets"]   = {hp = 350, mp = 650, storage = EVOLUTION_LEVEL_250},

    -- temari
    ["Temari Wind Adept"]           = {hp = 130, mp = 170, storage = EVOLUTION_LEVEL_30},
    ["Temari Shippuden"]            = {hp = 350, mp = 550, storage = EVOLUTION_LEVEL_90},
    ["Temari War"]                  = {hp = 400, mp = 600, storage = EVOLUTION_LEVEL_170},
    ["Temari Wind Sovereign"]       = {hp = 400, mp = 600, storage = EVOLUTION_LEVEL_250},
}

function onAdvance(cid, skill, oldLevel, newLevel)
    if skill ~= SKILL__LEVEL then return true end

    local pVoc = getPlayerVocation(cid)

    for _, evo in ipairs(EVOLUTION_CONFIG) do
        local matchVocation = false

        if type(evo.fromVoc) == "table" then
            if isInArray(evo.fromVoc, pVoc) then
                matchVocation = true
            end
        elseif pVoc == evo.fromVoc then
            matchVocation = true
        end

        if newLevel >= evo.level and matchVocation then
            doPlayerSetVocation(cid, evo.toVoc)
            local newVocName = getPlayerVocationName(cid)

            local newLookType = VOCATION_OUTFITS[evo.toVoc]
            if newLookType then
                local currentOutfit = getCreatureOutfit(cid)
                currentOutfit.lookType = newLookType
                doCreatureChangeOutfit(cid, currentOutfit)
            end

            local bonus = VOCATION_BONUS[newVocName]
            if bonus and bonus.storage and getPlayerStorageValue(cid, bonus.storage) < 1 then
                setCreatureMaxHealth(cid, getCreatureMaxHealth(cid) + bonus.hp)
                setCreatureMaxMana(cid, getCreatureMaxMana(cid) + bonus.mp)
                doCreatureAddHealth(cid, bonus.hp)
                doCreatureAddMana(cid, bonus.mp)
                setPlayerStorageValue(cid, bonus.storage, 1)
            end

            doSendMagicEffect(getThingPos(cid), 13)
            doCreatureSay(cid, newVocName .. "!", TALKTYPE_ORANGE_1)
            doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, "Você evoluiu para " .. newVocName .. "!")

            break
        end
    end

    return true
end
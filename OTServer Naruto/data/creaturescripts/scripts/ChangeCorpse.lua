function onLogin(cid)
    registerCreatureEvent(cid, "ChangeCorpse")
return true
end

function onDeath(cid, corpse, deathList)
    local voc = {
        [1] = 2806, --- naruto classic
        [2] = 2807, --- naruto shippuden 
        [3] = 2807, --- naruto war
        [4] = 2808, --- naruto kage
        [5] = 2806, --- naruto classic kyuubi 1
        [6] = 2806, --- naruto classic kyuubi 2
        [7] = 2806, --- naruto classic kyuubi 3
        [8] = 2807, --- naruto shippuden kyuubi 3
        [9] = 2807, --- naruto shippuden kyuubi 4
        [10] = 2807, --- naruto shippuden kyuubi 3
        [11] = 2807, --- naruto shippuden sanin mode
        [12] = 2807, --- naruto shippuden kyuubi sanin mode
        [13] = 2808, --- naruto kage kyuubi sanin mode
        [14] = 2808, --- naruto baryon mode

        [15] = 2809, --- sasuke classic
        [16] = 2810, --- sasuke shippuden
        [17] = 2811, --- sasuke taka member
        [18] = 2810, --- sasuke war
        [19] = 2844, --- sasuke sasayaki (falta adicionar)
        [20] = 2809, --- sasuke classic cursed 1
        [21] = 2809, --- sasuke classic cursed 2
        [22] = 2809, --- sasuke classic cursed 3
        [23] = 2810, --- sasuke shippuden cursed 3

        [24] = 2813, --- sakura classic
        [25] = 2814, --- sakura kunoichi
        [26] = 2815, --- sakura shippuden
        [27] = 2821, --- sakura war (falta adicionar)
        [28] = 2822, --- sakura shinsu (falta adicionar)
        [29] = 2814, --- sakura kunoichi iryou hei
        [30] = 2815, --- sakura shippuden iryou hei
        [31] = 2835, --- sakura war iryou hei (falta adicionar)
        [32] = 2835, --- sakura shinsu iryou hei (falta adicionar)

        [33] = 2845, --- kiba classic
        [34] = 2809, --- kiba tracker (falta adicionar)
        [35] = 2810, --- kiba shippuden (falta adicionar)
        [36] = 2811, --- kiba war (falta adicionar)
        [37] = 2806, --- kiba veteran (falta adicionar)

        [38] = 2806, --- 
        [39] = 2807, --- 
        [40] = 2807, --- 

        [41] = 2836, --- rock lee
        [43] = 2836, --- rock lee
        [44] = 2837, --- rock lee
        [45] = 2837, --- rock lee

        [46] = 2828, --- ino
        [47] = 2828, --- ino
        [48] = 2829, --- ino
        [49] = 2829, --- ino

        [50] = 2826, --- chouji
        [51] = 2826, --- chouji
        [52] = 2827, --- chouji 4323 -- mudar
        [53] = 2827, --- chouji 4323 -- mudar

        [54] = 2841, --- hinata
        [55] = 2841, --- hinata
        [56] = 2842, --- hinata
        [57] = 2842, --- hinata

        [58] = 2847, --- sai
        [59] = 2847, --- sai
        [60] = 2848, --- sai
        [61] = 2848, --- sai

        [62] = 2809,  --- cursed two
        [63] = 2809, --- cursed three
        [64] = 2810, --- cursed four
       
        [65] = 2806, --- kyuubi form one
        [66] = 2806, --- kyuubi two
        [67] = 2806, --- kyuubi three
        [68] = 2807, --- kyuubi four
        
        [69] = 6023, --- vazio

        [70] = 2814, --- haruno power

        [71] = 2836, --- gate one
        [72] = 2836, --- gate two
        [73] = 2836, --- gate three
        [74] = 2837, --- gate four

        [75] = 2816, --- shukaku one
        [76] = 2816, --- shukaku two

        [77] = 2838, --- tenten
        [78] = 2839, --- tenten
        [79] = 2840, --- tenten
        [80] = 2840, --- tenten

        [81] = 2847, --- sai cumulated

        [82] = 2808, --- sage mode

        [83] = 2837, --- gate seven
 
        [84] = 2816, --- shukaku form three
        [85] = 2945, --- vazio

        [86] = 2945, --- vazio
        [87] = 2945, --- vazio
        [88] = 2945, --- vazio
        [89] = 2945, --- vazio

        [90] = 2820, --- vazio
        [91] = 2820, --- vazio
        [92] = 2945, --- vazio
        [93] = 2809, --- cursed one

        [96] = 2834, --- neji cumulated

        [99] = 2815, --- sakura shippuden cumulated
        [100] = 2815, --- sakura strong cumulated

        [101] = 2835, --- neji shippuden cumulated
        [102] = 2835, --- neji strong cumulated
        [103] = 2883, --- minato
        [103] = 2884, --- minato train
        [104] = 2885, --- minato shippuden
        [105] = 2886 --- minato yondaime
    }

    local newCorpse = voc[getPlayerVocation(cid)]
    if newCorpse and newCorpse ~= corpse.itemid then
        addEvent(function (pos, newId, oldId)
            local corpse = getTileItemById(pos, oldId)
            if corpse.uid <= 1 then return end
            doTransformItem(corpse.uid, newId)
            doDecayItem(corpse.uid)
            end, 1, getThingPos(cid), newCorpse, corpse.itemid)
    end

return true
end
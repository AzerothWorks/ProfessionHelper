ProfessionHelper = ProfessionHelper or {}
local A=ProfessionHelper
local tr=A.L
A.version="0.2.1"
A.source="https://www.wow-professions.com/forever"
A.sourceDate="2026-12-22"
A.items={
 [2835]="Rough Stone",[2836]="Coarse Stone",[2838]="Heavy Stone",[7912]="Solid Stone",[12365]="Dense Stone",
 [2770]="Copper Ore",[2840]="Copper Bar",[2771]="Tin Ore",[3576]="Tin Bar",[2775]="Silver Ore",[2842]="Silver Bar",
 [2772]="Iron Ore",[3575]="Iron Bar",[3857]="Coal",[3859]="Steel Bar",[2776]="Gold Ore",[3577]="Gold Bar",
 [3858]="Mithril Ore",[3860]="Mithril Bar",[10620]="Thorium Ore",[12359]="Thorium Bar",[2841]="Bronze Bar",
 [2589]="Linen Cloth",[4338]="Mageweave Cloth",[14047]="Runecloth",[2880]="Weak Flux",[5956]="Blacksmith Hammer",
 [4357]="Rough Blasting Powder",[4359]="Handful of Copper Bolts",[6219]="Arclight Spanner",[4360]="Rough Copper Bomb",
 [4364]="Coarse Blasting Powder",[4365]="Coarse Dynamite",[4404]="Silver Contact",[4371]="Bronze Tube",
 [4377]="Heavy Blasting Powder",[4380]="Big Bronze Bomb",[10558]="Gold Power Core",[4389]="Gyrochronatom",
 [10505]="Solid Blasting Powder",[10498]="Gyromatic Micro-Adjustor",[10559]="Mithril Tube",
 [10560]="Unstable Trigger",[10561]="Mithril Casing",[10562]="Hi-Explosive Bomb",[15992]="Dense Blasting Powder",
 [10513]="Mithril Gyro-Shot",[15994]="Thorium Widget",[15997]="Thorium Shells",[16000]="Thorium Tube",
 [16042]="Schematic: Thorium Widget",[16051]="Schematic: Thorium Shells",[16047]="Schematic: Thorium Tube",
}
A.vendor={[2880]=true,[5956]=true,[3857]=true,[16042]=true,[16047]=true}
A.vendorPrice={[2880]=100,[5956]=18,[3857]=500,[16042]=12000,[16047]=16000}
A.smelts={
 [2840]={spell=2657,skill=25,out=1,inputs={{2770,1}}},
 [3576]={spell=3304,skill=65,out=1,inputs={{2771,1}}},
 [2842]={spell=2658,skill=75,out=1,inputs={{2775,1}}},
 [3575]={spell=3307,skill=125,out=1,inputs={{2772,1}}},
 [3577]={spell=3308,skill=155,out=1,inputs={{2776,1}}},
 [3860]={spell=10097,skill=175,out=1,inputs={{3858,1}}},
 [12359]={spell=16153,skill=250,out=1,inputs={{10620,1}}},
 [2841]={spell=2659,skill=65,out=2,inputs={{2840,1},{3576,1}}},
 [3859]={spell=3569,skill=165,out=1,inputs={{3575,1},{3857,1}}},
}
A.finalChoices={"shells","tube"}
A.finalLabels={shells=tr("Thorium Shells (AH)"),tube=tr("Thorium Tube (NPC)")}
-- All batches count casts. Output multiplier is independent of skill gains.
local function add(s,key,lo,hi,qty,id,spell,mats,stock,out,extra)
 local t={key=key,lo=lo,hi=hi,qty=qty,name=A.items[id],spell=spell,mats=mats,output=id,stock=stock,out=out or 1}
 for k,v in pairs(extra or {}) do t[k]=v end
 if stock then t.note=t.note or tr("Keep components for later steps.") end
 s[#s+1]=t
end
function A.EngineeringSteps(settings)
 local s={}
 local function a(...) add(s,...) end
 a("rough",1,35,56,4357,3918,{{2835,1}},true)
 a("bolts",35,55,28,4359,3922,{{2840,1}},true)
 a("spanner",55,56,1,6219,7430,{{2840,6}},true,1,{tool=true,note=tr("Keep your tool.")})
 a("copperbomb",55,75,28,4360,3923,{{2840,1},{4359,1},{4357,2},{2589,1}})
 a("coarse",75,93,27,4364,3929,{{2836,1}},true)
 a("dynamite",93,97,9,4365,3931,{{4364,3},{2589,1}})
 a("silver",97,105,10,4404,3973,{{2842,1}},true,5)
 a("bronzetube",105,125,27,4371,3938,{{2841,2},{2880,1}})
 a("heavy",125,145,(settings.target or 300)<=150 and 36 or 98,4377,3945,{{2838,1}},true)
 a("bronze1",145,150,(settings.target or 300)<=150 and 12 or 7,4380,3950,{{4377,2},{2841,3},{4404,1}})
 a("bronze2",150,170,42,4380,3950,{{4377,2},{2841,3},{4404,1}})
 a("core",170,175,3,10558,12584,{{3577,1}},true,3)
 a("gyro1",170,175,5,4389,3961,{{3575,1},{10558,1}})
 a("solid",175,193,69,10505,12585,{{7912,2}},true)
 a("micro",193,195,1,10498,12590,{{3859,4}},true,1,{tool=true,note=tr("Keep your tool.")})
 a("gyro2",193,195,4,4389,3961,{{3575,1},{10558,1}})
 a("mithriltube",195,200,6,10559,12589,{{3860,3}},false,1,{note=tr("Optionally keep 6 for Gnomish specialization.")})
 a("trigger",200,215,21,10560,12591,{{3860,1},{4338,1},{10505,1}},true)
 a("casing",215,238,40,10561,12599,{{3860,3}},true)
 a("hibomb",238,250,20,10562,12619,{{10561,2},{10560,1},{10505,2}})
 a("dense",250,260,15,15992,19788,{{12365,2}},true)
 a("gyroshot",250,260,4,10513,12621,{{3860,2},{10505,2}})
 a("widget",260,285,27,15994,19791,{{12359,3},{14047,1}},false,1,{schematic=16042,note=tr("Sovik / Gearcutter Cogspinner sells this schematic.")})
 if settings.final=="tube" then
  a("thoriumtube",285,300,16,16000,19795,{{12359,6}},false,1,{schematic=16047,note=tr("Xizzer Fizzbolt in Winterspring. Bind on pickup.")})
 else
  a("shells",285,300,15,15997,19800,{{12359,2},{15992,1}},false,1,{schematic=16051,note=tr("Find the schematic on the AH. Choose Thorium Tube if expensive.")})
 end
 return s
end

-- Existing BlacksmithHelper profile
local bsItems = {
    [2835]="Rough Stone", [2836]="Coarse Stone", [2838]="Heavy Stone",
    [7912]="Solid Stone", [12365]="Dense Stone", [2842]="Silver Bar",
    [2841]="Bronze Bar", [3575]="Iron Bar", [3859]="Steel Bar",
    [3860]="Mithril Bar", [12359]="Thorium Bar", [2605]="Green Dye",
    [4234]="Heavy Leather", [3864]="Citrine", [4338]="Mageweave Cloth",
    [4304]="Thick Leather", [7971]="Black Pearl", [1210]="Shadowgem",
    [7910]="Star Ruby", [7909]="Aquamarine", [1705]="Lesser Moonstone",
    [1206]="Moss Agate", [7075]="Core of Earth", [11184]="Blue Power Crystal",
    [11186]="Red Power Crystal", [11185]="Green Power Crystal",
    [11188]="Yellow Power Crystal", [7077]="Heart of Fire", [8170]="Rugged Leather",
    [3470]="Rough Grinding Stone", [3478]="Coarse Grinding Stone",
    [3486]="Heavy Grinding Stone", [7966]="Solid Grinding Stone",
    [2770]="Copper Ore", [2840]="Copper Bar", [2771]="Tin Ore", [3576]="Tin Bar",
    [2775]="Silver Ore", [2772]="Iron Ore", [3857]="Coal",
    [3858]="Mithril Ore", [10620]="Thorium Ore",
}
for id,name in pairs(bsItems) do A.items[id]=name end
A.vendor[2605]=true A.vendorPrice[2605]=100
A.grinding = {
    [3470]={raw=2835, cost=2}, [3478]={raw=2836, cost=2},
    [3486]={raw=2838, cost=3}, [7966]={raw=7912, cost=4},
}
-- Minimum mining skill on Forever. Each simple ore produces one bar.
-- A bronze batch produces TWO bars, not one.
A.mithrilChoices = {"heavy", "spurs"}
A.mithrilLabels = {heavy=tr("Heavy Mithril"), spurs=tr("Mithril Spurs (AH-plan)")}
A.middleChoices = {"imperial", "rapier", "hammer", "thoriumbracers", "thoriumbelt"}
A.middleLabels = {
    imperial=tr("Imperial Plate (quest)"), rapier=tr("Dazzling Mithril Rapier (AH)"),
    hammer=tr("Runed Mithril Hammer (AH)"), thoriumbracers=tr("Thorium Bracers (AH)"),
    thoriumbelt=tr("Thorium Belt (AH)"),
}
A.bsFinalChoices = {"imperial", "thorium", "radiant"}
A.bsFinalLabels = {imperial=tr("Imperial Plate (quest)"), thorium=tr("Thorium Leggings (AH)"), radiant=tr("Radiant Boots + Leggings (AH)")}

local function step(key, lo, hi, qty, name, spell, mats, note, output, unlock)
    return {key=key, lo=lo, hi=hi, qty=qty, name=name, spell=spell,
        mats=mats, note=note, output=output, unlock=unlock}
end
function A.BlacksmithSteps(settings)
    local s = {}
    local function add(...) s[#s+1]=step(...) end
    add("roughsharp",1,25,30,"Rough Sharpening Stone",2660,{{2835,1}})
    add("roughgrind",25,75,84,"Rough Grinding Stone",3320,{{2835,2}},nil,3470)
    add("coarsegrind",75,84,60,"Coarse Grinding Stone",3326,{{2836,2}},tr("Keep these for upcoming bronze recipes."),3478)
    add("bronzelegs",84,95,11,"Rough Bronze Leggings",2668,{{2841,6}})
    add("bronzebracer1",95,100,5,"Patterned Bronze Bracers",2672,{{2841,5},{3478,2}})
    add("heavygrind",100,115,30,"Heavy Grinding Stone",3337,{{2838,3}},tr("Keep these for Golden Scale Bracers."),3486)
    add("bronzebracer2",115,126,11,"Patterned Bronze Bracers",2672,{{2841,5},{3478,2}})
    add("silverboots",126,136,10,"Silvered Bronze Boots",3331,{{2841,6},{2842,1},{3478,2}})
    add("silvergloves",136,140,4,"Silvered Bronze Gauntlets",3333,{{2841,8},{2842,1},{3478,2}})
    add("greeniron",140,175,40,"Green Iron Bracers",3501,{{3575,6},{2605,1}},tr("Expert trainer: your faction's Expert blacksmith. Green Dye from Leatherworking Supplies."))
    if settings.mithril == "spurs" then
        add("solidgrind_spurs",175,185,129,"Solid Grinding Stone",9920,{{7912,4}},tr("Prepare for all Mithril Spurs. You need the AH plan at skill 210."),7966)
    else
        add("solidgrind",175,180,8,"Solid Grinding Stone",9920,{{7912,4}},tr("Keep these for upcoming mithril recipes."),7966)
        add("solidsharp",180,185,28,"Solid Sharpening Stone",9918,{{7912,1}})
    end
    add("goldenbracers",185,195,15,"Golden Scale Bracers",7223,{{3859,5},{3486,2}})
    add("mithrilpants",195,210,17,"Mithril Plate Pants",9931,{{3860,12}})
    if settings.mithril == "spurs" then
        add("spurs1",210,225,15,"Mithril Spurs",9964,{{3860,4},{7966,3}},tr("Requires Plans: Mithril Spurs. Artisan and later recipes: Brikk Keencraft in Booty Bay."))
    else
        add("mithrilaxe",210,215,6,"Heavy Mithril Axe",9993,{{3860,12},{3864,2},{7966,1},{4234,4}})
        add("mithrilcoif",215,225,10,"Mithril Coif",9961,{{3860,10},{4338,6}},tr("Learned from Brikk Keencraft in Booty Bay."))
    end
    add("densesharp",225,235,16,"Dense Sharpening Stone",16641,{{12365,1}},tr("Learn Artisan from Brikk Keencraft before skill 225."))
    local middleStart
    if settings.mithril == "spurs" then
        add("spurs2",235,245,28,"Mithril Spurs",9964,{{3860,4},{7966,3}})
        middleStart=245
    else
        if settings.boots then
            add("mithrilboots",235,240,11,"Heavy Mithril Boots",9968,{{3860,14},{4304,4}})
        else
            add("blackmace",235,240,9,"Big Black Mace",10001,{{3860,16},{7971,1},{1210,4},{7966,1},{4304,2}})
        end
        middleStart=240
    end
    local middle = settings.middle or "imperial"
    if middle == "imperial" then
        if middleStart == 240 then
            add("imperialbelt",240,245,5,"Imperial Plate Belt",16647,{{12359,22},{8170,6},{7909,1}},tr("Quest from Derotain Mudsipper in Tanaris. Requires level 50."),nil,{quest=7653,cost=20})
        end
        add("imperialbracers",245,270,27,"Imperial Plate Bracers",16649,{{12359,20},{7910,1}},tr("Quest in Tanaris. Requires level 50. Open the profession to record learned plans."),nil,{quest=7655,cost=20})
    else
        local extra = middleStart==240 and 5 or 0
        if middle=="rapier" then
            add("rapier",middleStart,255,21+(extra>0 and 6 or 0),"Dazzling Mithril Rapier",10005,{{3860,14},{7909,1},{1705,2},{1206,2},{7966,1},{4338,2}},tr("Requires an AH plan."))
        elseif middle=="hammer" then
            add("hammer",middleStart,255,15+extra,"Runed Mithril Hammer",10009,{{3860,18},{7075,2},{7966,1},{4304,4}},tr("Requires an AH plan."))
        elseif middle=="thoriumbracers" then
            add("thoriumbracers",middleStart,255,12+extra,"Thorium Bracers",16644,{{12359,12},{11184,4}},tr("Requires an AH plan."))
        else
            add("thoriumbelt",middleStart,255,16+extra,"Thorium Belt",16643,{{12359,12},{11186,4}},tr("Requires an AH plan."))
        end
        if settings.under50 == "boots" then
            add("thoriumboots",255,270,15,"Thorium Boots",16652,{{12359,20},{8170,8},{11185,4}},tr("Alternative below level 50. Requires an AH plan."))
        elseif settings.under50 == "helm" then
            add("thoriumhelm",255,270,15,"Thorium Helm",16653,{{12359,24},{7910,1},{11188,4}},tr("Alternative below level 50. Requires an AH plan."))
        else
            add("imperialbracers",255,270,17,"Imperial Plate Bracers",16649,{{12359,20},{7910,1}},tr("Quest in Tanaris. Requires level 50."),nil,{quest=7655,cost=20})
        end
    end
    if settings.final == "radiant" then
        add("radiantboots",270,290,22,"Radiant Boots",16656,{{12359,14},{7077,4}},tr("Requires an AH plan."))
        add("radiantlegs",290,300,10,"Radiant Leggings",16725,{{12359,20},{7077,4}},tr("Requires an AH plan."))
    elseif settings.final == "thorium" then
        add("bracers275",270,275,settings.safe and 11 or 8,"Imperial Plate Bracers",16649,{{12359,20},{7910,1}},tr("Guide estimate is 8–11. Choose reserve for 11."),nil,{quest=7655,cost=20})
        add("thoriumlegs",275,300,27,"Thorium Leggings",16662,{{12359,26},{11186,4}},tr("Requires an AH plan."))
    else
        add("imperialboots",270,290,20,"Imperial Plate Boots",16657,{{12359,34},{7910,1},{7909,1}},tr("Quest in Tanaris. Requires level 50."),nil,{quest=7654,cost=40})
        add("imperiallegs",290,300,10,"Imperial Plate Leggings",16730,{{12359,44},{7910,2}},tr("Quest in Tanaris. Requires level 50."),nil,{quest=7658,cost=60})
    end
    return s
end

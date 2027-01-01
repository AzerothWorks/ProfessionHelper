local A=ProfessionHelper
local tr=A.L
-- Data below are game recipe facts, not reproduced guide prose.
local function items(t) for id,n in pairs(t) do A.items[id]=n end end
items({
 [765]="Silverleaf",[2447]="Peacebloom",[2449]="Earthroot",[785]="Mageroyal",[2450]="Briarthorn",[3820]="Stranglekelp",[6359]="Firefin Snapper",[6371]="Fire Oil",[2453]="Bruiseweed",[3356]="Kingsblood",[3357]="Liferoot",[3358]="Khadgar's Whisker",[8838]="Sungrass",[3821]="Goldthorn",[8839]="Blindweed",[13422]="Stonescale Eel",[13423]="Stonescale Oil",[3371]="Empty Vial",[3372]="Leaded Vial",[8925]="Crystal Vial",[6057]="Recipe: Nature Protection Potion",[13478]="Recipe: Elixir of Superior Defense",
 [247786]="Mote of Magic",[6217]="Copper Rod",[6218]="Runed Copper Rod",[6338]="Silver Rod",[6339]="Runed Silver Rod",[11128]="Golden Rod",[11130]="Runed Golden Rod",[11144]="Truesilver Rod",[11145]="Runed Truesilver Rod",[16206]="Arcanite Rod",[16207]="Runed Arcanite Rod",[10940]="Strange Dust",[10938]="Lesser Magic Essence",[10939]="Greater Magic Essence",[11082]="Greater Astral Essence",[11083]="Soul Dust",[11137]="Vision Dust",[11135]="Greater Mystic Essence",[11176]="Dream Dust",[16204]="Illusion Dust",[16203]="Greater Eternal Essence",[14343]="Small Brilliant Shard",[14344]="Large Brilliant Shard",[5500]="Iridescent Pearl",[13926]="Golden Pearl",[17034]="Maple Seed",[17035]="Stranglethorn Seed",[8831]="Purple Lotus",[4625]="Firebloom",[20752]="Formula: Minor Mana Oil",[20753]="Formula: Lesser Wizard Oil",[20754]="Formula: Lesser Mana Oil",[20755]="Formula: Wizard Oil",[16217]="Formula: Enchant Shield - Greater Stamina",[16243]="Formula: Runed Arcanite Rod",
 [2934]="Ruined Leather Scraps",[2318]="Light Leather",[783]="Light Hide",[4231]="Cured Light Hide",[2319]="Medium Leather",[4232]="Medium Hide",[4233]="Cured Medium Hide",[4235]="Heavy Hide",[4236]="Cured Heavy Hide",[4246]="Fine Leather Belt",[4289]="Salt",[2320]="Coarse Thread",[2321]="Fine Thread",[4340]="Gray Dye",[4291]="Silken Thread",[7071]="Iron Buckle",[14341]="Rune Thread",[2325]="Black Dye",[15725]="Pattern: Wicked Leather Gauntlets",[15756]="Pattern: Runic Leather Headband",
 [2592]="Wool Cloth",[4306]="Silk Cloth",[2996]="Bolt of Linen Cloth",[2997]="Bolt of Woolen Cloth",[4305]="Bolt of Silk Cloth",[4339]="Bolt of Mageweave",[14048]="Bolt of Runecloth",[6260]="Blue Dye",[2604]="Red Dye",[8343]="Heavy Silken Thread",[14227]="Ironweb Spider Silk",[14481]="Pattern: Runecloth Gloves",[14498]="Pattern: Runecloth Headband",[14504]="Pattern: Runecloth Shoulders",
 [16084]="Expert First Aid - Under Wraps",[16112]="Manual: Heavy Silk Bandage",[16113]="Manual: Mageweave Bandage",
 [6291]="Raw Brilliant Smallfish",[6289]="Raw Longjaw Mud Snapper",[6308]="Raw Bristle Whisker Catfish",[5504]="Tangy Clam Meat",[2692]="Hot Spices",[12184]="Raptor Flesh",[4603]="Raw Spotted Yellowtail",[13759]="Raw Nightfin Snapper",[159]="Refreshing Spring Water",[6325]="Recipe: Brilliant Smallfish",[6328]="Recipe: Longjaw Mud Snapper",[6330]="Recipe: Bristle Whisker Catfish",[12228]="Recipe: Roast Raptor",[13939]="Recipe: Spotted Yellowtail",[13945]="Recipe: Nightfin Soup",[16072]="Expert Cookbook",[12207]="Giant Egg",[7974]="Zesty Clam Meat",[8932]="Alterac Swiss",
 [16083]="Expert Fishing - The Bass and You",[6365]="Strong Fishing Pole",[6366]="Darkwood Fishing Pole",[6367]="Big Iron Fishing Pole",[12225]="Blump Family Fishing Pole",[19022]="Nat Pagle’s Extreme Angler FC-5000",[19970]="Arcanite Fishing Pole",[6256]="Fishing Pole",[6529]="Shiny Bauble",[2901]="Mining Pick",[7005]="Skinning Knife",[4470]="Simple Wood",
})
-- Normal undiscounted vendor estimates: actual vendor prices may differ.
local vendors={[3371]=20,[3372]=200,[8925]=500,[247786]=10,[6217]=124,[17034]=200,[17035]=400,[4289]=50,[2320]=10,[2321]=100,[4340]=350,[4291]=500,[14341]=5000,[2325]=1000,[6260]=50,[2604]=50,[8343]=2000,[2692]=40,[159]=5,[6256]=23,[6529]=50,[2901]=81,[7005]=82,[4470]=38,
 [6057]=2000,[13478]=13000,[20752]=3000,[20753]=4000,[20754]=10000,[20755]=20000,[16217]=12000,[16243]=22000,[15725]=12000,[15756]=22000,[14481]=16000,[6325]=40,[6328]=100,[6330]=400,[12228]=5000,[13939]=8000,[13945]=10000,[8932]=200,[16084]=10000,[16072]=10000,[16083]=10000,[16112]=2200,[16113]=5000}
for id,price in pairs(vendors) do A.vendor[id]=true A.vendorPrice[id]=price end
local function recipe(s,lo,hi,qty,name,spell,mats,extra)
 local t={key=tostring(spell)..":"..lo,lo=lo,hi=hi,qty=qty,name=name,spell=spell,mats=mats,out=1}
 for k,v in pairs(extra or {}) do t[k]=v end
 if t.output then t.stock=true end
 s[#s+1]=t
end
local function builder(fn)
 return function(settings) local s={} local function r(...) recipe(s,...) end fn(r,settings or {}) return s end
end
local function stock(id,out) return {output=id,out=out or 1,note=tr("Keep the components for later.")} end
local function book(id,note) return {schematic=id,note=note} end
local function rod(id,formula) return {output=id,tool=true,schematic=formula,note=tr("Keep your runed rod.")} end
local function enchant() return {enchant=true,note=tr("Select an item manually in the Enchanting window.")} end
local alchemy=builder(function(r)
 r(1,11,10,"Elixir of Minor Force",1245250,{{765,1},{3371,1}})
 r(11,56,45,"Elixir of Minor Defense",7183,{{765,1},{2447,1},{3371,1}})
 r(56,70,15,"Minor Mana Potion",2331,{{785,1},{2447,1},{3371,1}})
 r(70,90,23,"Elixir of Minor Fortitude",2334,{{2449,2},{2447,1},{3371,1}})
 r(90,120,30,"Elixir of Wisdom",3171,{{785,1},{2450,2},{3371,1}})
 r(120,130,10,"Lesser Mana Potion",3173,{{785,1},{3820,1},{3371,1}})
 r(130,150,20,"Fire Oil",7837,{{6359,2},{3371,1}},stock(6371,2))
 r(150,166,16,"Elixir of Fire Power",7845,{{6371,2},{3356,1},{3372,1}})
 r(166,195,35,"Mana Potion",3452,{{3820,1},{3356,1},{3372,1}})
 r(195,225,36,"Nature Protection Potion",7259,{{3357,1},{3820,1},{3372,1}},book(6057,tr("Pestlezugg (Gadgetzan) or Glyx Brewright (Booty Bay).")))
 r(225,235,31,"Nature Protection Potion",7259,{{3357,1},{3820,1},{3372,1}},book(6057,tr("Pestlezugg or Glyx Brewright.")))
 r(235,240,5,"Elixir of Greater Intellect",11465,{{8839,1},{3358,1},{8925,1}})
 r(240,250,10,"Elixir of Greater Agility",11467,{{8838,1},{3821,1},{8925,1}})
 r(250,260,47,"Stonescale Oil",17551,{{13422,1},{3372,1}},stock(13423,2))
 r(260,265,9,"Elixir of Greater Agility",11467,{{8838,1},{3821,1},{8925,1}})
 r(265,300,44,"Elixir of Greater Defense",17554,{{13423,2},{8838,1},{8925,1}},book(13478,tr("Kor'geld in Orgrimmar / Soolie Berryfizz in Ironforge.")))
end)
local enchanting=builder(function(r)
 r(1,2,1,"Runed Copper Rod",7421,{{6217,1},{247786,1}},rod(6218))
 r(2,21,19,"Enchant Bracer - Inferior Stamina",7418,{{247786,1}},enchant())
 r(21,70,49,"Enchant Chest - Inferior Stamina",7420,{{10940,1}},enchant())
 r(70,85,21,"Enchant Chest - Inferior Stamina",7420,{{10940,1}},enchant())
 r(85,100,15,"Enchant Bracer - Minor Stamina",7457,{{10940,2}},enchant())
 r(100,109,9,"Enchant Cloak - Minor Protection",7771,{{10940,2}},enchant())
 r(109,110,1,"Runed Silver Rod",7795,{{6338,1},{10940,3},{10938,4},{1210,1}},rod(6339))
 r(110,130,29,"Enchant Cloak - Minor Protection",7771,{{10940,2}},enchant())
 r(130,150,20,"Enchant Boots - Minor Stamina",7863,{{10940,4}},enchant())
 r(150,151,1,"Runed Golden Rod",13628,{{11128,1},{5500,1},{11082,1},{11083,1}},rod(11130))
 r(151,165,16,"Minor Mana Oil",25125,{{11083,1},{17034,2},{3372,1}},book(20752,tr("Enchanting supplies in a capital city.")))
 r(165,200,44,"Enchant Boots - Lesser Agility",13637,{{11083,1}},enchant())
 r(200,201,1,"Runed Truesilver Rod",13702,{{11144,1},{7971,1},{11135,1},{11137,1}},rod(11145))
 r(201,220,25,"Lesser Wizard Oil",25126,{{11137,1},{17035,2},{3372,1}},book(20753,tr("Enchanting supplies in a capital city.")))
 r(220,225,5,"Enchant Cloak - Greater Defense",13746,{{11137,1}},enchant())
 r(225,250,37,"Enchant Gloves - Agility",13815,{{11137,1}},enchant())
 r(250,270,26,"Lesser Mana Oil",25127,{{11176,1},{8831,1},{8925,1}},book(20754,tr("Kania in Silithus.")))
 r(270,275,5,"Enchant Shield - Greater Stamina",20017,{{11176,6}},{enchant=true,schematic=16217,note="Daniel Bartlett (Undercity) / Mythrin'dir (Darnassus)."})
 r(275,295,26,"Wizard Oil",25128,{{16204,3},{4625,2},{8925,1}},book(20755,tr("Kania in Silithus.")))
 r(295,299,8,"Enchant Shield - Greater Stamina",20017,{{11176,6}},{enchant=true,schematic=16217,note=tr("Learn the formula from a vendor.")})
 r(299,300,1,"Runed Arcanite Rod",20051,{{16206,1},{13926,1},{16204,10},{16203,4},{14343,4},{14344,2}},rod(16207,16243))
end)
local leather=builder(function(r)
 r(1,30,35,"Light Leather",2881,{{2934,3}},stock(2318))
 r(30,40,10,"Cured Light Hide",3816,{{783,1},{4289,1}},stock(4231))
 r(40,70,30,"Embossed Leather Gloves",3756,{{2318,3},{2320,2}})
 r(70,80,10,"Embossed Leather Pants",3759,{{4231,1},{2318,6},{2320,2}})
 r(80,95,20,"Cured Medium Hide",3817,{{4232,1},{4289,1}},stock(4233))
 r(95,105,22,"Fine Leather Belt",3763,{{2318,6},{2320,2}},stock(4246))
 r(105,125,20,"Dark Leather Belt",3766,{{4246,1},{4233,1},{2321,2},{4340,1}})
 -- Light/Heavy Leather conversion is a leveling step, not a requirement to
 -- convert the whole future leather budget from scraps or medium leather.
 r(125,130,8,"Heavy Leather",20649,{{2319,5}},{output=4234,limitedStock=true})
 r(130,143,25,"Cured Heavy Hide",3818,{{4235,1},{4289,3}},stock(4236))
 r(143,150,8,"Hillman's Leather Gloves",3764,{{2319,14},{2321,4}})
 r(150,165,15,"Barbaric Shoulders",7151,{{4234,8},{4236,1},{2321,2}})
 r(165,175,10,"Guardian Gloves",7156,{{4234,4},{4236,1},{4291,1}})
 r(175,185,10,"Barbaric Harness",6661,{{4234,14},{2321,2},{7071,1}})
 r(185,205,22,"Nightscape Headband",10507,{{4304,5},{4291,2}})
 r(205,235,36,"Nightscape Pants",10548,{{4304,14},{4291,4}})
 r(235,265,36,"Wicked Leather Gauntlets",19049,{{8170,8},{2325,1},{14341,1}},book(15725,"Werg Thickblade (Tirisfal) / Leonard Porter (Western Plaguelands)."))
 r(265,300,49,"Runic Leather Headband",19082,{{8170,14},{14047,10},{14341,1}},book(15756,"Jase Farlane, Light's Hope Chapel, Eastern Plaguelands."))
end)
local tailoring=builder(function(r)
 r(1,30,30,"Bolt of Linen Cloth",2963,{{2589,2}},stock(2996))
 r(30,55,28,"Linen Belt",8776,{{2996,1},{2320,1}})
 r(55,80,37,"Bolt of Woolen Cloth",2964,{{2592,3}},stock(2997))
 r(80,95,22,"Woolen Cape",2402,{{2997,1},{2321,1}})
 r(95,100,5,"Double-stitched Woolen Shoulders",3848,{{2997,3},{2321,2}})
 r(100,120,55,"Bolt of Silk Cloth",3839,{{4306,4}},stock(4305))
 r(120,125,5,"Azure Silk Hood",8760,{{4305,2},{6260,2},{2321,1}})
 r(125,140,15,"Small Silk Pack",3813,{{4305,3},{4234,2},{2321,3}})
 r(140,150,23,"Bolt of Mageweave",3865,{{4338,5}},stock(4339))
 r(150,171,21,"Crimson Silk Vest",8791,{{4305,4},{2604,2},{2321,2}})
 r(171,185,16,"Crimson Silk Pantaloons",8799,{{4305,4},{2604,2},{4291,2}})
 r(185,200,22,"Black Mageweave Leggings",12049,{{4339,2},{4291,3}})
 r(200,205,5,"Black Mageweave Shoulders",12074,{{4339,3},{8343,2}})
 r(205,215,23,"Bolt of Runecloth",18401,{{14047,5}},stock(14048))
 r(215,225,17,"Red Mageweave Bag",12079,{{4339,5},{2604,2},{8343,2}})
 r(225,240,24,"Runecloth Belt",18402,{{14048,3},{14341,1}})
 r(240,250,11,"Runecloth Gloves",18417,{{14048,4},{8170,4},{14341,1}},book(14481,tr("Qia in Everlook, Winterspring. Bind on pickup.")))
 r(250,270,21,"Runecloth Headband",18444,{{14048,4},{14227,2},{14341,1}},book(14498,tr("World drop: buy on the AH.")))
 r(270,300,68,"Runecloth Shoulders",18449,{{14048,7},{14227,2},{8170,4},{14341,1}},book(14504,tr("World drop: buy on the AH.")))
end)
local firstaid=builder(function(r)
 r(1,40,50,"Linen Bandage",3275,{{2589,1}})
 r(40,75,49,"Heavy Linen Bandage",3276,{{2589,2}})
 r(75,80,16,"Heavy Linen Bandage",3276,{{2589,2}})
 r(80,115,55,"Wool Bandage",3277,{{2592,1}})
 r(115,150,54,"Heavy Wool Bandage",3278,{{2592,2}})
 r(150,180,47,"Silk Bandage",7928,{{4306,1}})
 r(180,210,47,"Heavy Silk Bandage",7929,{{4306,2}},book(16112,tr("Balai Lok'Wein / Deneb Walker or the AH.")))
 r(210,240,48,"Mageweave Bandage",10840,{{4338,1}},book(16113,tr("Balai Lok'Wein / Deneb Walker or the AH.")))
 r(240,260,30,"Heavy Mageweave Bandage",10841,{{4338,2}})
 r(260,290,47,"Runecloth Bandage",18629,{{14047,1}})
 r(290,300,12,"Heavy Runecloth Bandage",18630,{{14047,2}})
end)
local cooking=builder(function(r)
 r(1,50,55,"Brilliant Smallfish",7751,{{6291,1}},book(6325,tr("Fishing supplies: e.g. Sewa Mistrunner / Catherine Leland.")))
 r(50,100,55,"Longjaw Mud Snapper",7753,{{6289,1}},book(6328,tr("Fishing supplies: e.g. Naal Mistrunner / Tansy Puddlefizz.")))
 r(100,150,53,"Bristle Whisker Catfish",7755,{{6308,1}},book(6330,"Naal Mistrunner / Catherine Leland."))
 r(150,175,28,"Goblin Deviled Clams",6500,{{5504,1},{2692,1}})
 r(175,225,55,"Roast Raptor",15855,{{12184,1},{2692,1}},book(12228,tr("Keena in Hammerfall / Hammon Karwn in Refuge Pointe.")))
 r(225,285,72,"Spotted Yellowtail",18238,{{4603,1}},book(13939,"Gikkix, Steamwheedle Port, Tanaris."))
 r(285,300,18,"Nightfin Soup",18243,{{13759,1},{159,1}},book(13945,"Gikkix, Steamwheedle Port, Tanaris."))
end)
local function gathering(rows)
 return function()
  local s={}
  for i,t in ipairs(rows) do s[i]={key="gather:"..i,lo=t[1],hi=t[2],qty=t[2]-t[1],name=t[3],note=t[4],map=t[5],zone=t[6],x=t[7],y=t[8],gather=true,mats={},out=1} end
  return s
 end
end
local function side(h,l) if A.Faction()=="Alliance" then return l end return h end
local function mining()
 local h=side(true,false)
 return gathering({
  {1,65,tr("Copper"),tr("Find copper veins in the starting zone. Use Find Minerals; smelt at a forge if needed."),h and 1411 or 1429,h and "Durotar" or "Elwynn Forest",50,50},
  {65,125,tr("Tin / Silver"),tr("Tin from 65, silver from 75. Silverpine Forest / Wetlands."),h and 1421 or 1437,h and "Silverpine Forest" or "Wetlands",50,50},
  {125,175,tr("Iron / Gold"),tr("Iron from 125, gold from 155. Thousand Needles or Arathi Highlands."),1417,"Arathi Highlands",50,50},
  {175,245,tr("Mithril / Truesilver"),tr("Tanaris / Hinterlands. Truesilver from 230."),1446,"Tanaris",50,50},
  {245,275,tr("Mithril / Small Thorium"),tr("Un'Goro Crater / Felwood. Small thorium veins from 245."),1449,"Un'Goro Crater",50,50},
  {275,300,tr("Rich Thorium"),tr("Un'Goro Crater, Winterspring or Eastern Plaguelands."),1449,"Un'Goro Crater",50,50},
 })()
end
local function herbalism()
 local h=side(true,false)
 return gathering({
  {1,70,tr("Peacebloom / Silverleaf"),tr("Starting zone. Earthroot from 15. Enable Find Herbs."),h and 1411 or 1429,h and "Durotar" or "Elwynn Forest",50,50},
  {70,115,tr("Mageroyal / Briarthorn"),tr("Silverpine Forest or Darkshore; Stranglekelp from 85."),h and 1421 or 1439,h and "Silverpine Forest" or "Darkshore",50,50},
  {115,170,tr("Bruiseweed / Kingsblood"),tr("Hillsbrad / Stonetalon. Kingsblood 125, Liferoot 150."),1424,"Hillsbrad Foothills",50,50},
  {170,205,tr("Fadeleaf / Goldthorn"),tr("Stranglethorn Vale / Arathi. Khadgar's Whisker from 185."),1434,"Stranglethorn Vale",50,50},
  {205,230,tr("Purple Lotus / Firebloom"),tr("Tanaris or Searing Gorge."),1446,"Tanaris",50,50},
  {230,270,tr("Sungrass / Ghost Mushroom"),tr("Hinterlands. Ghost Mushroom from 245, Golden Sansam from 260."),1425,"The Hinterlands",50,50},
  {270,300,tr("Dreamfoil / Plaguebloom"),tr("Felwood. Mountain Silversage 280; Plaguebloom 285."),1448,"Felwood",50,50},
 })()
end
local function skinning()
 local h=side(true,false)
 local rows={{1,75,tr("Skin in starting zone"),tr("Skin animals in the starting zone. Bring a skinning knife."),h and 1411 or 1429,h and "Durotar" or "Elwynn Forest",h and 45 or 48,h and 68 or 42}}
 if h then rows[#rows+1]={75,150,tr("Raptors / Zebras"),tr("The Barrens, animals around level 16–18."),1413,"The Barrens",57,47}
 else rows[#rows+1]={75,130,tr("Boars / bears"),tr("Loch Modan, level 16–17."),1432,"Loch Modan",50,50};rows[#rows+1]={130,150,tr("Raptors"),tr("Wetlands, level 25–27."),1437,"Wetlands",50,50} end
 rows[#rows+1]={150,225,tr("Bears / Yetis"),tr("Hillsbrad Foothills: start outside the Foothill Caverns; enter at 160."),1424,"Hillsbrad Foothills",46,32}
 rows[#rows+1]={225,250,tr("Feral Scar Yetis"),tr("Feralas, level 43–46."),1444,"Feralas",55,56}
 rows[#rows+1]={250,300,tr("Ravasaurs / dinosaurs"),tr("Eastern Un'Goro Crater; northwest from 280."),1449,"Un'Goro Crater",70,50}
 return gathering(rows)()
end
local function fishing()
 local h=side(true,false)
 return gathering({
  {1,150,tr("Fish in a capital city"),tr("Fish in open water in a capital. Equip a pole and lure as needed."),h and 1454 or 1453,h and "Orgrimmar" or "Stormwind City",h and 70 or 55,h and 30 or 65},
  {150,225,tr("Fish in Dustwallow"),tr("Learn Expert Fishing from the book. Fish with Bright Baubles."),1445,"Dustwallow Marsh",58,60},
  {225,300,tr("Fish in higher-level zones"),tr("After the Nat Pagle quest: e.g. Tanaris, Feralas or Felwood. Use a lure."),1446,"Tanaris",65,40},
 })()
end
A.profiles={
 {id=164,name="Blacksmithing",steps=A.BlacksmithSteps,ranks={2018,3100,3538,9785},tool=5956,slug="blacksmithing"},
 {id=202,name="Engineering",steps=A.EngineeringSteps,ranks={4036,4037,4038,12656},tool=5956,slug="engineering"},
 {id=171,name="Alchemy",steps=alchemy,ranks={2259,3101,3464,11611},slug="alchemy"},
 {id=333,name="Enchanting",steps=enchanting,ranks={7411,7412,7413,13920},slug="enchanting"},
 {id=165,name="Leatherworking",steps=leather,ranks={2108,3104,3811,10662},slug="leatherworking"},
 {id=197,name="Tailoring",steps=tailoring,ranks={3908,3909,3910,12180},slug="tailoring"},
 {id=186,name="Mining",steps=mining,ranks={2575,2576,3564,10248},tool=2901,gather=true,slug="mining"},
 {id=182,name="Herbalism",steps=herbalism,ranks={2366,2368,3570,11993},gather=true,slug="herbalism"},
 {id=393,name="Skinning",steps=skinning,ranks={8613,8617,8618,10768},tool=7005,gather=true,slug="skinning"},
 {id=185,name="Cooking",steps=cooking,ranks={2550,3102,3413,18260},book=16072,bookNote=tr("Shandrina (Ashenvale, Alliance) / Wulan (Desolace, Horde)."),quest="Clamlette Surprise – Dirge Quikcleave, Gadgetzan. 12 Giant Egg, 10 Zesty Clam Meat, 20 Alterac Swiss.",questMats={{12207,12},{7974,10},{8932,20}},slug="cooking"},
 {id=356,name="Fishing",steps=fishing,ranks={7620,7731,7732,18248},book=16083,bookNote="Old Man Heming, Booty Bay.",quest=tr("Nat Pagle, Angler Extreme. Catch four quest fish in STV, Desolace, Swamp of Sorrows and Feralas."),tool=6256,gather=true,slug="fishing"},
 {id=129,name="First Aid",steps=firstaid,ranks={3273,3274,7924,10846},book=16084,bookNote=tr("Deneb Walker (Arathi, Alliance) / Balai Lok’Wein (Dustwallow, Horde)."),quest=tr("Triage: Doctor Gregory Victor (Hammerfall) or Doctor Gustaf VanHowzen (Theramore)."),slug="first-aid"},
}
items({[7989]="Plans: Mithril Spurs",[7993]="Plans: Dazzling Mithril Rapier",[8028]="Plans: Runed Mithril Hammer",[12684]="Plans: Thorium Bracers",[12683]="Plans: Thorium Belt",[12693]="Plans: Thorium Boots",[12694]="Plans: Thorium Helm",[12697]="Plans: Radiant Boots",[12713]="Plans: Radiant Leggings",[12704]="Plans: Thorium Leggings"})
A.profileByID={}
for _,p in ipairs(A.profiles) do A.profileByID[p.id]=p end
function A.Profile() return A.profileByID[A.db and A.db.profileID or 164] or A.profiles[1] end
function A.GetSteps(settings,catalogOnly)
 local p=A.profileByID[settings and settings.profileID or A.Profile().id] or A.Profile()
 local s=p.steps(settings or {})
 if p.id==164 then
   local plans={spurs1=7989,spurs2=7989,rapier=7993,hammer=8028,thoriumbracers=12684,thoriumbelt=12683,thoriumboots=12693,thoriumhelm=12694,radiantboots=12697,radiantlegs=12713,thoriumlegs=12704}
   for _,v in ipairs(s) do
     v.out=1 v.stock=v.output~=nil and A.grinding[v.output]~=nil
     if plans[v.key] then v.schematic=plans[v.key]; A.items[v.schematic]="Plans: "..v.name end
     if v.unlock then v.note=(v.note or "")..tr(" Learn the plan from Derotain Mudsipper.") end
   end
 end
 if p.id==165 then
   -- Buy Light Leather directly for later recipes; only convert scraps for skill.
   s[1].limitedStock=true
 end
 for _,v in ipairs(s) do if not v.gather then v.catalogSpell=v.spell end end
 if catalogOnly then return s end
 if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
  local ok,info=pcall(C_TradeSkillUI.GetBaseProfessionInfo)
  if ok and info and info.professionID==p.id then
   local okIDs,ids=pcall(C_TradeSkillUI.GetAllRecipeIDs)
   if okIDs and type(ids)=="table" then
    local wanted={} for _,v in ipairs(s) do if not v.gather then
      local name=A.ExpectedRecipeName(v); if name then wanted[name]=v end
    end end
    local matches={}
    for _,id in ipairs(ids) do local good,rec=pcall(C_TradeSkillUI.GetRecipeInfo,id)
     if good and rec and rec.name and wanted[rec.name] and rec.learned then local v=wanted[rec.name]; if A.RecipeMatches(v,rec,id) then matches[v.name]=id end end
    end
    if A.db then A.db.recipeIDs=A.db.recipeIDs or {} for n,id in pairs(matches) do A.db.recipeIDs[n]=id end end
    for _,v in ipairs(s) do v.spell=matches[v.name] or v.spell end
   end
  end
 end
 if A.db and A.db.recipeIDs then for _,v in ipairs(s) do if not v.gather then
   local cached=A.db.recipeIDs[v.name]; if cached and cached~=v.spell and C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo then
     local ok,rec=pcall(C_TradeSkillUI.GetRecipeInfo,cached); if ok and rec and A.RecipeMatches(v,rec,cached) then v.spell=cached end
   end
  end end end
 return s
end
function A.RequiredTools(target)
 local p=A.Profile() local t={}
 if p.tool then t[p.tool]=1 end
 if p.id==202 then if target>55 then t[6219]=1 end if target>193 then t[10498]=1 end end
 if p.id==333 then for _,v in ipairs({{1,6218},{109,6339},{150,11130},{200,11145},{299,16207}}) do if target>v[1] then t[v[2]]=1 end end end
 return t
end
function A.ToolCount(id,owned)
 local v=owned[id] or 0
 if id==6256 then for _,pole in ipairs({6365,6366,6367,12225,19022,19970}) do v=v+(owned[pole] or 0) end end
 if A.Profile().id==333 then
   local found=false
   for _,rodID in ipairs({6218,6339,11130,11145,16207}) do
    if rodID==id then found=true elseif found then v=v+(owned[rodID] or 0) end
   end
 end
 return v
end

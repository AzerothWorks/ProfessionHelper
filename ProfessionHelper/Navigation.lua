local A=ProfessionHelper
local tr=A.L
local N={points={}}
A.Nav=N
local function add(kind,map,zone,x,y,side,name,rank,neutral)
    N.points[kind]=N.points[kind] or {}
    table.insert(N.points[kind],{map=map,zone=zone,x=x/100,y=y/100,side=side,name=name,rank=rank,neutral=neutral})
end
-- Coordinates are factual NPC/object positions from ForeverDB,
-- Out of Games Forever NPC/object database and Forever vendor data.
-- Some locations are based on Classic spawn records; live visits refine them.
local H,L,B="Horde","Alliance","Both"
local function city(kind,map,zone,side,list)
    for _,p in ipairs(list) do add(kind,map,zone,p[1],p[2],side,p[3],p[4],p[5]) end
end
city("ah",1454,"Orgrimmar",H,{{55.9,62.7,"Auctioneer Thathung"},{55.8,64.8,"Auctioneer Wabang"},{55.3,61.8,"Auctioneer Grimful"}})
city("ah",1456,"Thunder Bluff",H,{{40.4,51.8,"Auctioneer Stampi"},{38.9,50.2,"Auctioneer Gullem"}})
city("ah",1458,"Undercity",H,{{64.4,52.4,"Auctioneer Epitwee"},{64.4,35.8,"Auctioneer Naxxremis"},{60.5,46.4,"Auctioneer Rhyker"}})
city("ah",1453,"Stormwind City",L,{{60.9,71.5,"Auctioneer Chilton"}})
city("ah",1455,"Ironforge",L,{{24.2,74.7,"Auctioneer Redmuse"}})
city("ah",1457,"Darnassus",L,{{56.2,54.0,"Auctioneer Golothas"},{55.6,52.5,"Auctioneer Cazarez"}})
city("ah",1434,"Stranglethorn Vale",B,{{26.6,76.4,"Auctioneer O'reely",nil,true},{27.8,77.1,"Auctioneer Kresky",nil,true},{28.4,75.9,"Auctioneer Graves",nil,true}})
city("ah",1446,"Tanaris",B,{{52.0,29.7,"Auctioneer Beardo",nil,true}})
city("ah",1452,"Winterspring",B,{{61.5,37.2,"Auctioneer Grizzlin",nil,true}})
city("bank",1454,"Orgrimmar",H,{{49.6,69.1,"Karus"},{50.0,68.6,"Koma"},{49.1,69.6,"Soran"}})
city("bank",1456,"Thunder Bluff",H,{{47.6,58.6,"Torn"},{47.1,57.9,"Chesmu"},{47.2,59.3,"Atepa"}})
city("bank",1457,"Darnassus",L,{{39.4,42.4,"Idriana"},{39.7,41.5,"Lairn"}})
city("bank",1458,"Undercity",H,{{65.6,44.1,"Ophelia Montague"}})
city("bank",1453,"Stormwind City",L,{{63.9,81.1,"Newton Burnside"}})
city("bank",1455,"Ironforge",L,{{35.0,58.4,"Barnum Stonemantle"}})
city("mail",1454,"Orgrimmar",H,{{52.6,57.3,"Mailbox"},{41.6,64.8,"Mailbox"},{50.7,70.4,"Mailbox"},{75.2,24.5,"Mailbox"},{38.0,80.2,"Mailbox"}})
city("mail",1456,"Thunder Bluff",H,{{45.2,59.4,"Mailbox"}})
city("mail",1458,"Undercity",H,{{68.2,38.3,"Mailbox"},{59.5,48.1,"Mailbox"},{68.7,54.3,"Mailbox"}})
city("mail",1453,"Stormwind City",L,{{57.3,71.8,"Mailbox"},{61.4,43.6,"Mailbox"}})
city("trainer:202",1454,"Orgrimmar",H,{{75.4,24.6,"Thund",75},{75.4,24.8,"Nogg",150},{76.2,25.2,"Roxxik",225}})
city("trainer:202",1458,"Undercity",H,{{75.3,73.1,"Graham Van Talen",75},{76.1,74.0,"Franklin Lloyd",150}})
city("trainer:202",1411,"Durotar",H,{{52.2,40.9,"Mukdrak",75}})
city("trainer:202",1413,"The Barrens",B,{{62.7,36.3,"Tinkerwiz",75}})
city("trainer:202",1453,"Stormwind City",L,{{54.6,8.0,"Sprite Jumpsprocket",75},{54.8,7.6,"Lilliam Sparkspindle",150}})
city("trainer:202",1455,"Ironforge",L,{{67.8,44.0,"Jemma Quikswitch",75},{67.8,43.2,"Trixie Quikswitch",150},{68.4,43.5,"Springspindle Fizzlegear",225}})
city("trainer:202",1426,"Dun Morogh",L,{{50.2,50.4,"Bronk Guzzlegear",75}})
city("trainer:202",1439,"Darkshore",L,{{38.2,41.0,"Jenna Lemkenilli",75}})
city("trainer:202",1446,"Tanaris",B,{{52.3,27.7,"Buzzek Bracketswing",300}})
N.points["trainer:202"][#N.points["trainer:202"]].place="Gadgetzan"
for _,id in ipairs({5956,2880,16042}) do
    city(id,1454,"Orgrimmar",H,{{75.5,25.4,"Sovik"}})
    city(id,1455,"Ironforge",L,{{67.8,42.5,"Gearcutter Cogspinner"}})
end
for _,id in ipairs({5956,2880}) do
    city(id,1453,"Stormwind City",L,{{62.4,29.9,"Billibub Cogspinner"}})
    city(id,1458,"Undercity",H,{{61.5,29.5,"Samuel Van Brunt"}})
end
city(16047,1452,"Winterspring",B,{{60.8,38.6,"Xizzer Fizzbolt"}})
city("anvil",1454,"Orgrimmar",H,{{80.3,23.6,"Anvil"}})
city("forge",1454,"Orgrimmar",H,{{82.6,23.8,"Forge"}})
city("anvil",1456,"Thunder Bluff",H,{{38.8,56.1,"Anvil"}})
city("forge",1456,"Thunder Bluff",H,{{39.5,56.1,"Forge"}})
city("forge",1458,"Undercity",H,{{60.4,28.7,"Forge"},{62.2,30.2,"Forge"}})
city("anvil",1453,"Stormwind City",L,{{63.8,37.1,"Anvil"},{63.7,36.7,"Anvil"}})
city("forge",1453,"Stormwind City",L,{{63.9,36.7,"Forge"},{62.7,36.6,"Forge"}})
city("anvil",1455,"Ironforge",L,{{52.4,42.3,"Anvil"},{52.5,41.7,"Anvil"}})
city(3857,1454,"Orgrimmar",H,{{82.6,24.0,"Sumi"},{47.9,80.4,"Shimra"},{54.2,57.2,"Felika"},{73.2,26.7,"Gorina"}})
city(3857,1456,"Thunder Bluff",H,{{39.8,55.7,"Taur Stonehoof"}})
city(3857,1458,"Undercity",H,{{61.5,29.5,"Samuel Van Brunt"}})
city(3857,1453,"Stormwind City",L,{{64.6,71.4,"Edna Mullby"},{63.3,37.7,"Kaita Deepforge"},{59.3,37.7,"Brooke Stonebraid"}})
city(3857,1455,"Ironforge",L,{{51.9,42.5,"Thurgrum Deepforge"},{46.5,27.4,"Burbik Gearspanner"},{38.4,73.9,"Fillius Fizzlespinner"}})
city("trainer:164",1454,"Orgrimmar",H,{{80.6,23.8,"Ug'thok",75},{82.4,23.5,"Saru Steelfury",225},{79.8,23.4,"Snarl",150}})
city("trainer:164",1456,"Thunder Bluff",H,{{39.4,55.1,"Karn Stonehoof",150},{39.4,56.7,"Thrag Stonehoof",75}})
city("trainer:164",1458,"Undercity",H,{{61.0,28.4,"Basil Frye",75},{61.6,30.2,"James Van Brunt",150}})
city("trainer:164",1413,"The Barrens",H,{{51.3,28.9,"Traugh",150}})
city("trainer:164",1453,"Stormwind City",L,{{63.8,37.2,"Dane Lindgren",75},{63.7,37.0,"Therum Deepforge",150}})
city("trainer:164",1455,"Ironforge",L,{{52.2,41.4,"Groum Stonebeard",75},{52.6,41.5,"Bengus Deepforge",225}})
city("trainer:164",1434,"Stranglethorn Vale",B,{{29.0,75.6,"Brikk Keencraft",300}})
city("quest:164",1446,"Tanaris",B,{{51.4,28.7,"Derotain Mudsipper"}})
city(2605,1454,"Orgrimmar",H,{{63.1,45.5,"Tamar"},{47.9,80.4,"Shimra"}})
city(2605,1456,"Thunder Bluff",H,{{43.8,45.1,"Mahu"}})
city(2605,1458,"Undercity",H,{{70.6,30.1,"Millie Gregorian"}})
city(2605,1453,"Stormwind City",L,{{64.6,71.4,"Edna Mullby"},{53.3,81.7,"Alexandra Bolero"},{71.6,62.8,"Jillian Tanner"}})
city(2605,1455,"Ironforge",L,{{43.1,28.5,"Poranna Snowbraid"},{39.6,33.9,"Bombus Finespindle"}})
city(2605,1457,"Darnassus",L,{{63.7,22.3,"Saenorion"}})

-- Faction-specific trainer and unlock destinations, documented Forever/Classic positions.
city("trainer:171",1454,"Orgrimmar",H,{{55.5,33.4,"Whuut",75},{56.4,33.8,"Yelmak",150}})
city("trainer:171",1458,"Undercity",H,{{46.5,74.6,"Doctor Martin Felben",75},{51.6,75.4,"Doctor Marsh",150},{48.3,72.3,"Doctor Herbert Halsey",225}})
city("trainer:171",1453,"Stormwind City",L,{{55.5,85.4,"Tel'Athir",75},{55.5,85.4,"Lilyssia Nightbreeze",150}})
city("trainer:171",1457,"Darnassus",L,{{55.4,22.9,"Milla Fairancora",75},{55.5,23.1,"Ainethil",225}})
city("trainer:171",1444,"Feralas",L,{{32.6,43.8,"Kylanna Windwhisper",300}})
city("trainer:171",1435,"Swamp of Sorrows",H,{{48.3,55.5,"Rogvar",300}})
city("trainer:171",1448,"Felwood",B,{{51.5,81.9,"Master Mycologist Shurome",300}})
city("trainer:333",1454,"Orgrimmar",H,{{53.6,38.2,"Jhag",75},{53.6,38.3,"Godan",150}})
city("trainer:333",1456,"Thunder Bluff",H,{{45.0,38.1,"Mot Dawnstrider",75},{45.2,38.5,"Teg Dawnstrider",150}})
city("trainer:333",1458,"Undercity",H,{{62.6,60.6,"Malcomb Wynn",75},{62.5,61.3,"Lavinia Crowe",150}})
city("trainer:333",1453,"Stormwind City",L,{{53.2,74.0,"Betty Quin",75},{52.9,74.3,"Lucan Cordell",150}})
city("trainer:333",1442,"Stonetalon Mountains",H,{{49.2,57.1,"Hgarth",225}})
city("trainer:333",1429,"Elwynn Forest",L,{{64.8,70.6,"Kitta Firewind",225}})
city("trainer:333",1418,"Badlands",B,{{65.3,42.6,"Uldaman rear entrance (Annora inside)",300}})
city("trainer:165",1454,"Orgrimmar",H,{{63.1,45.1,"Kamari",75},{62.6,44.8,"Karolek",150}})
city("trainer:165",1456,"Thunder Bluff",H,{{42.4,43.1,"Mak",75},{42.5,43.0,"Tarn",150},{41.7,42.7,"Una",225}})
city("trainer:165",1453,"Stormwind City",L,{{71.9,62.6,"Randal Worth",75},{71.9,62.7,"Simon Tanner",150}})
city("trainer:165",1457,"Darnassus",L,{{64.6,21.0,"Darianna",75},{64.4,21.6,"Faldron",150},{64.6,21.5,"Telonis",225}})
city("trainer:165",1444,"Feralas",H,{{74.4,43.1,"Hahrana Ironhide",300}})
city("trainer:165",1425,"The Hinterlands",L,{{13.4,43.4,"Drakk Stonehand",300}})
city("trainer:197",1454,"Orgrimmar",H,{{62.8,49.5,"Snang",75},{63.7,50.0,"Magar",150}})
city("trainer:197",1458,"Undercity",H,{{70.7,29.6,"Victor Ward",75},{70.4,29.6,"Rhiannon Davis",150},{70.8,30.6,"Josef Gregorian",225}})
city("trainer:197",1453,"Stormwind City",L,{{53.5,81.8,"Lawrence Schneider",75},{52.3,83.4,"Sellandus",150},{53.3,81.7,"Georgio Bolero",225}})
city("trainer:197",1424,"Hillsbrad Foothills",H,{{63.6,20.8,"Daryl Stack",300}})
city("trainer:197",1445,"Dustwallow Marsh",L,{{66.2,51.8,"Timothy Worthington",300}})
city("trainer:186",1454,"Orgrimmar",H,{{73.0,27.0,"Makaru",300}})
city("trainer:186",1456,"Thunder Bluff",H,{{34.5,57.5,"Brek Stonehoof",300}})
city("trainer:186",1458,"Undercity",H,{{55.9,36.0,"Brom Killian",300}})
city("trainer:186",1453,"Stormwind City",L,{{59.1,37.7,"Gelman Stonehand",300}})
city("trainer:186",1432,"Loch Modan",L,{{37.2,46.9,"Brock Stoneseeker",300}})
city("trainer:182",1454,"Orgrimmar",H,{{55.4,39.4,"Jandi",300}})
city("trainer:182",1456,"Thunder Bluff",H,{{49.4,39.2,"Komin Winterhoof",300}})
city("trainer:182",1458,"Undercity",H,{{54.2,49.4,"Martha Alliestar",300}})
city("trainer:182",1453,"Stormwind City",L,{{31.4,62.9,"Shylamiir",300}})
city("trainer:182",1455,"Ironforge",L,{{55.6,58.0,"Reyna Stonebranch",300}})
city("trainer:182",1457,"Darnassus",L,{{47.9,68.6,"Firodren Mooncaller",300}})
city("trainer:393",1454,"Orgrimmar",H,{{63.2,45.4,"Thuwd",300}})
city("trainer:393",1456,"Thunder Bluff",H,{{44.7,43.1,"Mooranta",300}})
city("trainer:393",1458,"Undercity",H,{{70.6,59.3,"Killian Hagey",300}})
city("trainer:393",1453,"Stormwind City",L,{{72.3,62.4,"Maris Granger",300}})
city("trainer:393",1455,"Ironforge",L,{{39.6,32.8,"Balthus Stoneflayer",300}})
city("trainer:393",1457,"Darnassus",L,{{64.2,21.7,"Eladriel",300}})
city("trainer:185",1454,"Orgrimmar",H,{{57.4,53.8,"Zamja",150}})
city("trainer:185",1456,"Thunder Bluff",H,{{51.0,52.3,"Aska Mistrunner",150}})
city("trainer:185",1458,"Undercity",H,{{62.6,44.8,"Eunice Burch",150}})
city("trainer:185",1453,"Stormwind City",L,{{78.2,53.1,"Stephen Ryback",150}})
city("trainer:185",1455,"Ironforge",L,{{60.1,36.4,"Daryl Riknussun",150}})
city("trainer:185",1457,"Darnassus",L,{{49.0,21.2,"Alegorn",150}})
city("trainer:356",1454,"Orgrimmar",H,{{69.7,29.3,"Lumak",150}})
city("trainer:356",1456,"Thunder Bluff",H,{{56.4,47.6,"Kah Mistrunner",150}})
city("trainer:356",1458,"Undercity",H,{{81.0,29.5,"Armand Cromwell",150}})
city("trainer:356",1453,"Stormwind City",L,{{55.1,69.6,"Arnold Leland",150}})
city("trainer:356",1455,"Ironforge",L,{{48.5,6.2,"Grimnur Stonebrand",150}})
city("trainer:356",1457,"Darnassus",L,{{47.5,56.5,"Astaia",150}})
city("trainer:129",1454,"Orgrimmar",H,{{34.0,84.3,"Arnok",150}})
city("trainer:129",1453,"Stormwind City",L,{{52.9,44.9,"Shaina Fuller",150}})
city("trainer:129",1417,"Arathi Highlands",H,{{73.5,36.9,"Doctor Gregory Victor",300}})
city("trainer:129",1445,"Dustwallow Marsh",L,{{67.5,48.8,"Doctor Gustaf VanHowzen",300}})
-- Rank-specific early trainers in additional capitals (Forever coordinates).
city("trainer:171",1456,"Thunder Bluff",H,{{47.1,34.6,"Kray",75},{46.6,33.2,"Bena Winterhoof",150}})
city("trainer:171",1455,"Ironforge",L,{{67.0,54.2,"Vosur Brakthel",75},{67.2,54.2,"Tally Berryfizz",150}})
city("trainer:171",1445,"Dustwallow Marsh",L,{{64.0,47.6,"Alchemist Narett",150}})
city("trainer:333",1455,"Ironforge",L,{{60.6,44.8,"Thonys Pillarstone",75},{60.2,45.6,"Gimble Thistlefuzz",150}})
city("trainer:333",1457,"Darnassus",L,{{59.6,12.4,"Lalina Summermoon",75},{58.6,13.6,"Taladan",150}})
city("trainer:165",1458,"Undercity",H,{{71.3,59.8,"Dan Golthas",75},{70.6,58.5,"Arthur Moore",150}})
city("trainer:165",1455,"Ironforge",L,{{39.6,33.8,"Gretta Finespindle",75},{39.8,33.5,"Fimble Finespindle",150}})
city("trainer:165",1412,"Mulgore",H,{{45.0,61.4,"Chaw Stronghide",75}})
city("trainer:197",1456,"Thunder Bluff",H,{{44.0,44.6,"Vhan",75},{43.9,44.8,"Tepa",150}})
city("trainer:197",1455,"Ironforge",L,{{43.9,28.9,"Uthrar Threx",75},{44.0,30.4,"Jormund Stonebrow",150}})
city("trainer:197",1457,"Darnassus",L,{{63.6,21.7,"Trianna",75},{62.6,22.6,"Me'lynn",150}})
city("trainer:197",1429,"Elwynn Forest",L,{{79.2,69.1,"Eldrin",75}})
city("trainer:129",1456,"Thunder Bluff",H,{{29.2,21.7,"Pand Stonebinder",150}})
city("trainer:129",1458,"Undercity",H,{{73.5,55.5,"Mary Edras",150}})
city("trainer:129",1455,"Ironforge",L,{{54.8,58.6,"Nissa Firestone",150}})
city("trainer:129",1457,"Darnassus",L,{{51.5,13.7,"Dannelor",150}})
city("quest:129",1417,"Arathi Highlands",H,{{73.5,36.9,"Doctor Gregory Victor"}})
city("quest:129",1445,"Dustwallow Marsh",L,{{67.5,48.8,"Doctor Gustaf VanHowzen"}})
city("quest:185",1446,"Tanaris",B,{{52.6,28.1,"Dirge Quikcleave"}})
city("quest:356",1445,"Dustwallow Marsh",B,{{58.5,59.8,"Nat Pagle"}})
city(16072,1440,"Ashenvale",L,{{49.5,67.0,"Shandrina"}})
city(16072,1443,"Desolace",H,{{26.1,69.7,"Wulan"}})
city(16083,1434,"Stranglethorn Vale",B,{{27.5,77.0,"Old Man Heming"}})
for _,id in ipairs({16084,16112,16113}) do
    city(id,1417,"Arathi Highlands",L,{{27.0,58.8,"Deneb Walker"}})
    city(id,1445,"Dustwallow Marsh",H,{{36.5,30.5,"Balai Lok'Wein"}})
end
city(13478,1454,"Orgrimmar",H,{{55.6,34.1,"Kor'geld"}})
city(13478,1455,"Ironforge",L,{{66.6,55.1,"Soolie Berryfizz"}})
city(14481,1452,"Winterspring",B,{{60.8,37.8,"Qia"}})
city(13939,1446,"Tanaris",B,{{66.6,22.0,"Gikkix"}})
city(13945,1446,"Tanaris",B,{{66.6,22.0,"Gikkix"}})
for _,id in ipairs({6256,6529}) do
    city(id,1454,"Orgrimmar",H,{{70.0,29.8,"Shankys"}})
    city(id,1453,"Stormwind City",L,{{55.1,69.8,"Catherine Leland"}})
    city(id,1456,"Thunder Bluff",H,{{55.9,47.4,"Sewa Mistrunner"}})
end
for _,id in ipairs({6325,6330}) do city(id,1453,"Stormwind City",L,{{55.1,69.8,"Catherine Leland"}}) end
-- Supply vendors confirmed as trade supplies. Exact recipe stock may vary.
for _,id in ipairs({2320,2321,4291,14341,4289,2325,4340,2604,6260,8343}) do
    city(id,1454,"Orgrimmar",H,{{63.1,45.5,"Tamar (Leatherworking Supplies)"}})
    city(id,1453,"Stormwind City",L,{{71.6,62.8,"Jillian Tanner (Leatherworking Supplies)"}})
end
-- Explicit source class for common NPC supplies where exact vendor is not recorded.
function N.VendorHint(id)
    if id==7005 then return tr("Ask a city guard for Skinning or Trade Supplies.") end
    if id==6256 or id==6529 or id==6325 or id==6328 or id==6330 then return tr("Fishing Supplies.") end
    if id==3371 or id==3372 or id==8925 then return tr("Alchemy Supplies / Trade Supplies.") end
    if id==2320 or id==2321 or id==4291 or id==8343 or id==14341 or id==4289 or id==2325 or id==4340 or id==2604 or id==6260 then return tr("Tailoring / Leatherworking Supplies.") end
    if id==247786 or id==6217 or id==17034 or id==17035 then return tr("Enchanting Supplies / Trade Supplies.") end
    return tr("See the recipe note or ask the relevant vendor.")
end

local function call(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b=pcall(fn,...)
    if ok then return a,b end
end
local function xy(p)
    if not p then return nil end
    if type(p.GetXY)=="function" then return call(p.GetXY,p) end
    if type(p.x)=="number" and type(p.y)=="number" then return p.x,p.y end
end
local function here()
    local map=call(C_Map and C_Map.GetBestMapForUnit,"player")
    if not map then return nil end
    local p=call(C_Map and C_Map.GetPlayerMapPosition,map,"player")
    local x,y=xy(p)
    if not x or not y or (x==0 and y==0) then return map end
    return map,x,y,p
end
local function world(map,p)
    if not p then return nil end
    local c,w=call(C_Map and C_Map.GetWorldPosFromMapPos,map,p)
    local x,y=xy(w)
    return c,x,y
end
local cache={}
local function pointWorld(d)
    if not cache[d] then
        local vec=call(CreateVector2D,d.x,d.y)
        if not vec and UiMapPoint and UiMapPoint.CreateFromCoordinates then
            local mp=call(UiMapPoint.CreateFromCoordinates,d.map,d.x,d.y)
            vec=mp and mp.position
        end
        local c,x,y=world(d.map,vec)
        if c and x and y then cache[d]={c,x,y} end
    end
    local a=cache[d]
    if a then return a[1],a[2],a[3] end
end
local function faction() return A.Faction() end
-- Rank denotes the tier taught, not a guarantee of all lower tiers.
-- Only verified all-rank gathering trainers and secondary Journeyman
-- trainers can be selected for lower-tier training.
function N.TrainerMatches(id,rank,d)
    if not rank then return true end
    if not d.rank then return false end
    local p=A.profileByID[id]
    if p and p.gather and not p.book then return d.rank>=rank end
    if p and p.book and rank<=150 then return d.rank==150 end
    return d.rank==rank
end
function N.RecipeRank(step)
    local p=A.Profile()
    if p.book then return p.id==129 and step.lo>=240 and 300 or 150 end
    return step.lo>=200 and 300 or step.lo>=150 and 225 or step.lo>=75 and 150 or 75
end
function N.TrainingDestination()
    local p=A.Profile()
    local rank,cap=A.Skill(p.id)
    if not rank then return "trainer",75 end
    local t=A.CraftState()
    if t.reason=="rankbook" then return p.book end
    if t.reason=="rankquest" then return "quest:"..p.id end
    if t.reason=="rank" or t.reason=="ranklevel" then return "trainer",math.min(300,(cap or 0)+75) end
    if rank>=300 then return nil end
    if p.gather and not p.book then return "trainer",cap or 75 end
    if t.step then return "trainer",N.RecipeRank(t.step) end
    if p.book then return "trainer",p.id==129 and rank>=240 and 300 or 150 end
    return "trainer",cap or 75
end
function N.Nearest(kind,rank)
    if kind=="trainer" then kind="trainer:"..A.Profile().id end
    local trainerID=type(kind)=="string" and tonumber(kind:match("^trainer:(%d+)$"))
    local function valid(d)
        if trainerID then return N.TrainerMatches(trainerID,rank,d) end
        return not rank or (d.rank and d.rank>=rank)
    end
    if kind=="gather" then
        local skill=A.Skill(A.Profile().id) or 1
        for _,step in ipairs(A.GetSteps(A.db)) do
            if step.gather and skill>=step.lo and skill<step.hi then
                return {map=step.map,zone=step.zone,x=step.x/100,y=step.y/100,side=B,name=step.name..tr(" (approx. area)")}
            end
        end
        return nil
    end
    local map,x,y,p=here()
    local side=faction()
    local cont,wx,wy=world(map,p)
    local best,dist
    local function consider(d)
        if d.side~=B and d.side~=side then return end
        if not valid(d) then return end
        local c,dx,dy=pointWorld(d)
        local score
        if cont and wx and wy and c==cont and dx and dy then
            score=(dx-wx)^2+(dy-wy)^2
        elseif d.map==map and x and y then
            score=((d.x-x)^2+(d.y-y)^2)*1000000
        elseif d.map==map then score=1e20 end
        if score and (not dist or score<dist) then best,dist=d,score end
    end
    for _,d in ipairs(N.points[kind] or {}) do consider(d) end
    for _,d in ipairs(A.db and A.db.navKnown and A.db.navKnown[kind] or {}) do consider(d) end
    if best then return best end
    -- Exact single-destination quest / master trainer: no ambiguous claim.
    
    
    -- Cross-continent fallback for required schematic sellers and trainers.
    if (type(kind)=="string" and (kind:match("^trainer:") or kind:match("^quest:"))) or type(kind)=="number" then
        for _,d in ipairs(N.points[kind] or {}) do
            if (d.side==B or d.side==side) and valid(d) then return d end
        end
    end
    return nil
end
function N.Label(d)
    if not d then return tr("No known destination nearby") end
    return string.format("%s · %s %.1f, %.1f%s",d.name,d.place and (d.place..", "..A.MapName(d.map,d.zone)) or A.MapName(d.map,d.zone),d.x*100,d.y*100,d.neutral and tr(" (neutral AH)") or "")
end
function N.Command(d)
    if d then return string.format("/way %s %.1f %.1f %s",A.MapName(d.map,d.zone),d.x*100,d.y*100,d.name) end
end
function N.Go(kind,rank)
    local d=N.Nearest(kind,rank)
    if not d then print("|cffedb854ProfessionHelper:|r "..(type(kind)=="number" and N.VendorHint(kind) or tr("No known destination. See the profession instructions."))) return false end
    if TomTom and type(TomTom.AddWaypoint)=="function" then
        local ok,uid=pcall(TomTom.AddWaypoint,TomTom,d.map,d.x,d.y,{title=d.name,persistent=false,minimap=true,world=true,cleardistance=0})
        if ok and uid then
            if N.tomUID and N.tomUID~=uid and TomTom.RemoveWaypoint then pcall(TomTom.RemoveWaypoint,TomTom,N.tomUID) end
            N.tomUID=uid
            if TomTom.SetCrazyArrow then pcall(TomTom.SetCrazyArrow,TomTom,uid,10,d.name) end
            print("|cffedb854ProfessionHelper:|r "..N.Command(d))
            return true
        end
    end
    if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local point=call(UiMapPoint.CreateFromCoordinates,d.map,d.x,d.y)
        if point then
            local ok,result=pcall(C_Map.SetUserWaypoint,point)
            if ok and result~=false then
                if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then pcall(C_SuperTrack.SetSuperTrackedUserWaypoint,true) end
                print("|cffedb854ProfessionHelper:|r "..N.Command(d))
                return true
            end
        end
    end
    -- Manual fallback, no chat message sent to other players.
    print("|cffedb854ProfessionHelper:|r "..N.Command(d))
    if ChatFrame_OpenChat then pcall(ChatFrame_OpenChat,N.Command(d)) end
    return false
end
function N.Record(kind)
    if not A.db or not (kind=="ah" or kind=="bank" or kind=="mail") then return end
    local map,x,y=here()
    local side=faction()
    if not map or not x or not y or (side~=H and side~=L) then return end
    local info=call(C_Map and C_Map.GetMapInfo,map)
    if not info or not info.name then return end
    -- Don't classify a neutral auction as belonging to the player's faction.
    local neutral=kind=="ah" and (map==1434 or map==1446 or map==1452)
    A.db.navKnown=A.db.navKnown or {} A.db.navKnown[kind]=A.db.navKnown[kind] or {}
    local list=A.db.navKnown[kind]
    for _,d in ipairs(list) do
        if d.map==map and (d.x-x)^2+(d.y-y)^2<.000025 then return end
    end
    if #list>=60 then table.remove(list,1) end
    local name=kind=="ah" and "Auction House" or kind=="bank" and "Bank" or "Mailbox"
    list[#list+1]={map=map,zone=info.name,x=x,y=y,side=neutral and B or side,name=name,neutral=neutral}
end
function N.Vendors(rows)
    local list={}
    for id,r in pairs(rows or {}) do
        if A.vendor[id] then
            local pending=A.db.ahPending and A.db.ahPending[id] or 0
            local n=math.max(0,(r.missing or 0)-pending)
            if n>0 then list[#list+1]={id=id,qty=n,name=A.ItemName(id)} end
        end
    end
    table.sort(list,function(a,b) return a.id<b.id end)
    return list
end
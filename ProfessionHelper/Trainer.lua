local A=ProfessionHelper
local tr=A.L
local T={open=false}
A.Trainer=T
local function call(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b,c,d,e,f=pcall(fn,...)
    if ok then return a,b,c,d,e,f end
end
local function normalize(v)
    return type(v)=="string" and v:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):lower():gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," ") or ""
end
local function spellName(id)
    return call(C_Spell and C_Spell.GetSpellName,id) or call(GetSpellInfo,id)
end
local baseRanks={
    [0]={name=tr("Apprentice"),spell=4036,minimum=0,level=1},
    [75]={name=tr("Journeyman"),spell=4037,minimum=50,level=10},
    [150]={name=tr("Expert"),spell=4038,minimum=125,level=20},
    [225]={name=tr("Artisan"),spell=12656,minimum=200,level=35},
}
local statuses={available=true,unavailable=true,used=true,header=true}
-- Forever uses (name, status, icon, requiredLevel, rank).
-- Legacy Classic uses (name, rank/subtext, status, expanded).
-- Decode by the actual status value, never by assuming position 3.
function T.ReadService(index)
    local name,b,c,d,e=call(GetTrainerServiceInfo,index)
    if type(name)~="string" or name=="" then return nil end
    local status,sub,level,layout
    if statuses[b] then
        status=b sub=type(e)=="string" and e or "" level=type(d)=="number" and d or nil layout="Forever"
    elseif statuses[c] then
        status=c sub=type(b)=="string" and b or "" layout="Classic"
    else return nil end
    local cost=call(GetTrainerServiceCost,index)
    local skill,req,met=call(GetTrainerServiceSkillReq,index)
    return {index=index,name=name,sub=sub,status=status,cost=cost,level=level,layout=layout,
        skill=skill,requiredSkill=type(req)=="number" and req or nil,skillMet=met}
end
-- Rank eligibility is independent of the selected leveling goal.
function T.RankInfo(cap)
    local b=baseRanks[cap]
    if not b then return nil end
    local p=A.Profile()
    local t={name=b.name,minimum=b.minimum,level=b.level,spell=p.ranks[cap/75+1],method="trainer"}
    if p.gather and not p.book then t.level=1 end
    if p.book then
        if cap==75 and p.id~=356 then t.level=1
        elseif cap==150 then t.method="book"; t.minimum=125; t.level=p.id==356 and 20 or 1
        elseif cap==225 then t.method="quest"; t.minimum=225; t.level=35 end
    end
    return t
end
function T.LevelEligible(cap)
    local upgrade=T.RankInfo(cap)
    if not upgrade then return false end
    local level=call(UnitLevel,"player")
    return upgrade.level<=1 or (type(level)=="number" and level>=upgrade.level)
end
-- A decision only applies to this character, profession and current cap.
function T.CanChoose(rank,cap)
    local u=T.RankInfo(cap)
    return not A.db.manualSkill and rank and u and rank<cap and rank>=u.minimum
        and (A.db.target or 300)>cap and T.LevelEligible(cap)
end
function T.Choice(cap)
    local saved=(A.db.rankChoices or {})[A.Profile().id]
    return saved and saved.cap==cap and saved.mode or nil
end
function T.Choose(id,cap,mode)
    if A.Profile().id~=id or T.busy or (UnitCastingInfo and UnitCastingInfo("player")) then return end
    local rank,current=A.Skill(id)
    if current==cap and T.CanChoose(rank,current) then
        A.db.rankChoices=A.db.rankChoices or {}
        A.db.rankChoices[id]={cap=cap,mode=mode}
    end
    A.Refresh()
end
function T.NeedRank(rank,cap)
    if not rank or not cap or (A.db.target or 300)<=cap then return false end
    if rank>=cap then return T.LevelEligible(cap) end
    return T.CanChoose(rank,cap) and T.Choice(cap)~="continue"
end
function T.CraftLimit(rank,cap)
    local upgrade=T.RankInfo(cap)
    if rank and upgrade and (A.db.target or 300)>cap and T.LevelEligible(cap) and rank<upgrade.minimum then
        return upgrade.minimum-rank
    end
end
local function trainerType()
    return Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.Trainer
end
function T.IsOpen()
    if T.open==true then return true end
    local kind=trainerType()
    if kind~=nil and call(C_PlayerInteractionManager and C_PlayerInteractionManager.IsInteractingWithNpcOfType,kind)==true then return true end
    return ClassTrainerFrame and ClassTrainerFrame.IsShown and ClassTrainerFrame:IsShown() and true or false
end
function T.NpcName()
    local n=call(UnitName,"npc")
    if n and n~="" then return n end
    if ClassTrainerFrame and ClassTrainerFrame.TitleContainer and ClassTrainerFrame.TitleContainer.TitleText then
        local text=ClassTrainerFrame.TitleContainer.TitleText
        n=call(text.GetText,text)
        if n and n~="" then return n end
    end
    return tr("Trainer")
end
local function rankMatch(service,upgrade)
    if not upgrade or upgrade.method~="trainer" then return false end
    local raw,sub=normalize(service.name),normalize(service.sub)
    local rn=normalize(upgrade.name)
    local localized=normalize(spellName(upgrade.spell))
    local profession=normalize(A.ProfileName(A.Profile()))
    local canonical=normalize(A.Profile().name)
    local subSpell=normalize(A.SpellSubtext(upgrade.spell))
    if (raw==profession or raw==canonical or raw==localized) and subSpell~="" and (sub==subSpell or sub=="("..subSpell..")") then return true end
    if raw==profession or raw==canonical or (canonical=="engineering" and raw=="engineer") then
        if sub==rn or sub=="("..rn..")" then return true end
    end
    if raw==rn.." "..profession or raw==profession.." ("..rn..")" or raw==profession.." "..rn then return true end
    if canonical=="engineering" and (raw==rn.." engineer" or raw=="engineer ("..rn..")") then return true end
    return localized~="" and localized~=profession and localized~=canonical and localized~="engineer" and raw==localized
end
local function matches(steps,rank,target)
    local wanted={}
    if not rank then return wanted end
    local counts,_,active=A.CurrentPlan(steps,rank,target,A.Owned(),A.db.extras)
    for i,s in ipairs(steps) do
        if (counts[s.key] or 0)>0 and not s.schematic and not s.gather and not s.unlock then
            local r=call(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo,s.spell)
            if not (r and r.learned) then
                local names={s.name,A.ExpectedRecipeName(s) or s.name,A.StepName(s)}
                if r and A.RecipeMatches(s,r) and r.name then names[#names+1]=r.name end
                for _,name in ipairs(names) do
                    local key=normalize(name)
                    if key~="" and (not wanted[key] or i<wanted[key].priority) then wanted[key]={step=s,priority=i} end
                end
            end
        end
    end
    return wanted,active and steps[active]
end
function T.Find()
    if not T.IsOpen() then return nil end
    if not (GetNumTrainerServices and GetTrainerServiceInfo and GetTrainerServiceCost and BuyTrainerService) then
        return nil,tr("Trainer API is unavailable. Use the game trainer."),"unsupported"
    end
    local rank,cap=A.Skill(A.Profile().id)
    local steps=A.GetSteps(A.db)
    local wanted,active=matches(steps,rank,A.db.target)
    local upgrade=not rank and T.RankInfo(0) or T.NeedRank(rank,cap) and T.RankInfo(cap)
    local n=call(GetNumTrainerServices)
    if type(n)~="number" or n==0 then return nil,tr("Trainer is open but still loading. Click Refresh trainer."),"loading" end
    local best,blocked,recognized
    for i=1,n do
        local s=T.ReadService(i)
        if s then
            recognized=true
            local hit=wanted[normalize(s.name)]
            local isRank=rankMatch(s,upgrade)
            local priority=isRank and 0 or (hit and hit.priority)
            if priority then
                s.priority=priority s.rank=isRank s.spell=hit and hit.step.spell or (isRank and upgrade.spell)
                s.trainer=T.NpcName() s.guid=call(UnitGUID,"npc")
                if s.status=="available" and type(s.cost)=="number" and s.cost>=0 then
                    if not best or priority<best.priority then best=s end
                elseif s.status=="unavailable" and (not blocked or priority<blocked.priority) then blocked=s end
            end
        end
    end
    if best then return best end
    if not recognized then return nil,tr("Could not read trainer list. Use /ph trainer to show raw trainer data."),"unreadable" end
    if blocked then
        local req=blocked.requiredSkill and (tr(" Requires ")..(blocked.skill or "skill").." "..blocked.requiredSkill..".") or ""
        if blocked.level and blocked.level>0 then req=req..tr(" Level requirement: ")..blocked.level.."." end
        return nil,blocked.name..tr(" is offered by ")..T.NpcName()..tr(", but cannot be learned yet.")..req,"locked"
    end
    if active and active.schematic then return nil,tr("Learn the recipe from a schematic, not here."),"unlock" end
    return nil,(active and (A.StepName(active)..tr(" cannot be learned from the displayed list at ")) or tr("No required training at "))..T.NpcName()..".","absent"
end
-- Show learnable and locked services so the addon's diagnostics can tell
-- whether the correct recipe is there but the player does not yet qualify.
-- Do not repeatedly toggle filters on UPDATE (would cause a refresh loop).
function T.Prepare()
    if not T.IsOpen() or T.preparing then return end
    T.preparing=true
    if GetTrainerServiceTypeFilter and SetTrainerServiceTypeFilter then
        for _,status in ipairs({"available","unavailable"}) do
            local shown=call(GetTrainerServiceTypeFilter,status)
            if shown==false or shown==0 then pcall(SetTrainerServiceTypeFilter,status,true) end
        end
    end
    if ExpandTrainerSkillLine then pcall(ExpandTrainerSkillLine,0) end
    T.preparing=false
end
function T.Refresh()
    T.Prepare()
    if A.IsVisible() then A.Refresh() end
end
local function same(a,b)
    return a and b and a.name==b.name and a.sub==b.sub and a.cost==b.cost and a.spell==b.spell
        and (not a.guid or not b.guid or a.guid==b.guid)
end
function T.Buy()
    if T.busy or (InCombatLockdown and InCombatLockdown()) or not T.IsOpen() then return end
    local expected=T.displayed
    local service=T.Find()
    if not same(expected,service) then
        T.status=tr("Trainer offer changed. Check and click again.") A.Refresh() return
    end
    if GetMoney and GetMoney()<service.cost then T.status=tr("Not enough gold for training.") A.Refresh() return end
    T.busy=true T.pending=service T.status=tr("Training requested. Please wait.")
    local ok,v=pcall(BuyTrainerService,service.index)
    if not ok or v==false then
        T.busy=false T.pending=nil T.status=tr("Could not train. Use the trainer's own window.")
    end
    A.Refresh()
    C_Timer.After(2,function()
        if T.pending==service then
            T.busy=false T.pending=nil T.status=tr("Check the trainer's updated list.")
            if A.IsVisible() then A.Refresh() end
        end
    end)
end
function T.Debug()
    print(tr("|cffedb854ProfessionHelper:|r Trainer open: ")..tostring(T.IsOpen()).." | "..T.NpcName())
    local n=call(GetNumTrainerServices) or 0
    print("Trainer services: "..n)
    for i=1,n do
        local name,b,c,d,e=call(GetTrainerServiceInfo,i)
        local s=T.ReadService(i)
        if name then
            print(string.format("%d. %s | status=%s | rank=%s | layout=%s | cost=%s | raw=%s,%s,%s,%s",
                i,tostring(name),tostring(s and s.status),tostring(s and s.sub),tostring(s and s.layout),
                tostring(s and s.cost),tostring(b),tostring(c),tostring(d),tostring(e)))
        end
    end
end
function T.Init()
    local f=CreateFrame("Frame")
    for _,e in ipairs({"TRAINER_SHOW","TRAINER_CLOSED","TRAINER_UPDATE","TRAINER_DESCRIPTION_UPDATE","TRAINER_SERVICE_INFO_NAME_UPDATE",
        "PLAYER_INTERACTION_MANAGER_FRAME_SHOW","PLAYER_INTERACTION_MANAGER_FRAME_HIDE"}) do pcall(f.RegisterEvent,f,e) end
    f:SetScript("OnEvent",function(_,event,kind)
        if event=="PLAYER_INTERACTION_MANAGER_FRAME_SHOW" or event=="PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
            if kind==nil or kind~=trainerType() then return end
            event=event=="PLAYER_INTERACTION_MANAGER_FRAME_SHOW" and "TRAINER_SHOW" or "TRAINER_CLOSED"
        end
        if event=="TRAINER_SHOW" then
            T.open=true T.status=nil
            if A.IsVisible() then T.Refresh() end
            -- Service names arrive asynchronously on some clients.
            C_Timer.After(.25,function() if T.IsOpen() and A.IsVisible() then T.Refresh() end end)
        elseif event=="TRAINER_CLOSED" then T.open=false T.status=nil T.busy=false T.pending=nil
        elseif event=="TRAINER_UPDATE" and T.pending then
            local nextService=T.Find()
            if not same(T.pending,nextService) then T.busy=false T.pending=nil T.status=nil end
        end
        if not T.preparing and A.IsVisible() then A.Refresh() end
    end)
    T.events=f
    if ClassTrainerFrame and ClassTrainerFrame:IsShown() then T.open=true end
end

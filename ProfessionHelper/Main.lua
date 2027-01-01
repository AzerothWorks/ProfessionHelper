local A=ProfessionHelper
local tr=A.L
local min,max,floor=math.min,math.max,math.floor
local function say(msg) print("|cffedb854ProfessionHelper:|r "..msg) end
local defaults={target=300,
    includeBank=true,smelt=true,quests=true,onlyMissing=false,boots=false,safe=false}

local profileFields={"target","final","mithril","middle","under50","boots","safe","tracker","extras","recipeIDs","learnedRecipes","manualSkill"}
local function defaultProfile(id)
    local level=UnitLevel and UnitLevel("player") or 60
    local low=level<50
    return {target=300,final=id==202 and "shells" or (low and "radiant" or "imperial"),
        mithril="heavy",middle=low and "thoriumbracers" or "imperial",under50=low and "boots" or "imperial",
        boots=false,safe=false,extras={},learnedRecipes={},recipeIDs={}}
end
function A.SaveProfile()
    local db=A.db
    db.profileSettings=db.profileSettings or {}
    local data={}
    for _,k in ipairs(profileFields) do data[k]=db[k] end
    db.profileSettings[A.Profile().id]=data
end
function A.SelectProfile(id)
    if not A.profileByID[id] then return end
    if A.AH.quote or A.AH.scanning or A.Trainer.busy or (UnitCastingInfo and UnitCastingInfo("player")) then say(tr("Finish crafting, training or AH purchases before switching professions.")) return end
    if A.db.profileID then A.SaveProfile() end
    A.db.profileID=id
    local data=A.db.profileSettings and A.db.profileSettings[id] or defaultProfile(id)
    for _,k in ipairs(profileFields) do A.db[k]=data[k] end
    A.db.extras=A.db.extras or {}; A.db.target=A.db.target or 300
    A.Tracker.EndBatch()
    A.Tracker.seen={} A.Tracker.recent={} A.Tracker.fallback={} A.Tracker.waiting={} A.Tracker.latest=nil
    A.Tracker.Init(A.Skill(id))
    A.AH.rows={} A.AH.materialSource=nil A.AH.StopScan()
    if A.AH.ui then A.AH.ui:Hide() end
    if A.routeOptions then A.routeOptions:Hide() end
    A.selected=nil A.followCurrent=true A.view="remaining" A.professionClosed=false
    A.ScanBags() A.Refresh()
end
function A.ProfileCaption(p,selected)
    local n,cap=A.Skill(p.id)
    local learned=type(n)=="number" and n>0
    local color=learned and "|cff70dc91" or "|cffb1b8c2"
    local status=learned and tostring(n).."/"..tostring(cap or 300) or tr("Not learned")
    return color..(selected and "> " or "")..A.ProfileName(p).."  "..status.."|r"
end
function A.UpdateProfilePicker()
    local f=A.profilePicker
    if not f then return end
    for _,p in ipairs(A.profiles) do
        local selected=p.id==A.Profile().id
        local b=f.buttons[p.id]
        b:SetText(A.ProfileCaption(p,selected))
        if selected then b.selection:Show() else b.selection:Hide() end
    end
end
function A.ShowProfiles()
    if A.profilePicker and A.profilePicker:IsShown() then A.profilePicker:Hide() return end
    if not A.profilePicker then
        local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
        A.profilePicker=f
        f:SetSize(550,340); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG")
        f:SetClampedToScreen(true); f:EnableMouse(true)
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
        f:SetBackdropColor(.045,.065,.09,1); f:SetBackdropBorderColor(.5,.6,.7,1)
        local title=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",15,-14); title:SetText(tr("Select profession"))
        local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
        f.buttons={}
        for i,p in ipairs(A.profiles) do
            local id=p.id
            local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
            b:SetSize(254,34); b:SetPoint("TOPLEFT",15+((i-1)%2)*266,-45-math.floor((i-1)/2)*41)
            local marker=b:CreateTexture(nil,"OVERLAY")
            marker:SetColorTexture(1,.79,.27,1); marker:SetSize(3,22)
            marker:SetPoint("LEFT",b,"LEFT",5,0); marker:Hide()
            b.selection=marker
            b:SetScript("OnClick",function() A.SelectProfile(id); f:Hide() end)
            f.buttons[id]=b
        end
        local legend=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        legend:SetPoint("BOTTOMLEFT",15,15)
        legend:SetText(tr("|cff70dc91Learned|r   |cffb1b8c2Not learned|r   |cffffc946> Selected|r"))
    end
    local f=A.profilePicker
    A.UpdateProfilePicker()
    f:Show()
end
function A.FromSkill()
    return A.db.manualSkill or A.Skill(A.Profile().id) or 1
end
function A.Refresh()
    if not A.db then return end
    if not A.frame then A.Keep.Update() return end
    local f=A.frame
    local steps=A.GetSteps(A.db)
    local from=A.FromSkill()
    local actual,maximum=A.Skill(A.Profile().id)
    local mining=A.Skill(186)
    f.skillText:SetText(A.ProfileName(A.Profile())..": "..(actual and (actual.."/"..(maximum or 300)) or tr("not detected – choose starting skill"))
        .."   |   Mining: "..(mining or tr("not detected")).."   |   "..(A.db.manualSkill and tr("Manual plan") or tr("Automatic skill"))
        .."   |   WoW-Professions, "..A.sourceDate)
    if not f.from:HasFocus() then f.from:SetText(tostring(from)) end
    if not f.target:HasFocus() then f.target:SetText(tostring(A.db.target)) end
    if f.profileButton then f.profileButton:SetText(tr("Change: ")..A.ProfileName(A.Profile())) end
    A.DrawCraft()
    f.bank:SetChecked(A.db.includeBank)
    f.smelt:SetChecked(A.db.smelt)
    f.missing:SetChecked(A.db.onlyMissing)
    local owned=A.Owned()
    local counts,prep,active,prepIndex,progress=A.CurrentPlan(steps,from,A.db.target,owned,A.db.extras)
    if actual==from and not A.db.manualSkill then A.Keep.Build(steps,actual,counts) else A.Keep.Update() end
    A.DrawSteps(steps,from,counts,prep,active,prepIndex,progress)
    local selected
    local previous=A.selected
    if A.followCurrent then
        selected=active and steps[active] or nil
    else
        for _,s in ipairs(steps) do if s.key==A.selected then selected=s break end end
        if not selected then selected=active and steps[active] or nil end
    end
    A.selected=selected and selected.key
    if A.followCurrent and active and previous~=A.selected then
        local offset=max(0,min((active-1)*46,(#steps*46)-296))
        f.stepScroll:SetVerticalScroll(offset)
    end
    -- Redraw once to show the initial active-row selection.
    if selected then A.DrawSteps(steps,from,counts,prep,active,prepIndex,progress) end
    local known,done=A.KnownRecipes(steps)
    local input=steps
    local single=A.view=="single" and selected~=nil
    if single then
        input={selected}
        local q=counts[selected.key] or 0
        -- Previewing a completed interval must not recreate its original batch.
        -- Explicitly inspecting an out-of-goal future step is still useful.
        if from<selected.lo and A.db.target<=selected.lo then
            q=max(0,selected.qty+(A.db.extras[selected.key] or 0))
        end
        counts[selected.key]=q
        local p=prep[selected.key]
        f.planTitle:SetText((p and p.required>0 and tr("STOCK: ") or (selected.lo.."-"..selected.hi.."  "))..A.StepName(selected))
    else
        f.planTitle:SetText(tr("MATERIALS  ")..from.." → "..A.db.target)
    end
    local req,used,_,toMake=A.Planner.Requirements(input,from,A.db.target,owned,{
        single=single,counts=counts,quests=A.db.quests,known=known,questsDone=done})
    local rows=A.Planner.Allocate(req,owned,{smelt=A.db.smelt,mining=mining or 0,vendorCoal=true})
    A.lastRows=rows
    A.lastGrinding=toMake
    A.DrawMaterials(rows)
    local notes={}
    if selected then
        local p=prep[selected.key]
        if p and p.required>0 then
            notes[#notes+1]=tr("For later recipes: ")..p.have.."/"..p.required..tr(" finished components in stock. Missing ")..p.missing..tr(" pcs.")
        elseif progress and progress[selected.key] then
            local i=progress[selected.key]
            if i.historical then notes[#notes+1]=tr("Step completed before tracking was installed.")
            else notes[#notes+1]=tr("Recorded: ")..i.done.."/"..i.goal..tr(" crafts. Skill goal: ")..min(selected.hi,A.db.target).."." end
            if selected.note then notes[#notes+1]=selected.note end
        elseif selected.note then notes[#notes+1]=selected.note end
    end
    local grinding={}
    for id,n in pairs(used) do grinding[#grinding+1]=n.." "..A.ItemName(id) end
    table.sort(grinding)
    if #grinding>0 then notes[#notes+1]=tr("In stock, deducted from requirements: ")..table.concat(grinding,", ").."." end
    local make={}
    for id,n in pairs(toMake) do make[#make+1]=n.." "..A.ItemName(id) end
    table.sort(make)
    if #make>0 then notes[#notes+1]=tr("Planned components: ")..table.concat(make,", ")..tr(". Raw materials are included in the table.") end
    if A.inventoryError then notes[#notes+1]=A.inventoryError end
    f.note:SetText(table.concat(notes,"\n"))
    local bankText
    if not A.db.bankTime then
        bankText=tr("|cffffbc64Bank: not scanned. Open your bank once. Shortages exclude bank stock until then.|r")
    else
        bankText="Bank: "..(A.bankOpen and tr("open") or tr("saved snapshot"))..tr("  |  Last scanned ")..date("%d/%m %H:%M",A.db.bankTime)..tr("  |  Own character only; no alts, mail or guild bank.")
    end
    f.bankText:SetText(bankText)
    if not f.qtyLabel then
        f.qtyLabel=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        f.qtyLabel:SetPoint("TOPLEFT",20,-642)
        f.qtyLabel:SetWidth(124) f.qtyLabel:SetJustifyH("LEFT")
        local function btn(x,w,label,fn)
            local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
            b:SetPoint("TOPLEFT",x,-637) b:SetSize(w,23) b:SetText(label) b:SetScript("OnClick",fn)
        end
        btn(151,30,"-",function() A.AdjustCount(-1) end)
        btn(187,30,"+",function() A.AdjustCount(1) end)
        btn(227,78,tr("Reset"),function() if A.selected then A.db.extras[A.selected]=nil A.Refresh() end end)
    end
    if selected then
        local q=single and counts[selected.key] or (counts[selected.key] or A.Planner.CraftCount(selected,from,A.db.target))
        f.qtyLabel:SetText(tr("Selected step: approx. ")..q..tr(" pcs."))
    else f.qtyLabel:SetText(tr("No active step")) end
    if A.profilePicker and A.profilePicker:IsShown() then A.UpdateProfilePicker() end
    if A.DrawWizard then A.DrawWizard() end
    if A.AH.ui and A.AH.ui:IsShown() then A.AH.Draw() end
end

function A.AdjustCount(delta)
    if not A.selected then return end
    local steps=A.GetSteps(A.db)
    local _,prep=A.CurrentPlan(steps,A.FromSkill(),A.db.target,A.Owned(),A.db.extras)
    local p=prep[A.selected]
    if p and p.required>0 and p.missing>0 then
        say(tr("Preparation counts are automatically calculated from inventory and later recipes."))
        return
    end
    A.db.extras[A.selected]=(A.db.extras[A.selected] or 0)+delta
    A.Refresh()
end
function A.IsVisible()
    return (A.frame and A.frame:IsShown()) or (A.wizard and A.wizard:IsShown())
end
function A.Toggle()
    if not A.db then return end
    A.MakeUI()
    A.MakeWizard()
    if A.IsVisible() then
        A.frame:Hide() A.wizard:Hide()
        if A.routeOptions then A.routeOptions:Hide() end
    else
        A.db.manualSkill=nil A.view="remaining" A.followCurrent=true
        A.ScanBags() A.ScanBank() A.wizard:Show()
        if A.Trainer.IsOpen() then A.Trainer.Prepare() end
        A.Refresh()
    end
end

local function command(msg)
    msg=(msg or ""):lower():match("^%s*(.-)%s*$")
    if msg=="professions" or msg=="profession" then A.ShowProfiles() return end
    for _,p in ipairs(A.profiles) do if msg==p.name:lower() or msg==p.slug or msg==A.ProfileName(p):lower() then A.SelectProfile(p.id) return end end
    local way=msg:match("^way%s+(%S+)$")
    if way then
        local kinds={gather="gather",quest="quest:"..A.Profile().id,ah="ah",bank="bank",mail="mail",trainer="trainer",anvil="anvil",forge="forge",flux=2880,hammer=5956,coal=3857,widget=16042,tube=16047}
        local k=kinds[way]
        if k then
            if k=="trainer" then
                local kind,tier=A.Nav.TrainingDestination()
                if kind then A.Nav.Go(kind,tier) else say(tr("The profession is already at 300.")) end
            else A.Nav.Go(k) end
        else say("Way: ah, bank, mail, trainer, gather, quest, anvil, forge, flux, hammer, coal, widget, tube") end
        return
    end
    local skill=msg:match("^skill%s+(%d+)$")
    local target=msg:match("^mål%s+(%d+)$") or msg:match("^goal%s+(%d+)$")
    if skill then A.db.manualSkill=max(1,min(300,tonumber(skill))) A.followCurrent=true A.selected=nil A.Refresh()
    elseif target then A.db.target=max(2,min(300,tonumber(target))) A.Refresh()
    elseif msg=="auto" then A.db.manualSkill=nil A.followCurrent=true A.selected=nil A.Refresh()
    elseif msg=="trainer" then A.Trainer.Debug()
    elseif msg=="debug" then
        say("Version "..A.version.." | Interface "..tostring(select(4,GetBuildInfo())).." | "..A.ProfileName(A.Profile()).." "..tostring(A.Skill(A.Profile().id)).." | Mining "..tostring(A.Skill(186)))
        say("Bank "..(A.db.bankTime and date("%d/%m %H:%M",A.db.bankTime) or tr("not scanned"))..tr(" | Bank open: ")..tostring(A.bankOpen))
        say("Tracker: "..tostring(A.db.tracker and A.db.tracker.start)..tr(" | Recorded for selected step: ")..tostring(A.Tracker.Count(A.selected)))
        local t=A.CraftState()
        say(tr("Action: ")..(t.reason or "craft").." | "..(t.step and A.StepName(t.step) or "-").." | "..tostring(t.step and t.step.spell or "-").." | "..t.status)
    elseif msg=="bug" or msg=="report" then A.ShowBugReport()
    elseif msg=="help" then say(tr("Use /ph to open the guide. Follow the next action. Use /ph bug to report an issue."))
    else A.Toggle() end
end

local events=CreateFrame("Frame")
local pending=false
local function schedule(delay)
    if pending then return end
    pending=true
    C_Timer.After(delay or 0.2,function()
        pending=false
        if not A.db then return end
        A.ScanBags()
        if A.bankOpen then A.ScanBank() end
        if A.IsVisible() then A.Refresh() else A.Keep.Update() end
    end)
end
-- Wait for all startup addons, regardless of load order.
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent",function(self,event,...)
    if event=="PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        SLASH_PROFESSIONHELPER1="/ph"
        SLASH_PROFESSIONHELPER2="/professionhelper"
        SLASH_PROFESSIONHELPER3="/profh"
        local loaded=(C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
        if loaded and loaded("ForeverProfessionMaster") then
            local function explain()
                if A.locale=="deDE" then
                    say("Pausiert. Deaktiviere ForeverProfessionMaster unter Esc > AddOns und gib /reload ein.")
                else
                    say("Paused while ForeverProfessionMaster is active. Disable it in Esc > AddOns and type /reload to use ProfessionHelper.")
                end
            end
            SlashCmdList.PROFESSIONHELPER=explain
            explain()
            return
        end
        ProfessionHelperDB=ProfessionHelperDB or {}
        A.db=ProfessionHelperDB
        for k,v in pairs(defaults) do if A.db[k]==nil then A.db[k]=v end end
        A.db.bank=A.db.bank or {}
        A.db.extras=A.db.extras or {}
        if A.db.craftGuideVersion~="0.1.2" then
            A.db.manualSkill=nil
            A.db.craftGuideVersion="0.1.2"
        end
        A.view="single"
        A.followCurrent=true
        SlashCmdList.PROFESSIONHELPER=command
        for _,ev in ipairs({"GET_ITEM_INFO_RECEIVED","PLAYER_LOGOUT","PLAYER_LEVEL_UP","AUCTION_HOUSE_SHOW","ZONE_CHANGED_NEW_AREA","PLAYER_MAP_CHANGED","MAIL_SHOW","MAIL_CLOSED","MAIL_INBOX_UPDATE","PLAYER_ENTERING_WORLD","BAG_UPDATE","BAG_UPDATE_DELAYED","BANKFRAME_OPENED","BANKFRAME_CLOSED","PLAYERBANKSLOTS_CHANGED","BANK_TABS_CHANGED","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE","TRADE_SKILL_LIST_UPDATE","TRADE_SKILL_DATA_SOURCE_CHANGED","NEW_RECIPE_LEARNED","QUEST_TURNED_IN","CHAT_MSG_SKILL","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_STOP","TRADE_SKILL_CRAFT_BEGIN","TRADE_SKILL_ITEM_CRAFTED_RESULT","UPDATE_TRADESKILL_CAST_STOPPED"}) do
            -- Register only events exposed by this client; no hard load error
            -- if an optional profession/bank event is renamed in a patch.
            pcall(self.RegisterEvent,self,ev)
        end
        A.Keep.Init()
        A.Vendor.Init()
        self:RegisterEvent("MERCHANT_SHOW")
        A.AH.Init()
        A.Trainer.Init()
        say(tr("Loaded. Open with the minimap button or /ph. Visit your bank to save its inventory."))
        if not A.db.profileID then
            local first=164
            for _,p in ipairs(A.profiles) do if A.Skill(p.id) then first=p.id break end end
            A.SelectProfile(first)
        end
        A.Tracker.Init(A.Skill(A.Profile().id))
        A.InitMinimap()
        schedule()
    elseif event=="MERCHANT_SHOW" then
        A.ScanBags()
        A.Keep.Update()
        A.Keep.Warn()
    elseif event=="PLAYER_LOGOUT" then A.SaveProfile()
    elseif event=="AUCTION_HOUSE_SHOW" then
        A.Nav.Record("ah") schedule()
    elseif event=="MAIL_SHOW" then
        A.Nav.Record("mail")
        A.ScanBags() A.mailOpen=true schedule()
    elseif event=="MAIL_CLOSED" then
        A.ScanBags() A.mailOpen=false schedule()
    elseif event=="BANKFRAME_OPENED" then
        A.Nav.Record("bank")
        A.bankOpen=true
        schedule(0.5)
        -- Bank contents can arrive after BANKFRAME_OPENED. Re-read once later;
        -- BAG_UPDATE_DELAYED handles subsequent transfers in the same visit.
        C_Timer.After(1,function() if A.bankOpen then schedule(0.1) end end)
    elseif event=="BANKFRAME_CLOSED" then
        -- Some clients still expose the final bank contents during this event.
        -- CanUseBank prevents overwriting the cache if access has ended.
        A.ScanBank()
        A.bankOpen=false
        schedule(0.1)
    else
        if event=="TRADE_SKILL_SHOW" then A.professionClosed=false end
        if event=="TRADE_SKILL_CLOSE" then A.professionClosed=true end
        if (event=="UNIT_SPELLCAST_SUCCEEDED" or event=="UNIT_SPELLCAST_STOP") and (...)~="player" then return end
        if event=="UNIT_SPELLCAST_SUCCEEDED" then A.Tracker.SpellSucceeded(...)
        elseif event=="TRADE_SKILL_CRAFT_BEGIN" then A.Tracker.CraftBegin(...)
        elseif event=="TRADE_SKILL_ITEM_CRAFTED_RESULT" then A.Tracker.CraftResult(...)
        elseif event=="UPDATE_TRADESKILL_CAST_STOPPED" then A.Tracker.EndBatch() end
        if A.bankOpen and (event=="BAG_UPDATE" or event=="BAG_UPDATE_DELAYED" or event=="PLAYERBANKSLOTS_CHANGED" or event=="BANK_TABS_CHANGED") then
            -- Commit immediately: the player may close the bank before the
            -- debounced refresh runs, including immediately after a withdrawal.
            A.ScanBags()
            A.ScanBank()
        end
        schedule()
    end
end)

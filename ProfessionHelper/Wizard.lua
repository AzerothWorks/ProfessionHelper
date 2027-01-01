local A=ProfessionHelper
local tr=A.L
local min,max,floor=math.min,math.max,math.floor
local GOLD={.96,.76,.38}
local WHITE={.92,.94,.96}
local MUTED={.65,.72,.80}
local GREEN={.46,.86,.61}
local function label(p,x,y,w,size,color)
    local f=p:CreateFontString(nil,"OVERLAY")
    f:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size,"")
    f:SetPoint("TOPLEFT",p,"TOPLEFT",x,y) f:SetWidth(w) f:SetJustifyH("LEFT") f:SetJustifyV("TOP")
    f:SetTextColor(unpack(color or WHITE)) return f
end
local function button(p,x,y,w,h,title,fn)
    local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT",p,"TOPLEFT",x,y) b:SetSize(w,h) b:SetText(title)
    b:SetScript("OnClick",fn) return b
end
local function panel(p,x,y,w,h,color)
    local f=CreateFrame("Frame",nil,p,"BackdropTemplate")
    if x then f:SetPoint("TOPLEFT",p,"TOPLEFT",x,y) end f:SetSize(w,h)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(unpack(color or {.08,.11,.14,.98}))
    f:SetBackdropBorderColor(.26,.32,.38,1) return f
end
local function edit(p,x,y,w)
    local e=CreateFrame("EditBox",nil,p,"InputBoxTemplate")
    e:SetPoint("TOPLEFT",p,"TOPLEFT",x,y) e:SetSize(w,26) e:SetAutoFocus(false)
    e:SetNumeric(true) e:SetMaxLetters(3)
    return e
end
-- Limit a refill to this step even when the overall target is 300.
-- Revalidate against live skill before quoting or purchasing on the AH.
function A.EnchantRows(key)
    if A.Profile().id~=333 or A.db.manualSkill then return {} end
    local rank=A.Skill(333)
    if not rank then return {} end
    local step=A.ActiveStep(A.Profile().steps(A.db),rank,A.db.target)
    if not step or not step.enchant or step.key~=key then return {} end
    local count=max(1,A.Planner.CraftCount(step,rank,A.db.target)+((A.db.extras or {})[key] or 0))
    local req={}
    for _,m in ipairs(step.mats) do req[m[1]]=(req[m[1]] or 0)+m[2]*count end
    return A.Planner.Allocate(req,A.Owned(),{smelt=false})
end
function A.GoalRows()
    local rank=A.Skill(A.Profile().id)
    if not rank then rank=1 end
    local steps=A.GetSteps(A.db)
    local owned=A.Owned()
    local cnt=A.CurrentPlan(steps,rank,A.db.target,owned,A.db.extras)
    local known,done=A.KnownRecipes(steps)
    local req=A.Planner.Requirements(steps,rank,A.db.target,owned,{counts=cnt,quests=A.db.quests,known=known,questsDone=done})
    return A.Planner.Allocate(req,owned,{smelt=A.db.smelt,mining=A.Skill(186) or 0,vendorCoal=true})
end
function A.SetGoal(value)
    local v=tonumber(value)
    if v then A.db.target=min(300,max(1,floor(v))) end
    A.db.manualSkill=nil A.view="remaining" A.followCurrent=true A.selected=nil
    if A.AH.ui and A.AH.ui:IsShown() then A.AH.ui:Hide() end
    A.ScanBags() A.Refresh()
end
function A.OpenShopping()
    A.view="remaining" A.followCurrent=true A.Refresh()
    A.AH.Open(true)
end
local function activeShortage(step,qty)
    local bank,smelt,missing={}, {}, {}
    if not step then return bank,smelt,missing end
    for _,m in ipairs(step.mats) do
        local id,n=m[1],m[2]
        local have=A.bags[id] or 0
        if have<n or (A.MiningOpen() and have<(qty or 1)*n) then
            local b=A.db.includeBank and (A.db.bank[id] or 0) or 0
            local need=max(n, (qty or 1)*n)-have
            if b>0 then bank[#bank+1]=A.ItemName(id).." × "..min(b,need) end
            if b<need then
                local row=A.wizardRows[id]
                if row and row.smelt>0 then smelt[#smelt+1]=id
                else missing[#missing+1]=A.ItemName(id) end
            end
        end
    end
    return bank,smelt,missing
end
function A.OpenMining()
    if C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then
        local ok,r=pcall(C_TradeSkillUI.OpenTradeSkill,186)
        if ok and r~=false then return end
    end
    print(tr("|cffedb854ProfessionHelper:|r Open Mining / Smelting at a forge."))
end
function A.MakeWizard()
    if A.wizard then return end
    local f=CreateFrame("Frame","ProfessionHelperWizard",UIParent,"BackdropTemplate")
    A.wizard=f
    f:SetSize(650,697) f:SetPoint("CENTER")
    f:SetScale(min(1,(UIParent:GetWidth()-36)/650,(UIParent:GetHeight()-36)/697))
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(.045,.065,.09,.98) f:SetBackdropBorderColor(.32,.39,.45,1)
    f:SetFrameStrata("HIGH") f:SetClampedToScreen(true) f:SetMovable(true) f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local p,_,rp,x,y=self:GetPoint() A.db.wizardPosition={p,rp,x,y}
    end)
    if A.db.wizardPosition then local p=A.db.wizardPosition f:ClearAllPoints() f:SetPoint(p[1],UIParent,p[2],p[3],p[4]) end
    f:SetScript("OnHide",function() if A.AH.ui then A.AH.ui:Hide() end if A.routeOptions then A.routeOptions:Hide() end end)
    tinsert(UISpecialFrames,"ProfessionHelperWizard")
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton") close:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    label(f,16,-14,355,20,GOLD):SetText("ProfessionHelper  |cffa4aab4"..A.version.."|r")
    f.profileButton=button(f,374,-10,242,28,tr("Select profession"),A.ShowProfiles)
    f.skill=label(f,16,-43,350,13,MUTED)
    f.rankSwitch=button(f,374,-39,242,24,"",function() if f.rankFn then f.rankFn() end end)
    f.rankSwitch:Hide()
    label(f,16,-72,132,14):SetText(tr("Train to skill"))
    f.goal=edit(f,149,-67,62) f.goal:SetText(tostring(A.db.target))
    f.goal:SetScript("OnEnterPressed",function(self) local n=self:GetText() self:ClearFocus() A.SetGoal(n) end)
    f.goal:SetScript("OnEscapePressed",function(self) self:ClearFocus() A.Refresh() end)
    button(f,220,-66,112,27,tr("Set goal"),function() local n=f.goal:GetText() f.goal:ClearFocus() A.SetGoal(n) end)
    f.routeOptions=button(f,350,-66,210,27,tr("Route options"),A.ShowRouteOptions)
    f.presets={}
    for i,n in ipairs({75,150,225,300}) do
        f.presets[i]=button(f,16+(i-1)*155,-99,150,24,tostring(n),function() A.SetGoal(n) end)
    end
    f.list=button(f,16,-136,236,29,tr("Materials to goal"),A.OpenShopping)
    f.shopping=label(f,264,-139,365,12,MUTED)
    -- All sources visible at once, with shortages at the top. No second
    -- material list is required to discover the vendor items.
    local mats=panel(f,16,-178,618,210,{.08,.11,.14,.98})
    for _,h in ipairs({{8,168,tr("Material (* smelting)")},{181,48,tr("Need")},{231,48,tr("Bags")},{281,48,"Bank"},{331,48,tr("Smelt")},{381,55,tr("Buy")},{441,145,tr("Location / status")}}) do
        label(mats,h[1],-7,h[2],11,GOLD):SetText(h[3])
    end
    local sc=CreateFrame("ScrollFrame",nil,mats,"UIPanelScrollFrameTemplate")
    sc:SetPoint("TOPLEFT",6,-25) sc:SetSize(592,175)
    local child=CreateFrame("Frame",nil,sc) child:SetSize(592,1) sc:SetScrollChild(child)
    f.matChild=child f.matScroll=sc f.matWidgets={}
    f.matEmpty=label(child,4,-12,570,13,MUTED)
    local card=panel(f,16,-398,618,177,{.10,.14,.18,.98})
    f.stage=label(card,12,-10,594,11,GOLD)
    f.title=label(card,12,-30,594,20)
    f.title:SetHeight(31)
    f.detail=label(card,12,-65,594,13)
    f.detail:SetHeight(64)
    f.action=button(card,12,-133,594,34,tr("Open ")..A.ProfileName(A.Profile()),function() if f.actionFn then f.actionFn() end end)
    f.proceed=button(card,314,-133,292,34,"",function() if f.proceedFn then f.proceedFn() end end)
    f.proceed:Hide()
    f.seedLabel=label(card,12,-130,190,12)
    f.seedLabel:SetText(tr("Already crafted:"))
    f.seed=edit(card,199,-125,58)
    f.seedSave=button(card,269,-125,142,30,tr("Save count"),function()
        local n=tonumber(f.seed:GetText())
        if n and f.seedKey then f.seed:ClearFocus() A.Tracker.SetCount(f.seedKey,n) end
    end)
    f.seed:SetScript("OnEnterPressed",function() local n=tonumber(f.seed:GetText()) if n and f.seedKey then f.seed:ClearFocus() A.Tracker.SetCount(f.seedKey,n) end end)
    f.stop=button(f,16,-588,85,27,"Stop",A.StopCrafting)
    f.extra=button(f,107,-588,220,27,tr("Craft now"),function() if f.extraFn then f.extraFn() end end)
    button(f,505,-588,129,27,tr("Report bug"),A.ShowBugReport)
    f.nav=button(f,333,-588,165,27,"/way",function() if f.navKind then A.Nav.Go(f.navKind,f.navRank) end end)
    f.navText=label(f,16,-620,618,11,GOLD)
    f.navText:SetHeight(17)
    f.keep=label(f,16,-671,454,12,{1,.39,.27})
    f.keep:SetHeight(22)
    f.keepButton=button(f,472,-664,162,25,tr("Show keep list"),function() A.Keep.Warn() end)
    f.bankLine=label(f,16,-644,435,10,MUTED)
    f.bankToggle=button(f,459,-638,175,23,"",function()
        -- Discard the open shopping quote before changing its inventory basis.
        if A.AH.ui and A.AH.ui:IsShown() then A.AH.ui:Hide() end
        A.db.includeBank=not A.db.includeBank
        A.ScanBags()
        A.Refresh()
    end)
    f:Hide()
end
function A.DrawWizardMaterials(f,rows,seed)
    local list=A.MaterialRows(rows)
    f.matEmpty:SetText(#list==0 and tr("No materials missing for this goal.") or "")
    for i,r in ipairs(list) do
        local w=f.matWidgets[i]
        if not w then
            w=CreateFrame("Frame",nil,f.matChild)
            w:SetPoint("TOPLEFT",0,-(i-1)*25) w:SetSize(592,25)
            local bg=w:CreateTexture(nil,"BACKGROUND") bg:SetAllPoints()
            bg:SetColorTexture(.14,.18,.23,i%2==0 and .85 or .45)
            w.name=label(w,2,-6,170,12)
            w.need=label(w,175,-6,47,12)
            w.bags=label(w,225,-6,47,12)
            w.bank=label(w,275,-6,47,12)
            w.smelt=label(w,325,-6,47,12)
            w.buy=label(w,375,-6,56,12)
            w.route=button(w,434,-1,155,23,"",function()
                local row=w.data
                if not row then return end
                if row.kind=="npc" then A.Nav.Go(row.id)
                elseif row.kind=="ah" then
                    if A.AH.IsOpen() then A.OpenShopping() else A.Nav.Go("ah") end
                elseif row.kind=="mail" then A.Nav.Go("mail")
                elseif row.kind=="bank" then A.Nav.Go("bank")
                elseif row.kind=="forge" then A.Nav.Go("forge") end
            end)
            f.matWidgets[i]=w
        end
        w.data=r
        w.name:SetText((r.buy>0 and "|cffffd18a" or "|cffe7edf2")..r.name.."|r"..(r.intermediate and " |cff9aa6b2*|r" or ""))
        w.need:SetText(tostring(r.need)) w.bags:SetText(tostring(r.bags))
        w.bank:SetText(A.db.includeBank and tostring(r.bank) or "—")
        w.smelt:SetText(r.smelt>0 and ("+"..r.smelt) or "—")
        w.buy:SetText(r.buy>0 and ("|cffff7777"..r.buy.."|r") or (r.post>0 and "|cfff5c86c0|r" or "|cff75db9c0|r"))
        local caption=({npc="NPC /way",ah=A.AH.IsOpen() and tr("Buy on AH") or "AH /way",mail=tr("Mail × ")..r.post,
            bank="Bank × "..r.bankNeed,forge=tr("/way to forge"),ready="OK"})[r.kind]
        if r.buy>0 and r.post>0 then caption=caption..tr(" + mail ")..r.post end
        w.route:SetText(caption) w.route:SetEnabled(r.kind~="ready" and not seed)
        w:Show()
    end
    for i=#list+1,#f.matWidgets do f.matWidgets[i]:Hide() end
    f.matChild:SetHeight(max(1,#list*25))
end
function A.DrawWizard()
    local f=A.wizard
    if not f or not f:IsShown() then return end
    local t=A.CraftState(true)
    f.keep:SetText(A.Keep.Label(t))
    f.keepButton:SetEnabled(A.Keep.HasItems())
    A.wizardRows=A.GoalRows()
    local missing,quantity,reserved=0,0,0
    local list=A.AH.MakeRows(A.wizardRows)
    local vendors=A.Nav.Vendors(A.wizardRows)
    local vendor
    local profileID=A.Profile().id
    local firstAid=profileID==129
    local canChoose=A.Trainer.CanChoose(t.rank,t.cap)
    local mode=canChoose and A.Trainer.Choice(t.cap)
    local continuing=mode=="continue"
    local preferCurrent=firstAid or continuing or (t.rank and t.cap and t.rank<t.cap
        and A.db.target>t.cap and not A.Trainer.LevelEligible(t.cap))
    -- First Aid books have dedicated rankbook and schematic actions.
    -- Keep them in the goal totals, without routing to a future book.
    local function deferred(id)
        return id==A.Profile().book or (firstAid and (id==16112 or id==16113))
    end
    local priority={[5956]=1,[2880]=2,[3857]=3,[16042]=4,[16047]=5}
    table.sort(vendors,function(a,b) return (priority[a.id] or 99)<(priority[b.id] or 99) end)
    for _,v in ipairs(vendors) do
        if not deferred(v.id) and (v.id~=16047 or (t.rank or 0)>=275) then vendor=v break end
    end
    for _,r in ipairs(list) do missing=missing+1 quantity=quantity+r.qty end
    for id,n in pairs(A.db.ahPending or {}) do
        reserved=reserved+min(n,(A.wizardRows[id] and A.wizardRows[id].missing) or 0)
    end
    A.DrawWizardMaterials(f,A.wizardRows,t.reason=="seed")
    f.profileButton:SetText(tr("Change: ")..A.ProfileName(A.Profile()))
    f.routeOptions:SetShown(A.Profile().id==164 or A.Profile().id==202)
    f.skill:SetText("Skill: "..(t.rank or "—").."/"..(t.cap or "—")..tr("   |   Goal: ")..A.db.target)
    if not f.goal:HasFocus() then f.goal:SetText(tostring(A.db.target)) end
    local totalTypes=missing+#vendors
    f.shopping:SetText(totalTypes>0 and (totalTypes..tr(" items to buy · ")..missing.." AH / "..#vendors.." NPC") or (reserved>0 and tr("Items in incoming mail") or tr("|cff75db9cNo purchases needed|r")))
    f.list:SetEnabled(t.reason~="seed")
    f.list:SetText(A.AH.IsOpen() and tr("Shopping and prices") or tr("Full shopping list"))
    f.bankToggle:SetText(A.db.includeBank and tr("Skip bank") or tr("Include bank"))
    f.bankLine:SetText(A.db.includeBank and (A.db.bankTime and tr("Bank: saved inventory included") or tr("Bank: visit first to avoid unnecessary purchases.")) or tr("Bank: not included"))
    f.extra:Hide() f.extraFn=nil
    f.navKind=nil f.navRank=nil f.navDestination=nil f.navText:SetText("") f.nav:SetEnabled(false)
    local function nav(kind,rank)
        f.navKind=kind f.navRank=rank
        local d=A.Nav.Nearest(kind,rank)
        f.navDestination=d
        f.navText:SetText(A.Nav.Label(d))
        f.nav:SetEnabled(d~=nil)
        return d and function() A.Nav.Go(kind,rank) end or nil
    end
    f.seedLabel:Hide() f.seed:Hide() f.seedSave:Hide()
    f.proceed:Hide() f.proceedFn=nil
    f.action:SetWidth(594)
    f.action:Show() f.action:SetEnabled(true)
    f.craftAmount=t.batch
    local function nextAction(stage,title,detail,action,fn)
        -- Explicit destination at the top of the main card, not only in the footer.
        if action and action:match("^/way") and f.navDestination and fn then
            local d=f.navDestination
            detail=tr("Go to: ")..A.Nav.Label(d).."\n"..(detail or "")
            action=tr("/way to ")..d.name
        end
        f.stage:SetText(stage) f.title:SetText(title) f.detail:SetText(detail)
        if not fn and action and action:match("^/way") then action=tr("No known location · see instructions") end
        f.action:SetText(action or "") f.actionFn=fn f.action:SetEnabled(fn~=nil)
    end
    local cast=UnitCastingInfo and UnitCastingInfo("player")
    local function train() A.Trainer.Choose(profileID,t.cap,"train") end
    local function proceed() A.Trainer.Choose(profileID,t.cap,"continue") end
    f.rankSwitch:Hide() f.rankFn=nil
    if mode and not cast and not A.Trainer.busy then
        f.rankSwitch:SetText(continuing and tr("Train next rank") or tr("Continue to ")..t.cap)
        f.rankFn=continuing and train or proceed
        f.rankSwitch:Show()
    end
    f.stop:SetEnabled(cast~=nil or A.Tracker.batch~=nil)
    local trainer,trainerMsg,trainerState=A.Trainer.Find()
    A.Trainer.displayed=trainer
    local step=t.step
    local progress=t.progress
    local qty=step and (t.estimate) or 0
    local b,s,m=activeShortage(step,qty)
    local smelt=s[1] and A.SmeltState(A.wizardRows,s[1]) or nil
    local function smeltAction()
        if not smelt then return false end
        local name=A.ItemName(smelt.id)
        local detail=(smelt.id~=smelt.root and (tr("For ")..A.ItemName(smelt.root)..": ") or "")..smelt.materials
        nav("forge")
        if smelt.reason=="bank" then
            nextAction(tr("MATERIALS"),tr("Collect for smelting"),smelt.bank..tr(" in the bank. Move to bags."),tr("/way to bank"),nav("bank"))
        elseif smelt.reason=="open" then
            nextAction(tr("SMELTING"),tr("Smelt ")..smelt.output.." × "..name,detail..tr(". Open Mining at a forge."),tr("Open Mining / Smelting"),A.OpenMining)
        elseif smelt.reason=="recipe" then
            nextAction(tr("SMELTING"),tr("Learn smelting recipe for ")..name,tr("Mining is open, but the recipe is not learned. Visit a Mining trainer."),tr("Refresh"),function() A.ScanBags() A.Refresh() end)
        elseif smelt.reason=="space" then
            nextAction(tr("SMELTING"),name,tr("Free bag space. Keep the marked components."),tr("Refresh"),A.Refresh)
        elseif smelt.reason then
            nextAction(tr("SMELTING"),tr("Smelt ")..name,detail..tr(". Check materials, forge and Mining window."),tr("Refresh"),function() A.ScanBags() A.Refresh() end)
        else
            local output=smelt.batch*smelt.out
            nextAction(tr("SMELTING"),tr("Smelt ")..output.." × "..name,detail..". "..smelt.batch..tr(" crafts. The next step updates automatically."),tr("Smelt ")..output.." × "..name,function() A.SmeltCurrent(smelt) end)
        end
        return true
    end
    local description=step and (t.prep and tr("Save for later: ")..t.prep.have.."/"..t.prep.required..tr(" in stock.") or
        "Guide: "..(progress and progress.done or 0).."/"..(progress and progress.goal or qty)..tr(" crafted. Next skill goal: ")..t.goal..".") or ""
    if cast then
        nextAction(tr("CRAFTING"),step and A.StepName(step) or tr("Crafting in progress"),tr("Let the game finish crafting. The guide updates automatically."),tr("Wait…"),nil)
    elseif A.Trainer.IsOpen() and A.Trainer.busy then
        nextAction(tr("TRAINING"),tr("Training…"),A.Trainer.status or tr("Waiting for trainer."),tr("Wait…"),nil)
    elseif canChoose and not mode then
        local u=A.Trainer.RankInfo(t.cap)
        nextAction(tr("NEXT RANK"),u.name.." "..A.ProfileName(A.Profile()),
            tr("Train now or continue to your current skill cap. Your goal stays at ")..A.db.target..".",
            tr("Train next rank"),train)
        f.action:SetWidth(292)
        f.proceed:SetText(tr("Continue to ")..t.cap) f.proceedFn=proceed f.proceed:Show()
    elseif trainer and trainer.rank then
        nextAction(tr("TRAINING"),tr("Learn ")..trainer.name,
            tr("Trainer open: ")..(trainer.trainer or A.Trainer.NpcName())..tr("  |  Cost: ")..A.AH.Money(trainer.cost)..tr(". Learn the next rank before crafting more."),
            tr("Train next rank"),A.Trainer.Buy)
    elseif t.reason=="rankbook" then
        local id=A.Profile().book
        if (A.bags[id] or 0)>0 then
            nextAction(tr("RANK"),tr("Read ")..A.ItemName(id),tr("Right-click the book in your bags, then refresh."),tr("Refresh"),function() A.ScanBags() A.Refresh() end)
        elseif A.db.includeBank and (A.db.bank[id] or 0)>0 then
            nextAction(tr("RANK"),tr("Collect ")..A.ItemName(id),tr("The book is in the bank."),tr("/way to bank"),nav("bank"))
        else nextAction(tr("RANK"),tr("Buy ")..A.ItemName(id),A.Profile().bookNote or tr("Buy the book from a vendor or on the AH."),tr("/way to book vendor"),nav(id)) end
    elseif t.reason=="rankquest" then
        nextAction(tr("RANK QUEST"),tr("Unlock Artisan"),A.Profile().quest,tr("/way to quest giver"),nav("quest:"..A.Profile().id))
    elseif t.reason=="rank" then
        local upgrade=A.Trainer.RankInfo(t.cap)
        local title=upgrade and (tr("Learn ")..upgrade.name.." "..A.ProfileName(A.Profile())) or tr("Go to trainer")
        local detail=tr("Train the next skill rank before crafting more. Your current cap is ")..(t.cap or "?").."."
        local travel=nav("trainer",(t.cap or 0)+75)
        if A.Trainer.IsOpen() then
            detail=detail..tr(" Trainer open: ")..A.Trainer.NpcName()..". "..(trainerMsg or tr("The next rank is not listed by this trainer."))
            local destination=A.Nav.Nearest("trainer",(t.cap or 0)+75)
            if destination and destination.name~=A.Trainer.NpcName() then
                detail=tr("Learn the next rank before crafting more. You are at ")..A.Trainer.NpcName().."."
                nextAction(tr("TRAINING"),title,detail,tr("/way to trainer"),travel)
            else
                nextAction(tr("TRAINING"),title,detail,tr("Refresh trainer"),A.Trainer.Refresh)
            end
        else
            nextAction(tr("TRAINING"),title,detail,tr("/way to trainer"),travel)
        end
    elseif t.reason=="ranklevel" then
        nextAction(tr("TRAINING"),tr("Requires character level ")..t.requiredLevel,t.status,tr("Refresh"),function() A.Refresh() end)
    elseif t.reason=="seed" then
        nextAction(tr("FIRST TIME ONLY"),tr("Keep your progress"), tr("Older versions did not track craft counts. How many ")..A.StepName(step)..tr(" have you already crafted in this step?"),nil,nil)
        f.action:Hide() f.seedLabel:Show() f.seed:Show() f.seedSave:Show()
        if f.seedKey~=step.key then f.seed:SetText(tostring(progress.done)) end f.seedKey=step.key
    elseif t.reason=="done" then
        nextAction(tr("DONE"),tr("Goal reached!"),tr("The skill goal and all recorded guide steps are complete."),tr("Choose a higher goal"),function() f.goal:SetFocus() end)
    elseif trainer and not (continuing and (not t.blocked or t.reason=="open" or t.reason=="gather")) then
        nextAction(tr("TRAINING"),tr("Learn ")..trainer.name,
            tr("Trainer open: ")..(trainer.trainer or A.Trainer.NpcName())..tr("  |  Cost: ")..A.AH.Money(trainer.cost)..tr(". Only the displayed recipe/rank is purchased."),
            trainer.rank and tr("Train next rank") or tr("Learn recipe"),A.Trainer.Buy)
    elseif t.reason=="profession" then
        local travel=nav("trainer",75)
        local d=f.navDestination
        if A.Trainer.IsOpen() and not (trainerState=="absent" and d and d.name~=A.Trainer.NpcName()) then
            nextAction(tr("TRAINING"),tr("Learn ")..A.ProfileName(A.Profile()),trainerMsg or tr("The trainer is open. Scan the trainer's list."),tr("Refresh trainer"),A.Trainer.Refresh)
        else
            local detail=tr("Visit an apprentice trainer and learn the profession.")
            if A.Trainer.IsOpen() then detail=tr("This trainer does not offer Apprentice ")..A.ProfileName(A.Profile()).."." end
            nextAction(tr("TRAINING"),tr("Learn ")..A.ProfileName(A.Profile()),detail,tr("/way to trainer"),travel)
        end
    elseif t.reason=="gather" then
        nextAction(tr("GATHER"),A.StepName(step),step.note..tr("  Next skill goal: ")..t.goal..".",tr("/way to area"),nav("gather"))
    elseif t.reason=="tool" then
        local id=t.tool
        if A.db.includeBank and (A.db.bank[id] or 0)>0 then
            nextAction(tr("TOOLS"),tr("Collect ")..A.ItemName(id),tr("The tool is in the bank."), tr("/way to bank"),nav("bank"))
        elseif A.vendor[id] then
            nextAction(tr("TOOLS"),tr("Buy ")..A.ItemName(id),tr("Required by ")..A.ProfileName(A.Profile())..". "..A.Nav.VendorHint(id), tr("/way to vendor"),nav(id))
        else
            nextAction(tr("TOOLS"),tr("Missing ")..A.ItemName(id),tr("Refresh your inventory; the guide must plan this tool before crafting more."),tr("Refresh"),function() A.ScanBags() A.Refresh() end)
        end
    elseif t.reason=="recipe" and step.schematic then
        local id=step.schematic
        local name=A.ItemName(id)
        if (A.bags[id] or 0)>0 then
            nextAction(tr("RECIPE"),tr("Learn ")..A.StepName(step),tr("Right-click ")..name..tr(" in your bags when you meet the skill requirement. Reopen the profession."),tr("Refresh"),function() A.ScanBags() A.Refresh() end)
        elseif A.db.includeBank and (A.db.bank[id] or 0)>0 then
            nextAction(tr("RECIPE"),tr("Collect ")..name,tr("It is in your bank."), tr("/way to bank"),nav("bank"))
        elseif A.vendor[id] then
            nextAction(tr("RECIPE"),tr("Buy ")..name,step.note or A.Nav.VendorHint(id), tr("/way to vendor"),nav(id))
        elseif A.AH.IsOpen() then
            nextAction(tr("RECIPE"),tr("Buy ")..name,tr("Find the cheapest recipe on the AH."),tr("View prices and buy"),A.OpenShopping)
        else
            nextAction(tr("RECIPE"),tr("Buy ")..name,tr("Find the recipe on the AH or change the route options."), tr("/way to AH"),nav("ah"))
        end
    elseif t.reason=="recipe" and step.unlock then
        nextAction(tr("QUEST"),tr("Learn ")..A.StepName(step),step.note or tr("Learn the plan from the quest."),tr("/way to quest giver"),nav("quest:164"))
    elseif t.reason=="recipe" then
        local hint=step.note
        local kind,required="trainer",A.Nav.RecipeRank(step)
        local travel=nav(kind,required)
        local d=f.navDestination
        if A.Trainer.IsOpen() and kind=="trainer" then
            local current=A.Trainer.NpcName()
            if trainerState=="absent" and d and d.name~=current then
                -- The real trainer list was read: our route points to a different
                -- trainer of the necessary rank, so do not trap the user in refresh.
                nextAction(tr("TRAINING"),tr("Learn ")..A.StepName(step),
                    tr("The recipe is not available from ")..current..".",
                    tr("/way to trainer"),travel)
            else
                nextAction(tr("TRAINING"),tr("Learn ")..A.StepName(step),
                    tr("Trainer open: ")..current..". "..(trainerMsg or tr("Refresh trainer services.")),
                    tr("Refresh trainer"),A.Trainer.Refresh)
            end
        else
            local detail=kind=="quest" and tr("Learn the recipe from the quest.") or kind=="ah" and tr("Requires a plan from the Auction House.") or tr("Learn the recipe from the trainer.")
            if hint then detail=detail.." "..hint end
            nextAction(tr("TRAINING"),tr("Learn ")..A.StepName(step),detail,kind=="quest" and tr("/way to quest giver") or kind=="ah" and tr("/way to AH (plan)") or tr("/way to trainer"),travel)
        end
    elseif t.enchantLine and (t.reason=="enchant" or t.reason=="open" or t.reason=="materials") then
        local detail=t.enchantLine
        if t.now>0 then
            nextAction(tr("ENCHANT"),A.StepName(step),detail.."\n"..tr("Select the item manually. Stop at the skill goal."),tr("Open Enchanting"),A.OpenProfession)
        else
            local row=A.MaterialRows(A.EnchantRows(step.key))[1]
            if row and row.buy>0 then
                local title=tr("Buy ")..row.buy.." × "..row.name
                if row.kind=="npc" then
                    nextAction(tr("VENDOR"),title,detail,tr("/way to vendor"),nav(row.id))
                elseif A.AH.IsOpen() then
                    nextAction(tr("SHOPPING"),title,detail,tr("View prices and buy"),function() A.AH.Open(true,step.key,t.goal) end)
                else
                    nextAction(tr("SHOPPING"),title,detail,tr("/way to nearest AH"),nav("ah"))
                end
            elseif row and row.bankNeed>0 then
                nextAction(tr("MATERIALS"),tr("Collect from the bank"),detail.."\n"..row.bankNeed.." × "..row.name,tr("/way to bank"),nav("bank"))
            elseif row and row.post>0 then
                nextAction(tr("MATERIALS"),tr("Collect mail"),detail.."\n"..row.post.." × "..row.name,tr("/way to mailbox"),nav("mail"))
            else
                nextAction(tr("MATERIALS"),A.StepName(step),detail,tr("Refresh"),function() A.ScanBags() A.Refresh() end)
            end
        end
    elseif t.reason=="space" then
        nextAction(tr("MATERIALS"),A.StepName(step),t.status,tr("Refresh"),A.Refresh)
    elseif preferCurrent and t.reason=="open" and #b==0 and #s==0 and #m==0 then
        nextAction(tr("CRAFT"),A.StepName(step),description,tr("Open ")..A.ProfileName(A.Profile()),A.OpenProfession)
    elseif not t.blocked and (preferCurrent or t.prep or A.Keep.Consumes(step)) then
        nextAction(tr("CRAFT"),A.StepName(step),description.."\n"..t.batch..tr(" crafts in this batch."),tr("Craft ")..t.batch..tr(" pcs."),function() A.CraftCurrent(true,true) end)
    elseif missing>0 and A.AH.IsOpen() then
        nextAction(tr("SHOPPING"),tr("Buy missing materials"),missing..tr(" material types / ")..quantity..tr(" pcs. to skill ")..A.db.target..tr(". Choose the cheapest offers and confirm purchases."),tr("View prices and buy"),A.OpenShopping)
    elseif (missing>0 or vendor) and A.db.includeBank and not A.db.bankTime and not A.bankOpen and A.Nav.Nearest("bank") then
        nextAction(tr("MATERIALS"),tr("Check the bank first"),
            tr("Visit the bank once to save its contents. Otherwise you may buy materials you already own. You can also use the shopping list."),
            tr("/way to bank"),nav("bank"))
    elseif vendor then
        local others={}
        for _,v in ipairs(vendors) do
            if v~=vendor and not deferred(v.id) then others[#others+1]=v.qty.." × "..v.name end
        end
        nextAction(tr("VENDOR"),tr("Buy ")..vendor.qty.." × "..vendor.name,
          A.Nav.VendorHint(vendor.id)..tr(" Normal price before discount: ")..A.AH.Money(vendor.qty*(A.vendorPrice[vendor.id] or 0)).."."..(#others>0 and (tr(" Then: ")..table.concat(others,", ")) or "")..tr(" Inventory updates after purchase."),
          tr("/way to vendor"),nav(vendor.id))
    elseif missing>0 and not A.AH.IsOpen() and #b==0 and #s==0 and reserved==0 then
        nextAction(tr("SHOPPING"),tr("Go to the Auction House"),missing..tr(" material types missing for the goal. Open the AH to see prices and the purchase button."),tr("/way to nearest AH"),nav("ah"))
    elseif A.MiningOpen() and smelt then
        smeltAction()
    elseif not t.blocked then
        nextAction(tr("CRAFT"),A.StepName(step),description.."\n"..t.batch..tr(" crafts in this batch."),tr("Craft ")..t.batch..tr(" pcs."),function() A.CraftCurrent(true,true) end)
    elseif #b>0 and (t.reason=="materials" or t.reason=="open") then
        nextAction(tr("MATERIALS"),tr("Collect from the bank"),table.concat(b,", ")..tr(". Bank stock is already deducted from the shopping list. Move to bags."),tr("/way to bank"),nav("bank"))
    elseif #s>0 and (t.reason=="materials" or t.reason=="open") then
        smeltAction()
    elseif reserved>0 and (t.reason=="materials" or t.reason=="open") then
        nextAction(tr("MATERIALS"),tr("Collect mail"),tr("Your AH purchases are awaiting delivery. Collect the materials. The guide tracks delivery; use Mail collected only if a reservation is stuck."),tr("/way to mailbox"),nav("mail"))
    elseif t.reason=="open" then
        nextAction(tr("CRAFT"),A.StepName(step),description..tr("\nOpen the profession at the required workstation."),tr("Open ")..A.ProfileName(A.Profile()),A.OpenProfession)
    else
        if step and t.reason=="materials" and (A.Profile().id==164 or A.Profile().id==202) then nav("anvil") end
        nextAction(tr("NEXT ACTION"),step and A.StepName(step) or A.ProfileName(A.Profile()),t.status,tr("Refresh"),function() A.ScanBags() A.Refresh() end)
    end
    -- Allow crafting with what is already in bags, instead of requiring a
    -- trip to AH or training before the current cap. Respect craft blocking.
    if not cast and not t.blocked and not (trainer and trainer.rank) and f.stage:GetText()~=tr("CRAFT") and f.stage:GetText()~=tr("DONE") then
        f.extra:SetText(tr("Craft ")..t.batch..tr(" pcs.")) f.extraFn=function() A.CraftCurrent(true,true) end f.extra:Show()
    elseif not cast and t.reason=="open" and not t.enchantLine and not (trainer and trainer.rank) and f.stage:GetText()~=tr("CRAFT") then
        f.extra:SetText(tr("Open ")..A.ProfileName(A.Profile())) f.extraFn=A.OpenProfession f.extra:Show()
    end
end

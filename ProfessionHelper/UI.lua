local A=ProfessionHelper
local tr=A.L
local floor,min,max=math.floor,math.min,math.max
local GOLD={0.94,0.72,0.33}
local WHITE={0.90,0.92,0.95}
local MUTED={0.59,0.65,0.73}
local function text(parent,x,y,w,size,color,align)
    local f=parent:CreateFontString(nil,"OVERLAY")
    f:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size or 12,"")
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    f:SetWidth(w)
    f:SetJustifyH(align or "LEFT")
    f:SetJustifyV("TOP")
    f:SetTextColor(unpack(color or WHITE))
    return f
end
local function backdrop(f,color)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(unpack(color or {0.055,0.066,0.085,0.98}))
    f:SetBackdropBorderColor(0.23,0.27,0.32,1)
end
local function button(parent,x,y,w,label,fn)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    b:SetSize(w,23)
    b:SetText(label)
    b:SetScript("OnClick",fn)
    return b
end
local function checkbox(parent,x,y,label,field,labelWidth)
    local c=CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    c:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    c:SetSize(25,25)
    local l=text(c,27,-6,labelWidth or 175,11)
    l:SetText(label)
    c:SetChecked(A.db[field])
    c:SetScript("OnClick",function(self) A.db[field]=self:GetChecked() and true or false A.Refresh() end)
    return c
end
local function scroll(parent,x,y,w,h)
    local f=CreateFrame("ScrollFrame",nil,parent,"UIPanelScrollFrameTemplate")
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    f:SetSize(w,h)
    local child=CreateFrame("Frame",nil,f)
    child:SetSize(w,1)
    f:SetScrollChild(child)
    return f,child
end
local function edit(parent,x,y,w,initial,fn)
    local e=CreateFrame("EditBox",nil,parent,"InputBoxTemplate")
    e:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    e:SetSize(w,23)
    e:SetAutoFocus(false)
    e:SetNumeric(true)
    e:SetMaxLetters(3)
    e:SetText(tostring(initial))
    e:SetScript("OnEnterPressed",function(self) fn(self:GetText()) self:ClearFocus() end)
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() A.Refresh() end)
    return e
end
local function cycle(field,choices)
    local pos=1
    for i,v in ipairs(choices) do if A.db[field]==v then pos=i break end end
    A.db[field]=choices[pos%#choices+1]
    A.selected=nil
    A.followCurrent=true
    A.Refresh()
end
local function tooltip(lines,owner)
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    for i,line in ipairs(lines) do
        if i==1 then GameTooltip:AddLine(line,1,0.78,0.37)
        else GameTooltip:AddLine(line,0.88,0.90,0.93,true) end
    end
    GameTooltip:Show()
end

function A.MakeUI()
    if A.frame then return end
    local f=CreateFrame("Frame","ProfessionHelperFrame",UIParent,"BackdropTemplate")
    A.frame=f
    f:SetSize(1040,740)
    f:SetScale(min(1,(UIParent:GetWidth()-36)/1040,(UIParent:GetHeight()-36)/740))
    f:SetPoint("CENTER")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnHide",function() if A.AH and A.AH.ui then A.AH.ui:Hide() end end)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        local p,_,rp,x,y=self:GetPoint()
        A.db.position={p,rp,x,y}
    end)
    if A.db.position then
        local p=A.db.position
        f:ClearAllPoints() f:SetPoint(p[1],UIParent,p[2],p[3],p[4])
    end
    f:SetFrameStrata("HIGH")
    backdrop(f)
    tinsert(UISpecialFrames,"ProfessionHelperFrame")
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    text(f,20,-16,400,21,GOLD):SetText("ProfessionHelper  |cffa4aab4"..A.version.."|r")
    f.profileButton=button(f,430,-11,230,tr("Select profession"),A.ShowProfiles)
    button(f,680,-17,130,tr("Simple guide"),function() f:Hide() A.MakeWizard() A.wizard:Show() A.db.manualSkill=nil A.view="remaining" A.Refresh() end)
    f.ahButton=button(f,817,-17,174,tr("AH · Shopping"),function() A.AH.Open() end)
    f.ahButton:SetEnabled(A.AH.IsOpen() and true or false)
    f.skillText=text(f,20,-44,965,12,MUTED)
    local panel=CreateFrame("Frame",nil,f,"BackdropTemplate")
    panel:SetPoint("TOPLEFT",20,-64) panel:SetSize(998,154)
    backdrop(panel,{0.09,0.12,0.15,1})
    text(panel,14,-10,400,11,GOLD):SetText(tr("NEXT ACTION / CURRENT SKILL"))
    f.craftTitle=text(panel,14,-27,680,20)
    f.craftedLabel=text(panel,690,-34,113,11,MUTED)
    f.craftedLabel:SetText(tr("Total crafted"))
    f.craftedInput=edit(panel,805,-27,64,0,function(v)
        if f.craftedKey then A.Tracker.SetCount(f.craftedKey,tonumber(v)) end
    end)
    f.craftedSave=button(panel,882,-27,101,tr("Save count"),function()
        if f.craftedKey then A.Tracker.SetCount(f.craftedKey,tonumber(f.craftedInput:GetText())) f.craftedInput:ClearFocus() end
    end)
    f.craftProgress=text(panel,14,-52,970,12,MUTED)
    f.craftMats=text(panel,14,-70,970,12)
    f.craftMats:SetHeight(31)
    f.craftStatus=text(panel,14,-104,550,12)
    f.craftStatus:SetHeight(38)
    f.openProfession=button(panel,575,-113,139,tr("Open profession"),function() A.OpenProfession() end)
    f.craftOne=button(panel,719,-113,80,tr("Craft 1"),function() A.CraftCurrent(false) end)
    f.craftBatch=button(panel,803,-113,112,tr("Craft batch"),function() A.CraftCurrent(true) end)
    button(panel,920,-113,64,"Stop",function() A.StopCrafting() end)

    text(f,20,-237,62,11,MUTED):SetText(tr("Starting skill"))
    f.from=edit(f,83,-230,47,1,function(v)
        local n=tonumber(v)
        if n then A.db.manualSkill=max(1,min(300,floor(n))) end
        A.followCurrent=true A.selected=nil A.Refresh()
    end)
    button(f,140,-230,62,"Auto",function() A.db.manualSkill=nil A.selected=nil A.followCurrent=true A.Refresh() end)
    text(f,222,-237,42,11,MUTED):SetText(tr("Goal"))
    f.target=edit(f,264,-230,47,300,function(v)
        local n=tonumber(v)
        if n then A.db.target=max(2,min(300,floor(n))) end
        A.Refresh()
    end)
    f.single=button(f,331,-230,151,tr("Current step"),function()
        A.view="single" A.followCurrent=true A.selected=nil A.Refresh()
    end)
    f.remaining=button(f,490,-230,185,tr("Materials to goal"),function() A.view="remaining" A.Refresh() end)
    button(f,683,-230,96,tr("Refresh"),function() A.ScanBags() A.ScanBank() A.Refresh() end)
    button(f,786,-230,140,tr("Route options"),function() A.ShowRouteOptions() end)
    button(f,934,-230,84,tr("Help"),function() A.ShowHelp() end)
    f.bank=checkbox(f,17,-260,tr("Include bank"),"includeBank")
    f.smelt=checkbox(f,216,-260,tr("Include smelting"),"smelt")
    f.missing=checkbox(f,712,-260,tr("Only missing"),"onlyMissing")

    text(f,20,-302,305,13,GOLD):SetText(tr("STEPS IN YOUR ROUTE"))
    f.planTitle=text(f,344,-302,675,13,GOLD)
    f.stepScroll,f.stepChild=scroll(f,20,-325,285,296)
    f.stepRows={}
    text(f,344,-330,230,11,MUTED):SetText(tr("Material"))
    text(f,580,-330,65,11,MUTED,"RIGHT"):SetText(tr("Need"))
    text(f,648,-330,65,11,MUTED,"RIGHT"):SetText(tr("Bags"))
    text(f,716,-330,65,11,MUTED,"RIGHT"):SetText("Bank")
    text(f,784,-330,93,11,MUTED,"RIGHT"):SetText(tr("+ Smelt"))
    text(f,891,-330,83,11,MUTED,"RIGHT"):SetText(tr("Missing"))
    f.matScroll,f.matChild=scroll(f,344,-349,647,250)
    f.matRows={}
    f.materialStatus=text(f,344,-607,655,12)
    f.note=text(f,344,-629,655,11,MUTED)
    f.note:SetHeight(52)
    f.bankText=text(f,20,-686,995,11,MUTED)
    f.estText=text(f,20,-710,994,11,MUTED)
    f.estText:SetText(tr("Craft batches require a click and may not stop at the next skill point. Quantities are estimates."))
    f:Hide()
end

function A.ShowHelp()
    if not A.help then
        local f=CreateFrame("Frame",nil,A.frame,"BackdropTemplate")
        A.help=f
        f:SetSize(680,350) f:SetPoint("CENTER") f:SetFrameStrata("DIALOG")
        backdrop(f,{0.06,0.07,0.09,1})
        text(f,20,-20,620,19,GOLD):SetText(tr("How to use ProfessionHelper"))
        local t=text(f,20,-57,638,12)
        t:SetText(tr("1. Choose your profession and goal. Follow the next action.\n\n2. Open your bank to save its inventory. Materials are estimated, not guaranteed.\n\n3. Confirm each AH purchase and collect mail before crafting.\n\n4. Crafting requires your click and the correct workstation."))
        button(f,533,-312,126,tr("Close"),function() f:Hide() end)
        f:Hide()
    end
    A.help:SetShown(not A.help:IsShown())
end

function A.ShowRouteOptions()
    if A.routeOptions then A.routeOptions:Hide() end
    local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    A.routeOptions=f
    f:SetSize(550,340) f:SetPoint("CENTER") f:SetFrameStrata("DIALOG")
    backdrop(f,{0.06,0.07,0.09,1})
    text(f,20,-20,500,18,GOLD):SetText(tr("Route options · ")..A.ProfileName(A.Profile()))
    local function option(y,field,choices,labels,prefix)
        local b
        local function update() b:SetText(prefix..": "..(labels[A.db[field]] or tostring(A.db[field]))) end
        b=button(f,24,y,500,"",function() cycle(field,choices) update() end)
        update()
    end
    if A.Profile().id==202 then
        option(-65,"final",A.finalChoices,A.finalLabels,"285–300")
    elseif A.Profile().id==164 then
        option(-65,"mithril",A.mithrilChoices,A.mithrilLabels,"175–240")
        option(-105,"middle",A.middleChoices,A.middleLabels,"240–255")
        option(-145,"under50",{"imperial","boots","helm"},{imperial=tr("Imperial Plate"),boots=tr("Thorium Boots"),helm=tr("Thorium Helm")},"255–270")
        option(-185,"final",A.bsFinalChoices,A.bsFinalLabels,"270–300")
        option(-225,"boots",{false,true},{[false]=tr("Big Black Mace"),[true]=tr("Heavy Mithril Boots")},"235–240")
    else
        text(f,24,-65,500,14,MUTED):SetText(tr("This profession uses the standard route. Material and skill goals can still be changed."))
    end
    button(f,400,-295,124,tr("Close"),function() f:Hide() end)
    f:Show()
end

local function materialTooltip(row,owner)
    local lines={A.ItemName(row.id) or tostring(row.id)}
    lines[#lines+1]=tr("Required in displayed plan: ")..row.need
    lines[#lines+1]=tr("Bags: ")..(A.bags[row.id] or 0).."  |  Bank: "..(A.db.bankTime and (A.db.bank[row.id] or 0) or tr("not scanned"))
    lines[#lines+1]=tr("Reserved directly for this row: ")..row.direct
    local recipe=A.smelts[row.id]
    if recipe then
        local parts={}
        for _,m in ipairs(recipe.inputs) do parts[#parts+1]=m[2].." "..A.ItemName(m[1]) end
        lines[#lines+1]=tr("Smelting: ")..table.concat(parts," + ").." = "..recipe.out.." "..A.ItemName(row.id)
        lines[#lines+1]=tr("Requires Mining ")..recipe.skill..tr(" and the learned smelting recipe.")
        local mining=A.Skill(186)
        if mining and mining<recipe.skill then lines[#lines+1]=tr("Your Mining skill is too low: ")..mining..tr(". Ore is therefore not included.") end
    end
    if row.smelt>0 then
        lines[#lines+1]=tr("Can cover an additional ")..row.smelt..tr(" via smelting. Use: ")
        local ids={} for id in pairs(row.spent) do ids[#ids+1]=id end table.sort(ids)
        for _,id in ipairs(ids) do lines[#lines+1]="  "..row.spent[id].." "..A.ItemName(id) end
    end
    lines[#lines+1]=tr("Missing after stock and smelting: ")..row.missing
    if A.vendor[row.id] then lines[#lines+1]=tr("Available from a supplies vendor.") end
    if row.id==3859 and row.missing>0 then lines[#lines+1]=tr("Steel requires spare iron and coal. Iron for other recipes is reserved first.") end
    if row.id==2841 and row.missing>0 then lines[#lines+1]=tr("Bronze requires copper and tin; bars and ore can be combined.") end
    lines[#lines+1]=tr("Shift-click: insert item link in chat.")
    tooltip(lines,owner)
end

function A.DrawSteps(steps,from,counts,prep,active,prepIndex,progress)
    local f=A.frame
    if not counts then counts,prep,active,prepIndex,progress=A.CurrentPlan(steps,from,A.db.target,A.Owned(),A.db.extras) end
    for i,s in ipairs(steps) do
        local r=f.stepRows[i]
        if not r then
            r=CreateFrame("Button",nil,f.stepChild)
            r:SetPoint("TOPLEFT",0,-(i-1)*46) r:SetSize(282,44)
            r.bg=r:CreateTexture(nil,"BACKGROUND") r.bg:SetAllPoints()
            r.title=text(r,8,-5,265,11)
            r.sub=text(r,8,-23,265,10,MUTED)
            r:SetScript("OnClick",function(self) A.selected=self.step.key A.followCurrent=false A.view="single" A.Refresh() end)
            r:SetScript("OnEnter",function(self)
                local s=self.step
                local lines={A.StepName(s),s.lo.."-"..s.hi..tr(": approx. ")..s.qty..tr(" crafts"),tr("Materials per craft:")}
                for _,m in ipairs(s.mats) do
                    lines[#lines+1]="  "..m[2].." "..A.ItemName(m[1])
                end
                if s.note then lines[#lines+1]=s.note end
                tooltip(lines,self)
            end)
            r:SetScript("OnLeave",function() GameTooltip:Hide() end)
            f.stepRows[i]=r
        end
        r.step=s
        local p=prep[s.key]
        local isPrep=prepIndex==i
        r.title:SetText((isPrep and tr("SAVE: ") or (active==i and tr("NOW: ") or ""))..s.lo.."-"..s.hi.."  "..A.StepName(s))
        local q=counts[s.key] or 0
        if p and p.required>0 and from>=s.lo then
            r.sub:SetText(tr("Stock: ")..p.have.."/"..p.required..tr("  |  missing ")..p.missing)
        elseif progress and progress[s.key] then
            local i=progress[s.key]
            if s.enchant and q>0 then
                r.sub:SetText(tr("Approx. ")..q..tr(" remaining").."  |  Skill "..math.max(from,s.lo).." → "..math.min(s.hi,A.db.target))
            elseif i.historical then r.sub:SetText(tr("Passed before tracking"))
            else
                r.sub:SetText(i.done.."/"..i.goal..tr(" crafted  |  ")..(i.left==0 and i.skillLeft==0 and tr("complete") or (i.left==0 and tr("skill needed") or (tr("missing ")..i.left))))
            end
        else
            r.sub:SetText(tr("Approx. ")..q..tr(" remaining")..(from>=s.hi and tr("  |  passed") or ""))
        end
        if A.selected==s.key then r.bg:SetColorTexture(0.25,0.19,0.10,0.96)
        elseif active==i then r.bg:SetColorTexture(0.10,0.19,0.23,0.92)
        else r.bg:SetColorTexture(0.09,0.11,0.14,i%2==0 and 0.9 or 0.4) end
        r:Show()
    end
    for i=#steps+1,#f.stepRows do f.stepRows[i]:Hide() end
    f.stepChild:SetHeight(max(1,#steps*46))
    return active
end

function A.DrawMaterials(rows)
    local f=A.frame
    local ids={} local complete,total=0,0
    for id,r in pairs(rows) do
        total=total+1
        if r.missing==0 then complete=complete+1 end
        if not A.db.onlyMissing or r.missing>0 then ids[#ids+1]=id end
    end
    table.sort(ids,function(x,y)
        local mx,my=rows[x].missing>0,rows[y].missing>0
        if mx~=my then return mx end
        return (A.ItemName(x) or "")<(A.ItemName(y) or "")
    end)
    for i,id in ipairs(ids) do
        local r=f.matRows[i]
        if not r then
            r=CreateFrame("Button",nil,f.matChild)
            r:SetPoint("TOPLEFT",0,-(i-1)*29) r:SetSize(647,28)
            r.bg=r:CreateTexture(nil,"BACKGROUND") r.bg:SetAllPoints()
            r.bg:SetColorTexture(0.12,0.14,0.18,i%2==0 and 0.8 or 0.3)
            r.icon=r:CreateTexture(nil,"ARTWORK") r.icon:SetPoint("TOPLEFT",2,-3) r.icon:SetSize(22,22)
            r.name=text(r,31,-7,203,11)
            r.need=text(r,236,-7,65,11,WHITE,"RIGHT")
            r.bags=text(r,304,-7,65,11,WHITE,"RIGHT")
            r.bank=text(r,372,-7,65,11,MUTED,"RIGHT")
            r.smelt=text(r,440,-7,93,11,{0.40,0.75,0.95},"RIGHT")
            r.short=text(r,547,-7,83,11,WHITE,"RIGHT")
            r:SetScript("OnEnter",function(self) materialTooltip(self.data,self) end)
            r:SetScript("OnLeave",function() GameTooltip:Hide() end)
            r:SetScript("OnClick",function(self)
                if IsShiftKeyDown() and ChatEdit_InsertLink then
                    local fn=(C_Item and C_Item.GetItemInfo) or GetItemInfo
                    local link
                    if fn then local _,l=fn(self.data.id) link=l end
                    ChatEdit_InsertLink(link or ("item:"..self.data.id))
                end
            end)
            f.matRows[i]=r
        end
        local d=rows[id]
        r.data=d
        local icon=(C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or "Interface\\Icons\\INV_Misc_QuestionMark"
        r.icon:SetTexture(icon)
        r.name:SetText(A.ItemName(id) or ("Item "..id))
        r.need:SetText(d.need)
        r.bags:SetText(A.bags[id] or 0)
        r.bank:SetText(not A.db.includeBank and "-" or (A.db.bankTime and (A.db.bank[id] or 0) or "?"))
        r.smelt:SetText(d.smelt>0 and ("+"..d.smelt) or "-")
        r.short:SetText(d.missing==0 and "OK" or d.missing)
        if d.missing==0 then r.short:SetTextColor(0.35,0.85,0.53) else r.short:SetTextColor(1,0.47,0.38) end
        r:Show()
    end
    for i=#ids+1,#f.matRows do f.matRows[i]:Hide() end
    f.matChild:SetHeight(max(1,#ids*29))
    f.materialStatus:SetText(total==0 and tr("No materials in the selected range.") or (complete.." / "..total..tr(" material types covered by inventory and possible smelting.")))
end

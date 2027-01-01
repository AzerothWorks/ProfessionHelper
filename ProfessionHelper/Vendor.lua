local A=ProfessionHelper
local V={}
A.Vendor=V
local min,floor=math.min,math.floor
local function T(en,de) return A.locale=="deDE" and de or en end
local function itemID(i)
    local id=GetMerchantItemID and GetMerchantItemID(i)
    if id then return id end
    local link=GetMerchantItemLink and GetMerchantItemLink(i)
    return link and tonumber(link:match("item:(%d+)"))
end
local function offer(i)
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        return C_MerchantFrame.GetItemInfo(i)
    elseif GetMerchantItemInfo then
        local name,_,price,pack,stock,_,extended=GetMerchantItemInfo(i)
        if name then return {price=price,stackCount=pack,numAvailable=stock,
            hasExtendedCost=extended,isPurchasable=true} end
    end
end
-- Quantities are always inventory units. Never multiply a pack by a
-- client-dependent quantity argument: omit the argument for one normal pack.
local function quote()
    local rows,total={},0
    local p=A.Profile()
    if not p or A.db.manualSkill or not A.Skill(p.id) or not A.ScanBags() then return end
    local need={}
    for _,r in ipairs(A.Nav.Vendors(A.GoalRows())) do
        if r.id~=16047 or A.Skill(p.id)>=275 then need[r.id]=r end
    end
    for i=1,GetMerchantNumItems() do
        local id=itemID(i)
        local r=need[id]
        local d=r and offer(i)
        if d and d.price and d.price>=0 and d.stackCount and d.stackCount>=1
            and d.numAvailable and not d.hasExtendedCost and (d.currencyID or 0)==0 then
            local pack,stock=d.stackCount,d.numAvailable
            local count=min(r.qty,stock==-1 and r.qty or math.max(0,stock))
            local cap=GetMerchantItemMaxStack and GetMerchantItemMaxStack(i) or pack
            if d.isPurchasable==false or cap<pack then count=0 end
            count=floor(count/pack)*pack
            local cost=count/pack*d.price
            local line={id=id,index=i,qty=count,pack=pack,price=d.price,
                batch=pack>1 and min(pack,count) or min(cap,count),cost=cost,
                name=r.name,want=r.qty,stock=stock}
            if not rows[id] or rows[id].qty<count then rows[id]=line end
        end
    end
    local list={}
    for _,r in pairs(rows) do list[#list+1]=r total=total+r.cost end
    table.sort(list,function(a,b) return a.id<b.id end)
    local key={p.id,A.db.target}
    for _,r in ipairs(list) do
        key[#key+1]=table.concat({r.id,r.qty,r.want,r.price,r.pack},",")
    end
    return {list=list,total=total,byID=rows,key=table.concat(key,"/"),profile=p.id,goal=A.db.target}
end

local f,job,active,last
local function draw(note)
    if not active or job then return end
    last=quote()
    if not last or (#last.list==0 and not note) then f:Hide() return end
    local lines,available={},false
    for _,r in ipairs(last.list) do
        if r.qty>0 then available=true end
        local suffix=r.stock>=0 and ("   "..T("Stock ","Vorrat ")..r.stock) or ""
        if r.pack>1 then suffix=suffix.."   ×"..r.pack end
        lines[#lines+1]=("  %d / %d    %s%s"):format(r.qty,r.want,r.name,suffix)
    end
    local bank=A.db.includeBank and (A.db.bankTime and T("Bank included","Mit Bank") or T("Bank not scanned","Bank unbekannt")) or T("Bags only","Nur Taschen")
    f.title:SetText(A.ProfileName(A.Profile()).."  →  "..last.goal.."     |cff9cadbe"..bank.."|r")
    f.rows:SetText(table.concat(lines,"\n"))
    f:SetHeight(149+math.max(1,#lines)*19)
    local enough=GetMoney()>=last.total
    f.status:SetText(note or (not enough and T("Not enough money","Zu wenig Geld")) or "")
    f.buy:SetText(T("Buy available","Verfügbares kaufen").."   "..A.AH.Money(last.total))
    f.buy:SetEnabled(enough and available)
    f:Show()
end
local function finish(note)
    job=nil
    draw(note)
end
local function advance(j)
    if job~=j or not active then return end
    local q=quote()
    if not q or q.profile~=j.profile or q.goal~=j.goal then
        return finish(T("Plan changed. Stopped.","Plan geändert. Gestoppt."))
    end
    for _,old in ipairs(j.list) do
        local r=q.byID[old.id]
        if old.qty>0 and r and r.batch>0 then
            if r.pack~=old.pack or r.price~=old.price or itemID(r.index)~=old.id then
                return finish(T("Offer changed. Check prices.","Angebot geändert. Preise prüfen."))
            end
            local n=min(old.qty,r.batch)
            if GetMoney()<n/r.pack*r.price then return finish(T("Not enough money","Zu wenig Geld")) end
            local before=A.bags[r.id]
            if not before then return finish(T("Check bags","Taschen prüfen")) end
            f.status:SetText(T("Buying ","Kaufe ")..n.." × "..r.name)
            local ok
            if r.pack>1 then ok=pcall(BuyMerchantItem,r.index)
            else ok=pcall(BuyMerchantItem,r.index,n) end
            if not ok then return finish(T("Purchase failed","Kauf fehlgeschlagen")) end
            local ticks=0
            local function wait()
                if job~=j or not active then return end
                local now=A.ItemCount(r.id,false)
                ticks=ticks+1
                if now and now-before==n then
                    old.qty=old.qty-n
                    j.received=j.received+n
                    C_Timer.After(.15,function() advance(j) end)
                elseif ticks>=40 or (now and now-before>n) then
                    finish(T("Stopped. Check bags and vendor limits.","Gestoppt. Taschen und Händlerlimit prüfen."))
                else C_Timer.After(.15,wait) end
            end
            C_Timer.After(.15,wait)
            return
        end
    end
    finish(T("Received ","Erhalten ")..j.received..T(" items. Remaining needs shown."," Stück. Restbedarf oben."))
end
local function start()
    if job or not active or not last then return end
    local q=quote()
    if not q or q.key~=last.key or GetMoney()<q.total then
        return draw(T("List changed. Review before buying.","Liste geändert. Bitte prüfen."))
    end
    job=q job.received=0
    f.buy:Disable()
    f.buy:SetText(T("Close to stop","Schließen zum Stoppen"))
    advance(job)
end
function V.Init()
    f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    f:SetSize(430,180) f:SetPoint("CENTER",UIParent,"CENTER",40,100)
    f:SetFrameStrata("DIALOG") f:SetMovable(true) f:EnableMouse(true)
    f:SetClampedToScreen(true) f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving) f:SetScript("OnDragStop",f.StopMovingOrSizing)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(.045,.065,.09,.98) f:SetBackdropBorderColor(.36,.43,.50,1)
    local function label(y,font)
        local s=f:CreateFontString(nil,"OVERLAY",font)
        s:SetPoint("TOPLEFT",15,y) s:SetWidth(395) s:SetJustifyH("LEFT")
        return s
    end
    label(-13,"GameFontNormalLarge"):SetText("ProfessionHelper   ·   "..T("Vendor","Händler"))
    f.title=label(-39,"GameFontHighlight")
    label(-62,"GameFontNormal"):SetText(T("Buy / Missing     Item","Kauf / Bedarf     Gegenstand"))
    f.rows=label(-82,"GameFontHighlight") f.rows:SetSpacing(4)
    f.status=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
    f.status:SetPoint("BOTTOM",0,46)
    f.buy=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
    f.buy:SetPoint("BOTTOM",0,10) f.buy:SetSize(398,28) f.buy:SetScript("OnClick",start)
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT")
    close:SetScript("OnClick",function() active=nil job=nil f:Hide() end)
    f:Hide()
    for _,ev in ipairs({"MERCHANT_SHOW","MERCHANT_CLOSED","MERCHANT_UPDATE","BAG_UPDATE_DELAYED","PLAYER_LEAVING_WORLD"}) do f:RegisterEvent(ev) end
    local pending=false
    f:SetScript("OnEvent",function(_,ev)
        if ev=="MERCHANT_CLOSED" or ev=="PLAYER_LEAVING_WORLD" then
            active=nil job=nil last=nil f:Hide() return
        end
        if ev=="MERCHANT_SHOW" then active=true job=nil last=nil f:Hide() end
        if active and not job and not pending then
            pending=true
            C_Timer.After(.2,function() pending=false draw() end)
        end
    end)
end

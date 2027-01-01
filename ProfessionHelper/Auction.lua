local A=ProfessionHelper
local tr=A.L
local H={rows={},queue={},generation=0,spent=0}
A.AH=H
local min,max,floor=math.min,math.max,math.floor
local function call(name,...)
    local fn=C_AuctionHouse and C_AuctionHouse[name]
    if not fn then return false,nil end
    return pcall(fn,...)
end
local function result(name,...)
    local ok,v=call(name,...)
    if ok then return v end
end
local function now() return GetTime and GetTime() or 0 end
local function money(c)
    if type(c)~="number" then return "—" end
    c=max(0,floor(c+0.5))
    return string.format("|cffffd36b%dg|r |cffd1d6de%02ds|r |cffcf976e%02dc|r",floor(c/10000),floor(c/100)%100,c%100)
end
H.Money=money
local function number(v) return type(v)=="number" and v>=0 end
local function msg(t) H.status=t if H.Draw then H.Draw() end end
local function pending()
    A.db.ahPending=A.db.ahPending or {}
    return A.db.ahPending
end
function H.IsOpen()
    return H.open==true and C_AuctionHouse and C_AuctionHouse.SendSearchQuery~=nil
end
function H.Ready()
    return result("IsThrottledMessageSystemReady")~=false
end
local function shoppingRows()
    if H.enchantKey then return A.EnchantRows(H.enchantKey) end
    return A.GoalRows()
end
function H.MakeRows(source)
    local p=pending()
    local rows={}
    for id,r in pairs(source or {}) do
        local shortage=max(0,floor(r.missing or 0))
        local reserved=p[id] or 0
        local wanted=max(0,shortage-reserved)
        if wanted>0 and not A.vendor[id] then
            rows[#rows+1]={id=id,name=A.ItemName(id) or tostring(id),qty=wanted,status=tr("Not scanned"),selected=true}
        end
    end
    table.sort(rows,function(x,y) return x.name<y.name end)
    return rows
end
-- Estimate by walking the cheapest price tiers, not lowest price times total.
function H.CommodityEstimate(wanted,offers)
    local sorted={}
    for _,v in ipairs(offers) do
        if number(v.unitPrice) and v.unitPrice>0 and number(v.quantity) then
            local q=floor(v.quantity)
            if v.containsOwnerItem then q=max(0,q-(v.numOwnerItems or q)) end
            if v.containsAccountItem then q=0 end
            if q>0 then sorted[#sorted+1]={price=v.unitPrice,qty=q} end
        end
    end
    table.sort(sorted,function(x,y) return x.price<y.price end)
    local left,cost=wanted,0
    local cheapest=sorted[1] and sorted[1].price
    for _,o in ipairs(sorted) do
        local n=min(left,o.qty)
        cost=cost+n*o.price left=left-n
        if left<=0 then break end
    end
    return {kind="commodity",qty=wanted-left,total=cost,unit=cheapest}
end
-- Non-commodities are whole lots. Find the cheapest total to cover demand,
-- including the possibility of a slightly larger lot costing less.
function H.ItemEstimate(wanted,offers)
    local valid,totalQty,seen={},0,{}
    for _,o in ipairs(offers) do
        if not o.containsOwnerItem and not o.containsAccountItem and number(o.buyoutAmount)
            and o.buyoutAmount>0 and number(o.quantity) and o.quantity>0 and number(o.auctionID) and not seen[o.auctionID] then
            seen[o.auctionID]=true
            valid[#valid+1]={id=o.auctionID,qty=floor(o.quantity),price=o.buyoutAmount}
            totalQty=totalQty+floor(o.quantity)
        end
    end
    local goal=min(wanted,totalQty)
    if goal==0 then return {kind="item",qty=0,total=0} end
    local dp={[0]={cost=0,qty=0}}
    for _,o in ipairs(valid) do
        for j=goal-1,0,-1 do
            local prev=dp[j]
            if prev then
                local dest=min(goal,j+o.qty)
                local cost,qty=prev.cost+o.price,prev.qty+o.qty
                local current=dp[dest]
                if not current or cost<current.cost or (cost==current.cost and qty<current.qty) then
                    dp[dest]={cost=cost,qty=qty,prev=prev,offer=o}
                end
            end
        end
    end
    local best=dp[goal]
    if not best then return {kind="item",qty=0,total=0} end
    local node=best
    local first
    while node and node.offer do
        local o=node.offer
        if not first or o.price/o.qty<first.price/first.qty then first=o end
        node=node.prev
    end
    return {kind="item",qty=goal,total=best.cost,unit=first and first.price/first.qty,
        buyQuantity=best.qty,first=first}
end
local function key(id)
    return result("MakeItemKey",id) or {itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0}
end
local function after(delay,fn)
    local generation=H.generation
    C_Timer.After(delay,function() if generation==H.generation then fn() end end)
end
local function updateButton()
    if A.frame and A.frame.ahButton then
        A.frame.ahButton:SetEnabled(H.IsOpen() and true or false)
    end
    if A.IsVisible and A.IsVisible() and A.DrawWizard then A.DrawWizard() end
end
function H.CancelQuote()
    local q=H.quote
    if not q or q.stage=="buying" then return end
    H.quote=nil
    if q.kind=="commodity" then
        H.ownCall=true call("CancelCommoditiesPurchase") H.ownCall=false
    end
    msg(tr("Offer cancelled. No purchase made."))
end
function H.StopScan()
    H.generation=H.generation+1
    H.queue={} H.active=nil
    H.scanning=false
end
local function finish(job,quote,status)
    if H.active~=job then return end
    H.active=nil
    job.row.estimate=quote
    job.row.status=status or (quote and (quote.qty>0 and tr("Ready") or tr("No offers")) or tr("No response"))
    if H.Draw then H.Draw() end
    if job.purpose=="buy" then
        H.scanning=false
        if quote and quote.kind=="item" and quote.first and quote.qty>0 then
            local o=quote.first
            H.quote={stage="priced",kind="item",row=job.row,id=job.row.id,qty=o.qty,price=o.price,auctionID=o.id,at=now(),key=job.key}
            msg(tr("Confirm purchase of the entire auction. Surplus items may remain."))
        else msg(tr("No valid auction found. Scan again.")) end
        return
    end
    after(0.8,function() H.NextSearch() end)
end
local function request(job,more)
    if H.active~=job or not H.IsOpen() then return end
    if now()>job.deadline then finish(job,nil,tr("AH did not respond")) return end
    if not H.Ready() then after(0.4,function() request(job,more) end) return end
    local ok
    if more then
        ok=call(job.kind=="commodity" and "RequestMoreCommoditySearchResults" or "RequestMoreItemSearchResults",
            job.kind=="commodity" and job.row.id or job.key)
    else
        local order=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
        ok=call("SendSearchQuery",job.key,{{sortOrder=order,reverseSort=false}},true)
    end
    if not ok then finish(job,nil,tr("Search unavailable")) end
end
local function startSearch(row,purpose)
    local job={row=row,key=key(row.id),purpose=purpose,deadline=now()+22,pages=0}
    H.active=job row.status=tr("Searching…") row.estimate=nil
    if H.Draw then H.Draw() end
    request(job,false)
    after(23,function() if H.active==job then finish(job,nil,tr("AH did not respond")) end end)
end
function H.NextSearch()
    if not H.IsOpen() or not H.scanning then H.StopScan() return end
    if H.active then return end
    local row=table.remove(H.queue,1)
    if not row then H.scanning=false msg(tr("Price search complete. Offers may change.")) return end
    startSearch(row,"scan")
end
function H.Scan()
    if not H.IsOpen() or H.scanning or H.quote then return end
    H.StopScan()
    A.ScanBags()
    A.Refresh()
    local selected={}
    for _,r in ipairs(H.rows) do selected[r.id]=r.selected end
    H.materialSource=H.goalMode and shoppingRows() or A.lastRows
    H.rows=H.MakeRows(H.materialSource)
    for _,r in ipairs(H.rows) do if selected[r.id]==false then r.selected=false end end
    H.scope=H.goalMode and ("Skill "..(A.Skill(A.Profile().id) or "?").." → "..(H.enchantGoal or A.db.target)) or (A.frame and A.frame.planTitle and A.frame.planTitle:GetText() or tr("Selected material plan"))
    for _,row in ipairs(H.rows) do H.queue[#H.queue+1]=row end
    H.scanning=#H.rows>0
    msg(#H.rows>0 and tr("Finding current prices…") or tr("No missing AH materials in this plan."))
    if H.scanning then H.NextSearch() end
end
local function searchResults(kind,id)
    local j=H.active
    if not j or j.row.id~=id then return end
    j.kind=kind
    local param=kind=="commodity" and id or j.key
    local suffix=kind=="commodity" and "Commodity" or "Item"
    local count=result("GetNum"..suffix.."SearchResults",param)
    if not number(count) then return end
    local offers={}
    for i=1,count do
        local o=result("Get"..suffix.."SearchResultInfo",param,i)
        if o then offers[#offers+1]=o end
    end
    local full=result("HasFull"..suffix.."SearchResults",param)
    local estimate=kind=="commodity" and H.CommodityEstimate(j.row.qty,offers) or H.ItemEstimate(j.row.qty,offers)
    -- Commodity searches request ascending price. Enough loaded stock is an
    -- estimate only; the server always supplies the final price before buying.
    if full==true or (kind=="commodity" and estimate.qty>=j.row.qty) then
        finish(j,estimate)
    elseif full==false and j.pages<12 then
        -- Ignore duplicate event notifications for the same page.
        if j.lastCount==count then return end
        j.lastCount=count j.pages=j.pages+1
        after(0.4,function() request(j,true) end)
    else
        finish(j,nil,tr("Incomplete search"))
    end
end
function H.BuySelected()
    if not H.IsOpen() or H.scanning or H.quote then return end
    -- Revalidate all remaining quantities with current inventory and pending
    -- deliveries. New quantities must be scanned before authorizing a quote.
    A.ScanBags()
    local current=H.MakeRows(H.goalMode and shoppingRows() or A.lastRows)
    local wanted={}
    for _,r in ipairs(current) do wanted[r.id]=r.qty end
    for _,row in ipairs(H.rows) do
        if row.selected~=false and row.qty>0 then
            local actual=wanted[row.id] or 0
            if actual~=row.qty then H.Scan() return end
            if row.estimate and row.estimate.qty>0 then H.StartPurchase(row) return end
            if not row.estimate and row.status==tr("Scan remaining") then H.Scan() return end
        end
    end
    msg(tr("No more selected offers available. Collect mail or scan again."))
end
function H.StartPurchase(row)
    if not H.IsOpen() or H.scanning or H.quote or not row or not row.estimate or row.estimate.qty<=0 then return end
    if not H.Ready() then msg(tr("AH busy. Try again in a moment.")) return end
    -- Fail closed on an English-client catalog disagreement, rather than buying
    -- a different item when a new Forever build changes a recipe/item record.
    local locale=GetLocale and GetLocale()
    if locale=="enUS" or locale=="enGB" then
        local getName=C_Item and C_Item.GetItemNameByID or GetItemInfo
        if getName then
            local ok,actual=pcall(getName,row.id)
            if ok and type(actual)=="string" and actual:lower()~=(A.items[row.id] or row.name):lower() then
                msg(tr("Item name mismatch: expected ")..(A.items[row.id] or row.name)..tr(", game shows ")..actual..tr(". Check manually; no purchase started."))
                return
            end
        end
    end
    A.ScanBags()
    if H.goalMode then
        local expected=0
        for _,r in ipairs(H.MakeRows(shoppingRows())) do if r.id==row.id then expected=r.qty break end end
        if expected~=row.qty then msg(tr("Requirements changed. Scan prices again.")) return end
    end
    local e=row.estimate
    if e.kind=="item" then
        H.scanning=true msg(tr("Checking live auction…")) startSearch(row,"buy") return
    end
    local q={kind="commodity",stage="waiting",id=row.id,qty=min(row.qty,e.qty),row=row,at=now()}
    H.quote=q
    H.ownCall=true local ok=call("StartCommoditiesPurchase",q.id,q.qty) H.ownCall=false
    if not ok then H.quote=nil msg(tr("AH could not provide an offer.")) return end
    if q.stage=="waiting" then msg(tr("Waiting for the AH's binding price…")) end
    C_Timer.After(12,function()
        if H.quote==q and q.stage=="waiting" then H.CancelQuote() msg(tr("No quote received. Try again.")) end
    end)
end
local function markPending(q)
    if q.reserved then return end
    local p=pending()
    p[q.id]=(p[q.id] or 0)+q.qty
    q.reserved=true
end
local function releasePending(q)
    if not q or not q.reserved then return end
    local p=pending()
    p[q.id]=max(0,(p[q.id] or 0)-q.qty)
    if p[q.id]==0 then p[q.id]=nil end
    q.reserved=false
end
local function reserve(q,uncertain)
    markPending(q)
    if not uncertain then H.spent=H.spent+(q.price or 0) end
    if q.row then
        q.row.qty=max(0,q.row.qty-q.qty)
        q.row.estimate=nil
        q.row.status=uncertain and tr("Check mail/gold") or (q.row.qty>0 and tr("Scan remaining") or tr("Purchased – awaiting mail"))
    end
    H.quote=nil
    if A.IsVisible and A.IsVisible() and A.DrawWizard then A.DrawWizard() end
    msg(uncertain and tr("Purchase result unclear. Quantity reserved to avoid double purchase; check mail/AH.")
        or tr("Purchase confirmed by AH. Collect mail before crafting."))
end
local function fail(t)
    releasePending(H.quote)
    H.quote=nil
    msg(t or tr("Purchase failed. Scan prices again."))
end
function H.Confirm()
    local q=H.quote
    if not q or q.stage~="priced" or not H.IsOpen() then return end
    if not number(q.price) or q.price<=0 then return end
    if GetMoney and GetMoney()<q.price then msg(tr("Not enough gold for this purchase.")) return end
    if not H.Ready() then msg(tr("AH busy. Try again.")) return end
    if q.kind=="commodity" then
        local remaining=result("GetQuoteDurationRemaining")
        if (number(remaining) and remaining<=0) or now()-q.at>25 then H.CancelQuote() msg(tr("Offer expired. Get a new quote.")) return end
    else
        local auction=result("GetAuctionInfoByID",q.auctionID)
        if not auction or auction.buyoutAmount~=q.price or not auction.itemKey or auction.itemKey.itemID~=q.id or now()-q.at>25 then
            H.quote=nil msg(tr("Auction changed or expired. Search again.")) return
        end
    end
    q.stage="buying"
    markPending(q) -- persist even if the player logs out before delivery
    H.ownCall=true
    local ok
    if q.kind=="commodity" then ok=call("ConfirmCommoditiesPurchase",q.id,q.qty)
    else ok=call("PlaceBid",q.auctionID,q.price) end
    H.ownCall=false
    if not ok then fail(tr("Could not submit purchase. Try again.")) return end
    if H.quote~=q then return end
    msg(tr("Purchase requested. Waiting for AH confirmation…"))
    C_Timer.After(30,function()
        if H.quote==q and q.stage=="buying" then reserve(q,true) end
    end)
end
function H.OnEvent(event,...)
    local x,y=...
    if event=="AUCTION_HOUSE_SHOW" then H.open=true updateButton()
        if H.ui and H.ui:IsShown() then H.Scan() end
        return end
    if event=="AUCTION_HOUSE_CLOSED" or event=="AUCTION_HOUSE_DISABLED" then
        H.open=false H.StopScan() H.CancelQuote() updateButton()
        if H.ui then H.ui:Hide() end
        return
    end
    if event=="COMMODITY_SEARCH_RESULTS_UPDATED" or event=="COMMODITY_SEARCH_RESULTS_ADDED" then searchResults("commodity",x) return end
    if event=="ITEM_SEARCH_RESULTS_UPDATED" or event=="ITEM_SEARCH_RESULTS_ADDED" then
        if type(x)=="table" then searchResults("item",x.itemID) end return
    end
    local q=H.quote
    if not q then return end
    if event=="COMMODITY_PRICE_UPDATED" and q.kind=="commodity" and (q.stage=="waiting" or q.stage=="priced") then
        if number(x) and number(y) and y>0 then
            q.unit=x q.price=y q.at=now() q.stage="priced"
            msg(tr("Price received from AH. Click Confirm to buy."))
            local stamp=q.at
            C_Timer.After(26,function()
                if H.quote==q and q.stage=="priced" and q.at==stamp then
                    H.CancelQuote() msg(tr("Offer expired. Get a new quote."))
                end
            end)
        end
    elseif event=="COMMODITY_PRICE_UNAVAILABLE" and q.kind=="commodity" and q.stage~="buying" then
        H.CancelQuote() msg(tr("Items or price no longer available."))
    elseif q.stage=="buying" then
        if (q.kind=="commodity" and (event=="COMMODITY_PURCHASE_SUCCEEDED" or (event=="COMMODITY_PURCHASED" and x==q.id and y==q.qty)))
            or (q.kind=="item" and ((event=="AUCTION_HOUSE_PURCHASE_COMPLETED" and x==q.auctionID) or (event=="ITEM_PURCHASED" and x==q.id))) then
            reserve(q,false)
        elseif q.kind=="commodity" and event=="COMMODITY_PURCHASE_FAILED" then
            fail(tr("AH rejected the purchase. Scan and try again."))
        elseif event=="AUCTION_HOUSE_SHOW_ERROR" then
            reserve(q,true)
        end
    end
end
function H.Init()
    if H.events then return end
    local f=CreateFrame("Frame") H.events=f
    f:SetScript("OnEvent",function(_,event,...) H.OnEvent(event,...) end)
    for _,ev in ipairs({"AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","AUCTION_HOUSE_DISABLED","COMMODITY_SEARCH_RESULTS_UPDATED",
        "COMMODITY_SEARCH_RESULTS_ADDED","ITEM_SEARCH_RESULTS_UPDATED","ITEM_SEARCH_RESULTS_ADDED","COMMODITY_PRICE_UPDATED",
        "COMMODITY_PRICE_UNAVAILABLE","COMMODITY_PURCHASE_FAILED","COMMODITY_PURCHASE_SUCCEEDED","COMMODITY_PURCHASED",
        "AUCTION_HOUSE_PURCHASE_COMPLETED","ITEM_PURCHASED","AUCTION_HOUSE_SHOW_ERROR"}) do pcall(f.RegisterEvent,f,ev) end
    if AuctionHouseFrame and AuctionHouseFrame:IsShown() then H.open=true end
    -- Shared AH quote: invalidate ours if another addon/native UI starts one.
    if hooksecurefunc and C_AuctionHouse then
        for _,name in ipairs({"StartCommoditiesPurchase","CancelCommoditiesPurchase","ConfirmCommoditiesPurchase"}) do
            if C_AuctionHouse[name] then
                pcall(hooksecurefunc,C_AuctionHouse,name,function()
                    if H.quote and H.quote.kind=="commodity" and not H.ownCall and H.quote.stage~="buying" then
                        H.quote=nil msg(tr("AH is being used by another operation. Get a new offer."))
                    end
                end)
            end
        end
    end
end
-- Separate shopping panel keeps the normal leveling screen uncluttered.
local function label(parent,x,y,w,size,color)
    local f=parent:CreateFontString(nil,"OVERLAY")
    f:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size or 12,"")
    f:SetPoint("TOPLEFT",x,y) f:SetWidth(w) f:SetJustifyH("LEFT")
    f:SetTextColor(unpack(color or {0.91,0.93,0.95}))
    return f
end
local function btn(parent,x,y,w,title,fn)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT",x,y) b:SetSize(w,23) b:SetText(title) b:SetScript("OnClick",fn)
    return b
end
local function backdrop(f)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(0.055,0.075,0.095,0.99) f:SetBackdropBorderColor(0.25,0.30,0.38,1)
end
function H.MakeUI()
    if H.ui then return end
    local f=CreateFrame("Frame","ProfessionHelperAuctionFrame",UIParent,"BackdropTemplate")
    H.ui=f
    f:SetSize(760,565) f:SetScale(min(1,(UIParent:GetWidth()-36)/760,(UIParent:GetHeight()-36)/565)) f:SetPoint("CENTER",UIParent,"CENTER") f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true) f:EnableMouse(true) f:SetMovable(true) f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    backdrop(f)
    local gold={0.94,0.72,0.33}
    label(f,18,-16,600,20,gold):SetText(tr("Full shopping list"))
    btn(f,661,-12,80,tr("Close"),function() f:Hide() end)
    f.scope=label(f,18,-47,720,12)
    f.scan=btn(f,18,-70,135,tr("Scan prices"),function()
        if H.IsOpen() then H.Scan() elseif A.Nav then A.Nav.Go("ah") end
    end)
    f.stop=btn(f,160,-70,115,tr("Stop search"),function() H.StopScan() msg(tr("Search stopped.")) end)
    f.mail=btn(f,282,-70,176,tr("Mail collected"),function()
        if H.quote or H.scanning then return end
        A.db.ahPending={} A.ScanBags() A.Refresh()
        if H.IsOpen() then H.Scan() else H.materialSource=H.goalMode and shoppingRows() or A.lastRows H.rows=H.MakeRows(H.materialSource) H.Draw() end
    end)
    f.balance=label(f,470,-76,270,12)
    f.reserved=label(f,18,-100,720,11,{0.66,0.74,0.82})
    label(f,18,-125,205,12,gold):SetText(tr("Material / source"))
    label(f,225,-125,64,12,gold):SetText(tr("Missing"))
    label(f,300,-125,120,12,gold):SetText(tr("From/pc."))
    label(f,428,-125,158,12,gold):SetText(tr("Total price"))
    label(f,583,-125,158,12,gold):SetText(tr("Buy"))
    local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",18,-146) scroll:SetSize(703,235)
    local child=CreateFrame("Frame",nil,scroll) child:SetSize(703,1) scroll:SetScrollChild(child)
    f.child=child f.rows={}
    f.total=label(f,18,-394,720,15,gold)
    f.status=label(f,18,-419,720,12,{0.73,0.82,0.90})
    f.status:SetHeight(31)
    f.quote=label(f,18,-455,720,13)
    f.quote:SetHeight(35)
    f.confirm=btn(f,18,-526,619,tr("Buy selected"),function()
        if H.quote and H.quote.stage=="priced" then H.Confirm() elseif f.needsScan then H.Scan() else H.BuySelected() end
    end)
    f.confirm:SetHeight(31)
    f.cancel=btn(f,643,-526,98,tr("Cancel"),H.CancelQuote)
    f:SetScript("OnHide",function() H.StopScan() H.CancelQuote() end)
    f:Hide()
end
function H.DisplayRows()
    local byID={}
    for _,row in ipairs(H.rows) do byID[row.id]=row end
    local output={}
    if H.materialSource and A.MaterialRows then
        local source=H.materialSource
        if H.enchantKey then source=shoppingRows()
        elseif H.goalMode and A.wizard and A.wizard:IsShown() then source=A.wizardRows or source
        elseif not H.goalMode and A.lastRows then source=A.lastRows end
        for _,r in ipairs(A.MaterialRows(source)) do
            if r.buy>0 or r.post>0 then
                r.auction=byID[r.id]
                output[#output+1]=r
            end
        end
    else
        -- UI can also be opened before a plan snapshot is available.
        for _,row in ipairs(H.rows) do
            output[#output+1]={id=row.id,name=row.name,buy=row.qty,post=0,
                kind="ah",auction=row}
        end
    end
    return output
end
function H.Draw()
    local f=H.ui
    if not f then return end
    f.scope:SetText("Plan: "..(H.scope or tr("Selected material plan"))..tr("  |  AH + NPC, after inventory and smelting"))
    f.scan:SetText(H.IsOpen() and tr("Scan prices") or tr("/way to AH"))
    f.scan:SetEnabled(not H.scanning and not H.quote and (H.IsOpen() or (A.Nav and A.Nav.Nearest("ah")~=nil)) and true or false)
    f.stop:SetEnabled(H.scanning and true or false)
    f.mail:SetEnabled(not H.scanning and not H.quote)
    f.balance:SetText(tr("Your gold: ")..money(GetMoney and GetMoney() or nil))
    local reserved=0
    for _,q in pairs(pending()) do reserved=reserved+q end
    f.reserved:SetText(reserved>0 and (tr("Reserved after purchase: ")..reserved..tr(" pcs. – use Mail collected only when all have arrived.")) or tr("NPC goods are purchased from vendors. AH purchases require confirmation."))
    local total,complete,chosen,buyable,npcTotal,needsScan=0,true,0,0,0,false
    local list=H.DisplayRows()
    for i,r in ipairs(list) do
        local w=f.rows[i]
        if not w then
            w=CreateFrame("Frame",nil,f.child)
            w:SetPoint("TOPLEFT",0,-(i-1)*32) w:SetSize(703,30)
            local bg=w:CreateTexture(nil,"BACKGROUND") bg:SetAllPoints()
            bg:SetColorTexture(0.13,0.17,0.22,i%2==0 and 0.9 or 0.45)
            w.select=CreateFrame("CheckButton",nil,w,"UICheckButtonTemplate")
            w.select:SetSize(23,23) w.select:SetPoint("TOPLEFT",0,-3)
            w.select:SetScript("OnClick",function(self) if w.row then w.row.selected=self:GetChecked() and true or false H.Draw() end end)
            w.name=label(w,28,-8,174,12)
            w.qty=label(w,207,-8,70,12)
            w.unit=label(w,282,-8,126,12)
            w.price=label(w,410,-8,150,12)
            w.buy=btn(w,565,-3,135,tr("Buy"),function()
                local entry=w.material
                if not entry then return end
                if entry.kind=="npc" then A.Nav.Go(entry.id)
                elseif entry.kind=="mail" then A.Nav.Go("mail")
                elseif entry.kind=="ah" then
                    if not H.IsOpen() then A.Nav.Go("ah")
                    elseif w.row and w.row.qty==entry.buy and w.row.estimate and w.row.estimate.qty>0 then H.StartPurchase(w.row)
                    else H.Scan() end
                end
            end)
            f.rows[i]=w
        end
        local row=r.auction
        w.material=r w.row=row
        w.select:SetShown(r.kind=="ah")
        w.name:SetText((r.kind=="npc" and "|cffffd18a[NPC]|r " or r.kind=="mail" and tr("|cfff5c86c[MAIL]|r ") or "|cff91c5ff[AH]|r ")..r.name)
        w.qty:SetText(r.buy>0 and ("|cffff7777"..r.buy.."|r") or (tr("Mail ")..r.post))
        if r.kind=="npc" then
            local unit=(A.vendorPrice[r.id] or 0)
            npcTotal=npcTotal+r.buy*unit
            w.unit:SetText(money(unit))
            w.price:SetText(money(r.buy*unit))
            w.buy:SetText(tr("/way to NPC"))
            w.buy:SetEnabled(A.Nav and A.Nav.Nearest(r.id)~=nil)
        elseif r.kind=="mail" then
            w.unit:SetText("—") w.price:SetText(tr("Awaiting mail"))
            w.buy:SetText(tr("/way to mailbox"))
            w.buy:SetEnabled(A.Nav and A.Nav.Nearest("mail")~=nil)
        else
            local valid=row and row.qty==r.buy
            local e=valid and row.estimate
            local selected=not row or row.selected~=false
            w.select:SetChecked(selected)
            w.select:SetEnabled(valid and not H.scanning and not H.quote)
            if selected then chosen=chosen+1 end
            w.unit:SetText(e and e.unit and money(e.unit) or "—")
            if e and e.qty>0 then
                if selected then buyable=buyable+1 total=total+e.total if e.qty<r.buy then complete=false end end
                w.price:SetText(money(e.total)..(e.qty<r.buy and (" ("..e.qty..")") or ""))
                w.buy:SetText(e.kind=="item" and tr("View cheapest lot") or (tr("Buy ")..e.qty))
            else
                w.price:SetText(valid and (row.status or "—") or tr("Scan prices"))
                w.buy:SetText(H.IsOpen() and tr("Scan prices") or tr("/way to AH"))
                if selected then
                    complete=false
                    if not valid or (not e and row.status==tr("Scan remaining")) then needsScan=true end
                end
            end
            w.buy:SetEnabled(not H.scanning and not H.quote and (H.IsOpen() or (A.Nav and A.Nav.Nearest("ah")~=nil)) and true or false)
        end
        w:Show()
    end
    for i=#list+1,#f.rows do f.rows[i]:Hide() end
    f.child:SetHeight(max(1,#list*32))
    f.total:SetText((complete and tr("Estimate: ") or tr("Partial estimate: "))..money(total+npcTotal).."   |   AH: "..money(total).."   |   NPC: "..money(npcTotal))
    f.status:SetText((H.status or tr("Select Scan prices."))..(npcTotal>0 and tr(" NPC price before discount.") or "")..(H.spent>0 and (tr(" Bought on AH for ")..money(H.spent)..".") or ""))
    local q=H.quote
    if q then
        f.quote:SetText((q.row and q.row.name or A.ItemName(q.id) or tostring(q.id)).." × "..q.qty..(q.price and ("   |   "..money(q.price)..tr(" total")) or tr("   |   Waiting for price")))
    else f.quote:SetText(H.IsOpen() and tr("Buy selected AH goods; NPC goods are bought separately from vendors.") or tr("Open AH for current prices. Use /way on NPC goods to find vendors.")) end
    if q and q.stage=="priced" then
        f.confirm:SetText(tr("Confirm ")..q.qty..tr(" pcs. – ")..money(q.price))
        f.confirm:SetEnabled(true)
    elseif q then
        f.confirm:SetText(tr("Wait for AH…")) f.confirm:SetEnabled(false)
    else
        f.confirm:SetText(needsScan and tr("Scan prices") or (H.spent>0 and tr("Next AH purchase") or tr("Buy selected AH goods")).." – "..money(total))
        f.confirm:SetEnabled(H.IsOpen() and not H.scanning and chosen>0 and (buyable>0 or needsScan))
    end
    f.needsScan=needsScan
    f.cancel:SetEnabled(q and q.stage~="buying" and true or false)
end
function H.Open(goalMode,enchantKey,goal)
    if H.enchantKey~=enchantKey then
        if H.quote or H.scanning then H.ui:Show() return end
        H.rows={}
    end
    H.enchantKey,H.enchantGoal=enchantKey,goal
    if H.goalMode~=(goalMode==true) or H.goalTarget~=A.db.target then
        H.rows={} H.goalTarget=A.db.target
    end
    H.goalMode=goalMode==true
    H.MakeUI()
    H.ui:Show()
    if H.quote then H.Draw()
    elseif H.IsOpen() then H.Scan()
    else
        H.materialSource=H.goalMode and shoppingRows() or A.lastRows
        H.rows=H.MakeRows(H.materialSource)
        H.scope=H.goalMode and ("Skill "..(A.Skill(A.Profile().id) or "?").." → "..(H.enchantGoal or A.db.target)) or tr("Selected material plan")
        msg(tr("Open Auction House – the guide fetches prices automatically."))
    end
end

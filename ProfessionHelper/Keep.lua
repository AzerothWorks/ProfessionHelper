local A=ProfessionHelper
local tr=A.L
local min,max,floor=math.min,math.max,math.floor
local K={items={}}
A.Keep=K

-- Gross requirements, before the shopping planner subtracts existing stock.
-- Never run a recipe scan from a tooltip hook.
function K.Build(steps,rank,counts)
    local list={}
    K.items=list
    if not rank then return end
    local function add(id,n,nextStep)
        if n<=0 then return end
        local r=list[id]
        if not r then r={id=id,need=0,nextStep=nextStep} list[id]=r end
        r.need=r.need+n
    end
    for _,s in ipairs(steps) do
        local n=counts[s.key] or 0
        if n>0 then
            for _,m in ipairs(s.mats) do add(m[1],n*m[2],s) end
        end
    end
    for _,s in ipairs(steps) do
        local r=list[s.output]
        if r then r.component=true end
    end
    -- Include held bars committed to alloy production, e.g. copper for bronze.
    if A.db.smelt and (A.Profile().id==164 or A.Profile().id==202) then
        local req={}
        for id,r in pairs(list) do if A.smelts[id] then req[id]=r.need end end
        local rows=A.Planner.Allocate(req,A.Owned(),{smelt=true,mining=A.Skill(186) or 0})
        for id,row in pairs(rows) do
            list[id].component=true
            for input,n in pairs(row.spent or {}) do
                if A.smelts[input] then add(input,n,list[id].nextStep) list[input].component=true end
            end
        end
    end
    local tools=A.RequiredTools(A.db.target)
    if A.Profile().id==333 then
        local rods={6218,6339,11130,11145,16207}
        local highest=0
        for i,id in ipairs(rods) do if (A.bags[id] or 0)>0 then highest=i end end
        for i,id in ipairs(rods) do if i<highest then tools[id]=nil end end
        if highest>0 then tools[rods[highest]]=1 end
    end
    for id,n in pairs(tools) do add(id,n) list[id].tool=true end
    for id,r in pairs(list) do
        local bank=A.db.includeBank and (A.db.bank[id] or 0) or 0
        r.keep=r.tool and 1 or max(0,r.need-bank)
        r.held=min(r.keep,A.bags[id] or 0)
    end
end
function K.Update()
    if not A.db then return end
    local rank=A.Skill(A.Profile().id)
    if not rank then K.items={} return end
    local steps=A.GetSteps(A.db,true)
    local counts=A.Planner.ProgressPlan(steps,rank,A.db.target,A.Owned(),A.db.extras)
    K.Build(steps,rank,counts)
end
local function summary()
    local names={}
    for id,r in pairs(K.items) do
        if r.held>0 and (r.component or r.tool) then
            names[#names+1]=r.held.." × "..A.ItemName(id)
        end
    end
    table.sort(names)
    return names
end
function K.HasItems()
    for _,r in pairs(K.items) do if r.held>0 and (r.component or r.tool) then return true end end
    return false
end
function K.Consumes(step)
    for _,m in ipairs(step and step.mats or {}) do
        local r=K.items[m[1]]
        if r and r.component and r.held>0 then return true end
    end
    return false
end
function K.Warn()
    local names=summary()
    for i=1,#names,3 do
        print("|cffff5555ProfessionHelper — "..tr("DO NOT SELL").."|r ("..A.ProfileName(A.Profile()).."): "..table.concat(names,", ",i,min(i+2,#names)))
    end
end
function K.Label(t)
    local names=summary()
    local r=t.step and K.items[t.step.output]
    if r and r.keep>0 and (r.component or r.tool) then
        return tr("DO NOT SELL").."  ·  "..A.ItemName(r.id).."  "..r.held.."/"..r.keep.."  "..tr("in bags")
    end
    if #names==0 then return tr("No reserved components in bags") end
    local first=names[1]
    if t.step then
        for _,m in ipairs(t.step.mats) do
            local v=K.items[m[1]]
            if v and v.component and v.held>0 then first=v.held.." × "..A.ItemName(m[1]) break end
        end
    end
    return tr("DO NOT SELL").."  ·  "..first..(#names>1 and ("  (+"..(#names-1)..")") or "")
end
local function tip(tt,data)
    if tt~=GameTooltip then return end
    local id=data and data.id
    if not id and tt.GetItem then
        local _,link=tt:GetItem()
        id=link and tonumber(link:match("item:(%d+)"))
    end
    local r=id and K.items[id]
    if not r or r.keep<=0 then return end
    tt:AddLine(tr("DO NOT SELL").."  ·  "..A.ProfileName(A.Profile()),1,.25,.2,true)
    tt:AddLine(tr("Keep in bags: ")..r.keep.." × "..A.ItemName(id),1,.82,.36,true)
    if r.nextStep then tt:AddLine(tr("Used for: ")..A.StepName(r.nextStep),1,1,1,true) end
end
local function safeTip(tt,data) pcall(tip,tt,data) end
function K.Init()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        if pcall(TooltipDataProcessor.AddTooltipPostCall,Enum.TooltipDataType.Item,safeTip) then return end
    end
    if GameTooltip and GameTooltip.HookScript then
        pcall(GameTooltip.HookScript,GameTooltip,"OnTooltipSetItem",function(tt) safeTip(tt) end)
    end
end

-- Count general-purpose slots only. Round down for partial stacks.
function K.Limit(id,out,batch)
    local C=C_Container or {}
    local free=C.GetContainerNumFreeSlots or GetContainerNumFreeSlots
    if not free then return min(batch,1) end
    local slots,room=0,0
    local getInfo=(C_Item and C_Item.GetItemInfo) or GetItemInfo
    local stack=1
    if id and getInfo then
        local ok,_,_,_,_,_,_,_,n=pcall(getInfo,id)
        if ok and type(n)=="number" and n>0 then stack=n end
    end
    for bag=0,(NUM_BAG_SLOTS or 4) do
        local n,kind=free(bag)
        if n and (not kind or kind==0) then slots=slots+n end
        if stack>1 and C.GetContainerNumSlots and C.GetContainerItemInfo then
            for i=1,(C.GetContainerNumSlots(bag) or 0) do
                local x=C.GetContainerItemInfo(bag,i)
                if x and x.itemID==id and not x.isLocked then room=room+max(0,stack-(x.stackCount or stack)) end
            end
        end
    end
    if id==4246 then
        -- Leave room for the first Dark Leather Belt.
        batch=min(batch,5)
        if slots>1 then slots=slots-1 end
    end
    return min(batch,floor((slots*stack+room)/(out or 1)))
end

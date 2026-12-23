local A = ProfessionHelper
local P = {}
A.Planner = P
local ceil, floor, min, max = math.ceil, math.floor, math.min, math.max
local function copy(t) local r={} for k,v in pairs(t or {}) do r[k]=v end return r end
local function add(t,k,n) t[k]=(t[k] or 0)+n end

-- Recompute from current skill and inventory. Traverse the recipe DAG in reverse
-- order so downstream components are reserved before raw material quantities.
function P.CraftCount(s,from,target)
    if s.tool then return 0 end
    if target<=s.lo or from>=s.hi then return 0 end
    local span=min(target,s.hi)-max(from,s.lo)
    return span>0 and ceil(s.qty*span/(s.hi-s.lo)) or 0
end
function P.ProgressPlan(steps,from,target,owned,extras)
    owned,extras=owned or {},extras or {}
    local counts,prep,info,demand={},{},{},{}
    if from<target then demand=A.RequiredTools(target) end
    for j=#steps,1,-1 do
        local s=steps[j]
        local base=P.CraftCount(s,from,target)
        if base>0 then base=max(1,base+(extras[s.key] or 0)) end
        local q=base
        if s.stock then
            local required=demand[s.output] or 0
            local have=s.tool and A.ToolCount(s.output,owned) or (owned[s.output] or 0)
            local missing=max(0,required-have)
            local casts=ceil(missing/s.out)
            if not s.limitedStock then q=max(q,casts) end
            prep[s.key]={id=s.output,required=required,have=have,missing=missing,casts=casts}
            if s.tool then q=casts end
        end
        counts[s.key]=q
        info[s.key]={done=A.Tracker and A.Tracker.Count(s.key) or 0,
            goal=(A.Tracker and A.Tracker.Count(s.key) or 0)+q,left=q,
            skillLeft=max(0,min(s.hi,target)-max(s.lo,from)),historical=q==0 and from>=s.hi,seed=false}
        if q>0 then
            for _,m in ipairs(s.mats) do add(demand,m[1],q*m[2]) end
        end
    end
    local active,prepIndex
    for j,s in ipairs(steps) do
        if (counts[s.key] or 0)>0 and from>=s.lo then
            active=j
            if s.stock and not s.limitedStock and prep[s.key].casts>0 then prepIndex=j end
            break
        end
    end
    return counts,prep,active,prepIndex,info
end
function P.Requirements(steps,from,target,owned,options)
    options=options or {}
    local req,produced,used,included,toMake={},{},{},{},{}
    local known=options.known or {}
    local has=false
    for _,s in ipairs(steps) do
        local q=options.counts and options.counts[s.key]
        if q==nil then q=P.CraftCount(s,from,target) end
        if q>0 then
            has=true included[#included+1]={step=s,count=q}
            for _,m in ipairs(s.mats) do add(req,m[1],q*m[2]) end
            if s.stock then
                add(produced,s.output,q*s.out)
                add(toMake,s.output,q*s.out)
            end
            if s.schematic and not known[s.spell] then req[s.schematic]=1 end
            if s.unlock and not known[s.spell] and options.quests~=false and not (options.questsDone or {})[s.unlock.quest] then add(req,12359,s.unlock.cost or 0) end
        end
    end
    if has then
        local profile=A.Profile()
        local caps=options.single and (steps[1] and steps[1].lo+1 or target) or target
        for id,n in pairs(A.RequiredTools(caps)) do
            if A.ToolCount(id,owned or {})>((owned or {})[id] or 0) then
                -- A higher runed rod satisfies the requirement.
            else req[id]=max(req[id] or 0,n) end
        end
        if not options.single then
            local _,cap=A.Skill(profile.id)
            cap=cap or math.ceil(from/75)*75
            if profile.book and cap<=150 and target>150 then req[profile.book]=1 end
            if profile.questMats and cap<=225 and target>225 then
                for _,m in ipairs(profile.questMats) do add(req,m[1],m[2]) end
            end
        end
    end
    for id,n in pairs(produced) do
        req[id]=max(0,(req[id] or 0)-n)
    end
    for id,n in pairs(req) do if n<=0 then req[id]=nil end end
    return req,used,included,toMake
end

-- Reserve every direct requirement before allowing conversions to use surplus.
-- Each conversion is a whole batch; a failed multi-input batch is rolled back.
-- This prevents spending the same iron on both Iron Bar and Steel Bar rows.
function P.Allocate(req, owned, settings)
    settings=settings or {}
    local pool,rows,ids=copy(owned),{},{}
    for id,n in pairs(req) do if n>0 then ids[#ids+1]=id end end
    table.sort(ids)
    for _,id in ipairs(ids) do
        local n=req[id]
        local direct=min(n,pool[id] or 0)
        pool[id]=(pool[id] or 0)-direct
        rows[id]={id=id,need=n,direct=direct,smelt=0,missing=n-direct,spent={}}
    end
    -- Coal is an ordinary vendor item. When enabled, budget only the
    -- extra coal actually used to turn owned iron/ore into required steel.
    -- Do not assume it is already in bags, and do not buy extra iron.
    local coalExtra,coalBefore=0,pool[3857] or 0
    if settings.vendorCoal and settings.smelt~=false and (settings.mining or 0)>=165 and rows[3859] then
        coalExtra=rows[3859].missing
        add(pool,3857,coalExtra)
    end
    local function produce(id, amount, depth, journal)
        if amount<=0 or depth>6 then return 0 end
        local r=A.smelts[id]
        if not r or settings.smelt==false then return 0 end
        if (tonumber(settings.mining) or 0)<r.skill then return 0 end
        local batches=ceil(amount/r.out)
        local made=0
        for _=1,batches do
            local before=copy(pool)
            local mark=#journal
            local valid=true
            for _,input in ipairs(r.inputs) do
                local child,cost=input[1],input[2]
                local have=pool[child] or 0
                if have<cost then produce(child,cost-have,depth+1,journal) end
                if (pool[child] or 0)<cost then valid=false break end
                pool[child]=pool[child]-cost
            end
            if not valid then
                pool=before
                for i=#journal,mark+1,-1 do journal[i]=nil end
                break
            end
            add(pool,id,r.out)
            made=made+r.out
            journal[#journal+1]=id
        end
        return made
    end
    -- Single-metal bars first; alloy production then uses only their surplus.
    table.sort(ids,function(x,y)
        local rx,ry=A.smelts[x],A.smelts[y]
        local cx=rx and #rx.inputs or 0
        local cy=ry and #ry.inputs or 0
        if cx~=cy then return cx<cy end
        return x<y
    end)
    for _,id in ipairs(ids) do
        local row=rows[id]
        if row.missing>0 then
            local before=copy(pool)
            row.production={}
            produce(id,row.missing,0,row.production)
            local use=min(row.missing,pool[id] or 0)
            pool[id]=(pool[id] or 0)-use
            row.smelt=use
            row.missing=row.missing-use
            for input,n in pairs(before) do
                if input~=id and n>(pool[input] or 0) then row.spent[input]=n-(pool[input] or 0) end
            end
        end
    end
    if coalExtra>0 then
        local remaining=pool[3857] or 0
        local vendorUsed=max(0,coalExtra-remaining)
        local realUsed=max(0,coalBefore-max(0,remaining-coalExtra))
        if vendorUsed+realUsed>0 then
            local row=rows[3857] or {id=3857,need=0,direct=0,smelt=0,missing=0,spent={}}
            row.need=row.need+vendorUsed+realUsed
            row.direct=row.direct+realUsed
            row.missing=row.missing+vendorUsed
            rows[3857]=row
        end
        pool[3857]=max(0,remaining-coalExtra)
    end
    return rows,pool
end

-- The journal records only successful batches, including intermediate bars.
-- Consolidate independent identical batches, preserving dependency order.
function P.SmeltOperations(row)
    local list,by={},{}
    for _,id in ipairs(row and row.production or {}) do
        if not by[id] then
            local r=A.smelts[id]
            by[id]={id=id,batches=0,output=0,recipe=r}
            list[#list+1]=by[id]
        end
        local op=by[id]
        op.batches=op.batches+1
        op.output=op.output+op.recipe.out
    end
    return list
end

-- One shared presentation model for the wizard and shopping panel.
-- AH reservations are deliberately not counted as items physically in bags.
-- "Køb" is the actual remaining purchase amount, regardless of source.
function A.MaterialRows(source)
    local list={}
    local db=A.db or {}
    local derived,produced,order={}, {}, {}
    local roots={}
    for id in pairs(source or {}) do roots[#roots+1]=id end
    table.sort(roots)
    local sequence=0
    for _,id in ipairs(roots) do
        for _,op in ipairs(P.SmeltOperations(source[id])) do
            sequence=sequence+1
            if not order[op.id] then order[op.id]=sequence end
            produced[op.id]=(produced[op.id] or 0)+op.output
            for _,m in ipairs(op.recipe.inputs) do
                -- Coal is already represented by the real/vendor Coal row.
                if m[1]~=3857 then derived[m[1]]=(derived[m[1]] or 0)+op.batches*m[2] end
            end
        end
    end
    local combined={}
    for id,r in pairs(source or {}) do combined[id]=r end
    for id in pairs(derived) do
        if not combined[id] then combined[id]={id=id,need=0,direct=0,smelt=0,missing=0} end
    end
    for id,r in pairs(combined) do
        local extra=derived[id] or 0
        local need=math.max(0,r.need or 0)+extra
        if need>0 then
            local bags=(A.bags and A.bags[id]) or 0
            local bank=db.includeBank and ((db.bank or {})[id] or 0) or 0
            local smelt=math.min(need,math.max(0,produced[id] or r.smelt or 0))
            local post=math.min(math.max(0,r.missing or 0),math.max(0,(db.ahPending or {})[id] or 0))
            local buy=math.max(0,(r.missing or 0)-post)
            local bankNeed=math.min(bank,math.max(0,need-smelt-(r.missing or 0)-bags))
            local kind=buy>0 and (A.vendor[id] and "npc" or "ah")
                or (post>0 and "mail" or (bankNeed>0 and "bank" or (smelt>0 and "forge" or "ready")))
            local price=kind=="npc" and buy*(A.vendorPrice[id] or 0) or nil
            local priority=buy>0 and 1 or (post>0 and 2 or bankNeed>0 and 3 or smelt>0 and 4 or 5)
            list[#list+1]={id=id,name=A.ItemName(id) or tostring(id),need=need,bags=bags,bank=bank,
                smelt=smelt,post=post,buy=buy,bankNeed=bankNeed,kind=kind,price=price,priority=priority,
                intermediate=extra>0,smeltOrder=order[id]}
        end
    end
    table.sort(list,function(a,b)
        if a.priority~=b.priority then return a.priority<b.priority end
        if a.priority==4 and (a.smeltOrder or 99999)~=(b.smeltOrder or 99999) then return (a.smeltOrder or 99999)<(b.smeltOrder or 99999) end
        return a.name<b.name
    end)
    return list
end

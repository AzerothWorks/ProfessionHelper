local A=ProfessionHelper
local T={seen={},recent={},fallback={},waiting={}}
A.Tracker=T
local max,min,floor=math.max,math.min,math.floor
local function now() return GetTime and GetTime() or 0 end
function T.Init(rank)
    if not A.db or not rank or rank<1 then return nil end
    if not A.db.tracker then
        local state={start=rank,crafted={},seed={}}
        -- Old versions did not store real crafts. Never invent them from
        -- skill points. Ask for the total only for the already-started step.
        A.db.tracker=state
    end
    local d=A.db.tracker
    d.crafted=d.crafted or {}
    d.seed=d.seed or {}
    return d
end
function T.Count(key)
    local d=A.db and A.db.tracker
    return d and d.crafted and d.crafted[key] or 0
end
function T.SetCount(key,value)
    local rank=A.Skill(A.Profile().id)
    local d=T.Init(rank)
    if not d or not key or type(value)~="number" or value<0 then return end
    d.crafted[key]=max(0,floor(value))
    d.seed[key]=nil
    if A.Refresh then A.Refresh() end
end

-- Strict, actual progress. The guide quantities are a target, not a
-- proportion of the skill interval. Keep the skill checkpoint as a separate
-- condition; additional unlucky crafts are tracked as well.
function T.Plan(steps,rank,target,owned,extras)
    T.Init(rank)
    local counts,prep,active,pi,info=A.Planner.ProgressPlan(steps,rank,target,owned,extras)
    -- If a skill recipe can consume saved parts now, do it before restocking.
    if pi and not steps[pi].tool and rank<target then
        for j,s in ipairs(steps) do
            if rank>=s.lo and rank<s.hi and counts[s.key]>0 and not s.stock then
                local uses,ready=false,true
                for _,m in ipairs(s.mats) do
                    if m[1]==steps[pi].output then uses=true end
                    if (A.bags[m[1]] or 0)<m[2] then ready=false end
                end
                if uses and ready then active=j pi=nil break end
            end
        end
    end
    return counts,prep,active,pi,info
end
function A.CurrentPlan(steps,from,target,owned,extras)
    if A.db.manualSkill then return A.Planner.ProgressPlan(steps,from,target,owned,extras) end
    return T.Plan(steps,from,target,owned,extras)
end

local function findStep(spell)
    local rank=A.Skill(A.Profile().id)
    if not T.Init(rank) then return nil end
    local steps=A.GetSteps(A.db)
    local counts,_,active=T.Plan(steps,rank,A.db.target,A.Owned(),A.db.extras)
    if active and steps[active].spell==spell then return steps[active].key end
    local candidate
    for _,s in ipairs(steps) do
        if s.spell==spell and rank>=s.lo then
            if (counts[s.key] or 0)>0 then return s.key end
            candidate=s.key
        end
    end
    return candidate
end
local function record(key)
    local d=A.db and A.db.tracker
    if not d or not key then return end
    d.crafted[key]=(d.crafted[key] or 0)+1
end
function T.BeginBatch(step,n)
    T.batch={key=step.key,spell=step.spell,left=n,at=now()}
end
function T.EndBatch() T.batch=nil end
local function recordSpell(spell,keyHint)
    local b=T.batch
    if b and b.spell==spell and b.left>0 and now()-b.at<180 then
        record(b.key)
        b.left=b.left-1
        b.at=now()
        if b.left<=0 then T.batch=nil end
    else
        record(keyHint or findStep(spell))
    end
end
local function consume(list,spell)
    local t=list[spell]
    if not t then return false end
    while #t>0 and now()-t[1]>2.5 do table.remove(t,1) end
    if #t>0 then table.remove(t,1) return true end
    return false
end
local function push(list,spell)
    list[spell]=list[spell] or {}
    local q=list[spell]
    while #q>0 and now()-q[1]>2.5 do table.remove(q,1) end
    q[#q+1]=now()
end
function T.SpellSucceeded(unit,guid,spell)
    if unit~="player" or type(spell)~="number" then return end
    local key=findStep(spell)
    if not key then return end
    if guid and T.seen[guid] then return end
    if guid then
        T.seen[guid]=true
        C_Timer.After(60,function() T.seen[guid]=nil end)
    end
    if consume(T.fallback,spell) then return end
    local w=T.waiting[spell]
    if w then
        for _,r in ipairs(w) do
            if not r.used then r.used=true recordSpell(spell,r.key) return end
        end
    end
    recordSpell(spell,key)
    push(T.recent,spell)
end
function T.CraftBegin(spell)
    local key=findStep(spell)
    T.latest=key and {spell=spell,key=key,at=now()} or nil
end
-- Some clients send only the item result for a tradeskill. Check via the
-- game's own recipe schematic before using it as a fallback. Pair results
-- with successful spell casts so one craft is never intentionally counted twice.
function T.CraftResult(data)
    if type(data)~="table" or data.bonusCraft or data.isEnchant or (data.quantity or 0)<=0 then return end
    local l=T.latest
    if not l or now()-l.at>120 then return end
    local f=C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic
    local expected
    if f then
        local ok,s=pcall(f,l.spell,false)
        if ok and s then expected=s.outputItemID end
    end
    if not expected then
        for _,s in ipairs(A.GetSteps(A.db)) do if s.spell==l.spell and s.output then expected=s.output break end end
    end
    if not expected or expected~=data.itemID then return end
    local spell=l.spell
    if consume(T.recent,spell) then return end
    local r={key=l.key,used=false}
    T.waiting[spell]=T.waiting[spell] or {}
    local queue=T.waiting[spell]
    queue[#queue+1]=r
    C_Timer.After(0.65,function()
        if not r.used then
            r.used=true recordSpell(spell,r.key) push(T.fallback,spell)
            if A.Refresh and (not A.IsVisible or A.IsVisible()) then A.ScanBags() A.Refresh() end
        end
        for j=#queue,1,-1 do if queue[j]==r then table.remove(queue,j) break end end
    end)
end

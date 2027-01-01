local A=ProfessionHelper
local tr=A.L
local min,max,floor=math.min,math.max,math.floor
local function call(name,...)
    local f=C_TradeSkillUI and C_TradeSkillUI[name]
    if not f then return nil end
    local ok,result=pcall(f,...)
    if ok then return result end
end
local function message(msg)
    print("|cffedb854ProfessionHelper:|r "..msg)
end
function A.ActiveStep(steps,rank,target)
    if not rank or rank>=target then return nil end
    for i,s in ipairs(steps) do
        if rank>=s.lo and rank<s.hi then return s,i end
    end
end
function A.CraftState(fullBatch)
    local t={available=0,batch=0,estimate=0,blocked=true,status=""}
    local rank,cap=A.Skill(A.Profile().id)
    t.rank,t.cap=rank,cap
    if not rank then t.reason="profession" t.status=A.ProfileName(A.Profile())..tr(" could not be detected.") return t end
    local steps=A.GetSteps(A.db)
    local counts,prep,index,prepIndex,info=A.CurrentPlan(steps,rank,A.db.target,A.Owned(),A.db.extras)
    local step=index and steps[index]
    t.step=step
    t.prep=prepIndex and prep[step.key] or nil
    if not step then t.reason=rank>=A.db.target and "done" or "noroute" t.status=rank>=A.db.target and tr("Goal reached! All guide steps complete.") or tr("No recipe found for your skill level.") return t end
    t.progress=info and info[step.key]
    t.goal=min(step.hi,A.db.target)
    t.estimate=t.prep and (counts[step.key] or t.prep.casts) or (counts[step.key] or A.Planner.CraftCount(step,rank,t.goal))
    if not t.prep then t.estimate=max(1,t.estimate) end
    local bags=999
    local materials={}
    for _,m in ipairs(step.mats) do
        local n=A.ItemCount(m[1],false) or 0
        bags=min(bags,floor(n/m[2]))
        local c=n>=m[2] and "|cff72d59d" or "|cffff7777"
        materials[#materials+1]=(A.ItemName(m[1]) or tostring(m[1])).." "..c..n.."/"..m[2].."|r"
    end
    if step.enchant then
        t.available=max(0,bags)
        t.now=min(t.estimate,t.available)
        t.enchantLine=("Skill %d → %d  |  "..tr("Est. left: %d  |  Can do now: %d")):format(rank,t.goal,t.estimate,t.now)
    end
    t.materials=table.concat(materials,"   |   ")
    if A.db.manualSkill then t.reason="manual" t.status=tr("Manual plan – press Auto to craft from your actual skill.") return t end
    local upgrade=A.Trainer and A.Trainer.RankInfo(cap)
    if A.Trainer and A.Trainer.NeedRank(rank,cap) then
        t.reason=upgrade.method=="book" and "rankbook" or upgrade.method=="quest" and "rankquest" or "rank"
        t.status=tr("Learn ")..upgrade.name.." "..A.ProfileName(A.Profile())..tr(" before continuing (skill cap ")..cap..")." return t
    end
    if cap and rank>=cap and rank<A.db.target then
        if upgrade and not A.Trainer.LevelEligible(cap) then
            t.reason="ranklevel" t.requiredLevel=upgrade.level
            t.status=tr("The next rank requires character level ")..upgrade.level..tr(". Skill cap is ")..cap.."."
        else t.reason="rank" t.status=tr("Visit your trainer – skill cap ")..cap..tr(" reached.") end
        return t
    end
    local tools=A.RequiredTools(step.lo+1)
    if step.gather then
        if A.Profile().id~=356 or A.ToolCount(6256,A.bags)<1 then
            for id in pairs(tools) do if A.ToolCount(id,A.bags)<1 then t.reason="tool" t.tool=id t.status=tr("Missing ")..A.ItemName(id) return t end end
        end
        t.reason="gather" t.status=step.note return t
    end
    if t.progress and t.progress.seed and not t.prep then
        t.reason="seed" t.status=tr("Enter how many you have already crafted (0 if none), then Save.") return t
    end
    if InCombatLockdown and InCombatLockdown() then t.reason="combat" t.status=tr("Crafting is unavailable in combat.") return t end
    if not (C_TradeSkillUI and C_TradeSkillUI.CraftRecipe) then
        t.reason="unsupported" t.status=tr("CraftRecipe is unavailable in this client.") return t
    end
    local p=call("GetBaseProfessionInfo")
    if not p or p.professionID~=A.Profile().id or call("IsTradeSkillLinked") or call("IsTradeSkillGuild") or call("IsNPCCrafting") then
        t.reason="open" t.status=tr("Open your own profession.") return t
    end
    if A.professionClosed then t.reason="open" t.status=tr("Open the profession to craft.") return t end
    local recipe=call("GetRecipeInfo",step.spell)
    if not recipe then t.reason="recipe" t.status=tr("Recipe data missing. Learn the recipe or refresh the profession.") return t end
    if not A.RecipeMatches(step,recipe) then t.reason="recipe" t.status=tr("Recipe ID does not match the name; reopen and refresh the profession.") return t end
    if not recipe.learned then t.reason="recipe" t.status=tr("Learn the recipe from a trainer, plan or quest.") return t end
    if not t.prep and t.progress and t.progress.skillLeft>0 and recipe.canSkillUp==false then
        t.reason="grey" t.status=tr("The recipe no longer grants skill points. Learn a new recipe to reach the goal.") return t
    end
    for id in pairs(tools) do
        if step.output~=id and A.ToolCount(id,A.bags)<1 then
            t.reason="tool" t.tool=id t.status=tr("Missing tool: ")..A.ItemName(id) return t
        end
    end
    local count=call("GetCraftableCount",step.spell)
    -- Native count includes game-side constraints; bag count deliberately
    -- excludes stored bank stock and hypothetical smelting.
    if not step.enchant and type(count)=="number" then bags=min(bags,max(0,floor(count))) end
    t.available=max(0,bags)
    if t.available==0 then t.reason="materials" t.status=tr("Materials in bags or required tools missing.") return t end
    if step.enchant then
        t.reason="enchant" t.status=tr("Select an item manually for ")..A.StepName(step).."." return t
    end
    -- Small batch, explicitly clicked. No next recipe is crafted automatically.
    if t.prep then
        t.batch=min(t.available,t.estimate,fullBatch and 999 or 10)
    else
        -- Finish the required guide count, even if the skill checkpoint was
        -- already hit; extra leveling is reevaluated after each small batch.
        t.batch=min(t.available,max(1,t.estimate),fullBatch and 999 or 10)
        t.batch=min(t.batch,max(1,t.goal-rank))
    end
    -- Stop the native batch at the earliest point the next rank could be
    -- learned, instead of potentially running a large recipe into the cap.
    local limit=A.Trainer and A.Trainer.CraftLimit(rank,cap)
    if limit then t.batch=min(t.batch,limit) end
    if cap and rank<cap then t.batch=min(t.batch,cap-rank) end
    t.batch=A.Keep.Limit(step.output,step.out,t.batch)
    if t.batch<1 then
        t.reason="space" t.status=tr("Free bag space. Keep the marked components.") return t
    end
    t.blocked=false
    t.status=tr("Ready: ")..t.available..tr(" possible with available materials.")
    return t
end
function A.OpenProfession()
    if A.Skill(A.Profile().id) and C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then
        local ok,result=pcall(C_TradeSkillUI.OpenTradeSkill,A.Profile().id)
        if ok and result~=false then return end
    end
    message(tr("Open ")..A.ProfileName(A.Profile())..tr(" manually in the profession/spellbook window."))
end
function A.CraftCurrent(batch,fullBatch)
    -- Only called directly from the user's button click.
    if not A.ScanBags() then message(tr("Could not update bags. Try again.")) return end
    local state=A.CraftState(fullBatch)
    if A.displayedCraftKey and (not state.step or A.displayedCraftKey~=state.step.key or A.displayedCraftPrep~=(state.prep~=nil)) then
        message(tr("Next step changed – click Craft again.")) A.Refresh() return
    end
    if state.blocked then message(state.status) A.Refresh() return end
    if UnitCastingInfo and UnitCastingInfo("player") then message(tr("Wait until the current craft finishes.")) return end
    local n=batch and state.batch or 1
    if fullBatch and A.wizard and A.wizard.craftAmount~=n then message(tr("Quantity changed – click Craft again.")) A.Refresh() return end
    A.Tracker.BeginBatch(state.step,n)
    local ok,err=pcall(C_TradeSkillUI.CraftRecipe,state.step.spell,n)
    if not ok or err==false then A.Tracker.EndBatch() message(tr("Could not start crafting: ")..tostring(err)) end
end
-- Mining uses the same native batch API as Engineering.  An alloy
-- batch is measured in casts (one cast = two bronze bars).
function A.MiningOpen()
    local p=call("GetBaseProfessionInfo")
    return p and p.professionID==186 and not A.professionClosed
        and not call("IsTradeSkillLinked") and not call("IsTradeSkillGuild") and not call("IsNPCCrafting")
end
function A.SmeltState(rows,root)
    local list=A.Planner.SmeltOperations(rows and rows[root])
    local op=list[1]
    if not op then return nil end
    local t={id=op.id,root=root,spell=op.recipe.spell,output=op.output,planned=op.batches,out=op.recipe.out,batch=0}
    local materials,bank={},{}
    local possible=op.batches
    for _,m in ipairs(op.recipe.inputs) do
        local n=A.ItemCount(m[1],false) or 0
        local required=op.batches*m[2]
        materials[#materials+1]=(A.ItemName(m[1]) or tostring(m[1])).." "..n.."/"..required
        possible=min(possible,floor(n/m[2]))
        local stock=A.db.includeBank and ((A.db.bank or {})[m[1]] or 0) or 0
        if stock>0 and n<required then bank[#bank+1]=min(stock,required-n).." × "..A.ItemName(m[1]) end
    end
    t.materials=table.concat(materials,"  |  ")
    t.bank=table.concat(bank,", ")
    if possible==0 and #bank>0 then t.reason="bank" return t end
    if not A.MiningOpen() then t.reason="open" return t end
    if InCombatLockdown and InCombatLockdown() then t.reason="combat" return t end
    if not (C_TradeSkillUI and C_TradeSkillUI.CraftRecipe) then t.reason="unsupported" return t end
    local recipe=call("GetRecipeInfo",t.spell)
    if not recipe then t.reason="loading" return t end
    if not recipe.learned then t.reason="recipe" return t end
    local count=call("GetCraftableCount",t.spell)
    if type(count)=="number" then possible=min(possible,max(0,floor(count))) end
    if possible<1 then t.reason="materials" return t end
    t.batch=A.Keep.Limit(t.id,t.out,min(999,possible))
    if t.batch<1 then t.reason="space" end
    return t
end
function A.SmeltCurrent(expected)
    if not expected or not A.ScanBags() then return end
    local actual=A.SmeltState(A.GoalRows(),expected.root)
    if not actual or actual.reason or actual.id~=expected.id or actual.batch~=expected.batch then
        message(tr("Smelting plan changed – check and click again.")) A.Refresh() return
    end
    if UnitCastingInfo and UnitCastingInfo("player") then return end
    local ok,result=pcall(C_TradeSkillUI.CraftRecipe,actual.spell,actual.batch)
    if not ok or result==false then message(tr("Could not start smelting. Stand near a forge and try again.")) end
end
function A.StopCrafting()
    if C_TradeSkillUI and C_TradeSkillUI.StopRecipeRepeat then
        local ok=pcall(C_TradeSkillUI.StopRecipeRepeat)
        if ok then A.Tracker.EndBatch() return end
    end
    message(tr("Use Stop in the game's profession window."))
end
function A.DrawCraft()
    local f=A.frame
    local t=A.CraftState()
    local done=t.rank and t.rank>=A.db.target
    A.displayedCraftKey=t.step and t.step.key or nil
    A.displayedCraftPrep=t.prep~=nil
    f.craftTitle:SetText(t.step and ((t.prep and tr("Prepare: ") or "")..A.StepName(t.step)) or (done and tr("Goal reached") or A.ProfileName(A.Profile())))
    local progress=t.step and ("Skill "..t.rank.." → "..t.goal..tr("   |   approx. ")..t.estimate..tr(" crafts remaining")) or ""
    if t.enchantLine then progress=t.enchantLine
    elseif t.progress and not t.prep then
        local i=t.progress
        progress="Guide: "..i.done.."/"..i.goal..tr(" crafted  |  ")
            ..tr("Missing ")..i.left..tr(" pcs.  |  Skill ")..t.rank.." → "..t.goal
        if i.left==0 and i.skillLeft>0 then progress=progress..tr("  |  extra crafts needed") end
    elseif t.prep then
        progress=tr("Save for later  |  Stock: ")..t.prep.have.."/"..t.prep.required..
            tr("   |   Missing ")..t.prep.missing..tr(" pcs.")
    end
    f.craftProgress:SetText(progress)
    if f.craftedInput then
        local show=t.step and not t.step.enchant and not t.step.gather and t.progress and not t.prep and not A.db.manualSkill
        f.craftedLabel:SetShown(show and true or false)
        f.craftedInput:SetShown(show and true or false)
        f.craftedSave:SetShown(show and true or false)
        if show and not f.craftedInput:HasFocus() then f.craftedInput:SetText(tostring(t.progress.done)) end
        if show then f.craftedKey=t.step.key else f.craftedKey=nil end
    end
    f.craftMats:SetText(t.materials and (tr("In bags / per craft: ")..t.materials) or "")
    f.craftStatus:SetText(t.status)
    if f.openProfession then
        local service=A.Trainer and A.Trainer.IsOpen() and A.Trainer.Find()
        f.openProfession:SetEnabled(true)
        if t.reason=="rank" or t.reason=="profession" or (not A.db.manualSkill and service and service.rank) then
            if service and service.rank then
                A.Trainer.displayed=service
                f.openProfession:SetText(tr("Train next rank"))
                f.openProfession:SetEnabled(not A.Trainer.busy)
                f.openProfession:SetScript("OnClick",A.Trainer.Buy)
                f.craftStatus:SetText(service.name.." • "..A.AH.Money(service.cost))
            else
                f.openProfession:SetText(tr("/way to trainer"))
                f.openProfession:SetScript("OnClick",function() A.Nav.Go("trainer",(t.cap or 0)+75) end)
            end
        elseif t.reason=="ranklevel" then
            f.openProfession:SetText(tr("Requires level ")..t.requiredLevel)
            f.openProfession:SetEnabled(false)
            f.openProfession:SetScript("OnClick",nil)
        else
            f.openProfession:SetText(tr("Open ")..A.ProfileName(A.Profile()))
            f.openProfession:SetScript("OnClick",A.OpenProfession)
        end
    end
    f.craftStatus:SetTextColor(t.blocked and 1 or 0.45,t.blocked and 0.69 or 0.85,t.blocked and 0.35 or 0.61)
    f.craftOne:SetEnabled(not t.blocked)
    f.craftBatch:SetEnabled(not t.blocked and t.batch>1)
    f.craftBatch:SetText(t.batch>1 and (tr("Craft ")..t.batch..tr(" pcs.")) or tr("Craft batch"))
end

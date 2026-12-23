local A=ProfessionHelper
local tr=A.L
A.bags={}
local function number(v) return type(v)=="number" and v>=0 end
function A.ItemCount(id, bank)
    local fn=(C_Item and C_Item.GetItemCount) or GetItemCount
    if not fn then return nil end
    -- Explicitly exclude account bank, reagent bank and item charges.
    local ok,n=pcall(fn,id,bank or false,false,false,false)
    if ok and number(n) then
        -- WoW carries fishing poles as equipped items or in profession slots.
        -- GetItemCount may omit equipped weapons, so when count is zero check the main hand.
        if n==0 and GetInventoryItemID and GetInventoryItemID("player",16)==id then return 1 end
        return n
    end
end
function A.ScanBags()
    local counts={}
    for id in pairs(A.items) do
        local n=A.ItemCount(id,false)
        if n==nil then A.inventoryError=tr("Could not read bags.") return false end
        counts[id]=n
    end
    -- While a mailbox is open, newly received inventory reduces reserved
    -- auction quantities. Keep manual reset for uncertain/legacy purchases.
    if A.mailOpen and A.db and A.db.ahPending then
        for id,n in pairs(A.db.ahPending) do
            local old=A.bags[id]
            if old~=nil then
                local received=math.max(0,(counts[id] or 0)-old)
                if received>0 then
                    local left=math.max(0,n-received)
                    A.db.ahPending[id]=left>0 and left or nil
                end
            end
        end
    end
    A.bags=counts
    A.inventoryError=nil
    return true
end
function A.ScanBank()
    if not A.bankOpen or not A.db then return false end
    -- Bank counts are only persisted during an actual visit, never replaced
    -- with zeros by an inaccessible bank after closing it or on login.
    if C_Bank and C_Bank.CanUseBank and Enum and Enum.BankType then
        local bankType=Enum.BankType.Character
        if bankType~=nil then
            local ok,can=pcall(C_Bank.CanUseBank,bankType)
            if ok and not can then return false end
        end
    end
    local bank={}
    for id in pairs(A.items) do
        local bags=A.ItemCount(id,false)
        local total=A.ItemCount(id,true)
        if bags==nil or total==nil or total<bags then return false end
        bank[id]=total-bags
    end
    A.db.bank=bank
    A.db.bankTime=time()
    return true
end
function A.Owned()
    local all={}
    local bank=A.db and A.db.bank or {}
    for id in pairs(A.items) do
        all[id]=(A.bags[id] or 0)+((A.db.includeBank and bank[id]) or 0)
    end
    return all
end
function A.Skill(id)
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
        local ok,s=pcall(C_SkillInfo.GetSkillLineInfoByID,id)
        if ok and s and number(s.rank) and s.rank>0 then return s.rank,s.maxRank end
    end
    if C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID then
        local ok,s=pcall(C_TradeSkillUI.GetProfessionInfoBySkillLineID,id)
        if ok and s and number(s.skillLevel) and s.skillLevel>0 then return s.skillLevel,s.maxSkillLevel end
    end
    if GetProfessions and GetProfessionInfo then
        local profs={GetProfessions()}
        for _,index in pairs(profs) do
            local _,_,rank,maxrank,_,_,skillID=GetProfessionInfo(index)
            if skillID==id and rank>0 then return rank,maxrank end
        end
    end
    return nil
end
function A.KnownRecipes(steps)
    local known,done={},{}
    local db=A.db
    if db then db.learnedRecipes=db.learnedRecipes or {} end
    local saved=db and db.learnedRecipes or {}
    for _,s in ipairs(steps) do
        if not s.gather and C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo then
            local ok,r=pcall(C_TradeSkillUI.GetRecipeInfo,s.spell)
            if ok and r and r.learned and A.RecipeMatches(s,r) then saved[s.name]=true end
        end
        if s.spell and saved[s.name] then known[s.spell]=true end
        if s.unlock and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
            local ok,v=pcall(C_QuestLog.IsQuestFlaggedCompleted,s.unlock.quest)
            if ok and v then done[s.unlock.quest]=true end
        end
    end
    return known,done
end

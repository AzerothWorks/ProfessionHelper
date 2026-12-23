-- Keep canonical catalog IDs/names stable. Localized game text is used for
-- display and for verifying the same recipe on non-English clients.
local A=ProfessionHelper
local function call(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b=pcall(fn,...)
    if ok then return a,b end
end
local function nonempty(v) return type(v)=="string" and v~="" and v or nil end
local function english() return A.locale=="enUS" or A.locale=="enGB" end
function A.SpellName(id)
    return nonempty(call(C_Spell and C_Spell.GetSpellName,id)) or nonempty(call(GetSpellInfo,id))
end
function A.SpellSubtext(id)
    return nonempty(call(C_Spell and C_Spell.GetSpellSubtext,id)) or nonempty(call(GetSpellSubtext,id))
end
local deProfession={[164]="Schmiedekunst",[202]="Ingenieurskunst",[171]="Alchemie",[333]="Verzauberkunst",
 [165]="Lederverarbeitung",[197]="Schneiderei",[186]="Bergbau",[182]="Kräuterkunde",[393]="Kürschnerei",
 [185]="Kochkunst",[356]="Angeln",[129]="Erste Hilfe"}
function A.ProfileName(p)
    if not p then return "" end
    if english() then return p.name end
    local s=call(C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID,p.id)
    if type(s)=="table" and nonempty(s.name) then return s.name end
    s=call(C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID,p.id)
    if type(s)=="table" and nonempty(s.professionName) then return s.professionName end
    return (A.locale=="deDE" and deProfession[p.id]) or A.SpellName(p.ranks[1]) or p.name
end
function A.ItemName(id)
    if not id then return "?" end
    if not english() then
        local n=nonempty(call(C_Item and C_Item.GetItemNameByID,id))
            or nonempty(call(C_Item and C_Item.GetItemInfo,id)) or nonempty(call(GetItemInfo,id))
        if n then return n end
        -- Request uncached localized item data without replacing the catalog.
        if C_Item and C_Item.RequestLoadItemDataByID and not (A.itemRequested and A.itemRequested[id]) then
            A.itemRequested=A.itemRequested or {}; A.itemRequested[id]=true
            pcall(C_Item.RequestLoadItemDataByID,id)
        end
    end
    return A.items[id] or tostring(id)
end
function A.ExpectedRecipeName(step)
    if not step or step.gather then return nil end
    if english() then return step.name end
    return A.SpellName(step.catalogSpell or step.spell)
end
function A.RecipeMatches(step,recipe,recipeID)
    if not step or not recipe then return false end
    local id=recipeID or step.spell
    if recipe.recipeID and tonumber(recipe.recipeID)~=tonumber(id) then return false end
    local expected=A.ExpectedRecipeName(step)
    if expected and nonempty(recipe.name) and recipe.name~=expected then return false end
    -- A replacement ID may only be accepted by a verified name match.
    if id~=(step.catalogSpell or step.spell) and not (expected and recipe.name==expected) then return false end
    return true
end
function A.StepName(step)
    if not step then return "" end
    if step.gather or english() then return step.name end
    local recipe=call(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo,step.spell)
    if recipe and A.RecipeMatches(step,recipe) and nonempty(recipe.name) then return recipe.name end
    return A.ExpectedRecipeName(step) or step.name
end
function A.MapName(id,fallback)
    local info=call(C_Map and C_Map.GetMapInfo,id)
    return type(info)=="table" and nonempty(info.name) or fallback
end
function A.Faction()
    -- UnitFactionGroup's first return is the nonlocalized token.
    local token=call(UnitFactionGroup,"player")
    return token=="Alliance" and "Alliance" or token=="Horde" and "Horde" or nil
end

-- Configure this with a PUBLIC issue tracker URL after the project is published.
-- Do not put an email, webhook, token or private credential into the addon.
local A=ProfessionHelper
local tr=A.L
A.BugReportURL="https://github.com/AzerothWorks/ProfessionHelper/issues"
local function safe(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b,c,d=pcall(fn,...)
    if ok then return a,b,c,d end
end
local function value(v)
    if v==nil then return "unknown" end
    return tostring(v):gsub("[\r\n]"," ")
end
function A.BuildBugReport(description,errorDetails)
    local p=A.db and safe(A.Profile)
    local rank,cap
    if p then rank,cap=safe(A.Skill,p.id) end
    local client,build,_,interface=safe(GetBuildInfo)
    local state=p and safe(A.CraftState,true)
    local step=state and state.step
    local map=safe(C_Map and C_Map.GetBestMapForUnit,"player")
    local lines={
        "ProfessionHelper bug report",
        "Addon version: "..value(A.version),
        "Client/build/interface: "..value(client).." / "..value(build).." / "..value(interface),
        "Locale: "..value(A.locale),
        "Faction: "..value(safe(A.Faction)),
        "Profession: "..value(p and p.name).." ("..value(p and p.id)..")",
        "Skill/cap/goal: "..value(rank).." / "..value(cap).." / "..value(A.db and A.db.target),
        "Step key: "..value(step and step.key),
        "Recipe ID: "..value(step and step.spell),
        "Action reason: "..value(state and state.reason),
        "Craft estimate/available/batch: "..value(state and state.estimate).." / "..value(state and state.available).." / "..value(state and state.batch),
        "Map ID: "..value(map),
        "Bank cached: "..value(A.db and A.db.bankTime~=nil),
        "AH open: "..value(A.AH and safe(A.AH.IsOpen)),
        "Trainer open: "..value(A.Trainer and safe(A.Trainer.IsOpen)),
        "",
        "Steps / actual result / expected result:",
        (description and description~="" and description or "(not provided)"),
        "",
        "Lua error / additional details:",
        (errorDetails and errorDetails~="" and errorDetails or "(not provided)")
    }
    return table.concat(lines,"\n")
end
local function label(f,x,y,w,font,txt)
    local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontNormal")
    t:SetPoint("TOPLEFT",x,y); t:SetWidth(w); t:SetJustifyH("LEFT"); t:SetText(txt); return t
end
local function btn(f,x,y,w,txt,fn)
    local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT",x,y); b:SetSize(w,26); b:SetText(txt); b:SetScript("OnClick",fn); return b
end
local function area(f,x,y,w,h,limit)
    local bg=CreateFrame("Frame",nil,f,"BackdropTemplate")
    bg:SetPoint("TOPLEFT",x,y); bg:SetSize(w,h)
    bg:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    bg:SetBackdropColor(.025,.035,.05,1); bg:SetBackdropBorderColor(.3,.4,.5,1)
    local scroll=CreateFrame("ScrollFrame",nil,bg,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",8,-7); scroll:SetPoint("BOTTOMRIGHT",-26,7)
    local e=CreateFrame("EditBox",nil,scroll)
    e:SetMultiLine(true); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal or GameFontHighlight)
    e:SetWidth(w-42); e:SetMaxLetters(limit); e:SetTextInsets(0,0,2,2)
    scroll:SetScrollChild(e); e:SetHeight(h-14)
    -- Keep long reports scrollable, even with wrapped lines.
    e:SetScript("OnTextChanged",function(self)
        local lines=0
        for line in (self:GetText().."\n"):gmatch("(.-)\n") do
            lines=lines+math.max(1,math.ceil(#line/math.max(20,math.floor((w-42)/7))))
        end
        self:SetHeight(math.max(h-14,lines*16+12))
        if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
    end)
    e:SetScript("OnCursorChanged",function(self,_,y,_,height)
        local top=scroll:GetVerticalScroll()
        local bottom=top+scroll:GetHeight()
        local cursor=-y
        if cursor<top then scroll:SetVerticalScroll(math.max(0,cursor))
        elseif cursor+height>bottom then scroll:SetVerticalScroll(cursor+height-scroll:GetHeight()) end
    end)
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    bg:SetScript("OnMouseDown",function() e:SetFocus() end); bg:EnableMouse(true)
    return e
end
function A.ShowBugReport()
    if not A.bugReport then
        local f=CreateFrame("Frame","ProfessionHelperBugReport",UIParent,"BackdropTemplate")
        A.bugReport=f
        f:SetSize(650,635); f:SetPoint("CENTER"); f:SetClampedToScreen(true)
        f:SetScale(math.min(1,(UIParent:GetWidth()-36)/650,(UIParent:GetHeight()-36)/635))
        f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
        f:SetBackdropColor(.045,.065,.09,1); f:SetBackdropBorderColor(.38,.47,.56,1)
        if UISpecialFrames then tinsert(UISpecialFrames,"ProfessionHelperBugReport") end
        label(f,16,-14,600,"GameFontNormalLarge",tr("Bug report").." · ProfessionHelper "..A.version)
        local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
        label(f,16,-43,618,"GameFontHighlightSmall",tr("Review before sharing. No character name, realm, chat, email address or account details are collected automatically. Nothing is sent from the game."))
        label(f,16,-92,618,"GameFontNormal",tr("What happened? / Steps to reproduce"))
        f.description=area(f,16,-111,618,84,1800)
        label(f,16,-205,618,"GameFontNormal",tr("Error details (optional)"))
        f.details=area(f,16,-224,618,66,3000)
        local function generate()
            f.description:ClearFocus(); f.details:ClearFocus()
            f.report:SetText(A.BuildBugReport(f.description:GetText(),f.details:GetText()))
            f.report:SetFocus(); f.report:HighlightText()
        end
        btn(f,16,-300,190,tr("Generate report"),generate)
        btn(f,218,-300,170,tr("Select report"),function() f.report:SetFocus(); f.report:HighlightText() end)
        label(f,400,-306,220,"GameFontHighlightSmall",tr("Ctrl+C to copy."))
        f.report=area(f,16,-334,618,175,10000)
        local url=A.BugReportURL
        if type(url)=="string" and url:match("^https://") then
            label(f,16,-518,618,"GameFontHighlightSmall",tr("Select the text, press Ctrl+C, and paste it into the project’s issue tracker."))
            label(f,16,-547,618,"GameFontNormal",tr("Report destination (copy into browser):"))
            f.url=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); f.url:SetPoint("TOPLEFT",16,-565); f.url:SetSize(618,24)
            f.url:SetAutoFocus(false); f.url:SetText(url); f.url:SetScript("OnEditFocusGained",function(self) self:HighlightText() end)
        else
            label(f,16,-518,618,"GameFontHighlightSmall",tr("No public issue tracker is configured yet. Keep the report and share it with the maintainer through your existing support channel."))
        end
        btn(f,454,-601,180,tr("Close"),function() f:Hide() end)
        f:SetScript("OnHide",function() f.description:ClearFocus(); f.details:ClearFocus(); f.report:ClearFocus() if f.url then f.url:ClearFocus() end end)
        f:Hide()
    end
    local f=A.bugReport
    f.report:SetText(A.BuildBugReport(f.description:GetText(),f.details:GetText()))
    f:Show()
end

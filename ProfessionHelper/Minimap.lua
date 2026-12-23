local A=ProfessionHelper
local tr=A.L
local function angle(y,x)
    if math.atan2 then return math.atan2(y,x) end
    if x>0 then return math.atan(y/x) end
    if x<0 then return math.atan(y/x)+(y>=0 and math.pi or -math.pi) end
    return y>=0 and math.pi/2 or -math.pi/2
end
function A.InitMinimap()
    if A.minimapButton or not Minimap then return end
    local b=CreateFrame("Button","ProfessionHelperMinimapButton",Minimap)
    A.minimapButton=b
    b:SetSize(31,31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(Minimap:GetFrameLevel()+8)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetSize(22,22) icon:SetPoint("CENTER")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
    local border=b:CreateTexture(nil,"OVERLAY")
    border:SetSize(53,53) border:SetPoint("TOPLEFT",0,0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local function position()
        local a=tonumber(A.db.minimapAngle) or 225
        local r=math.rad(a)
        b:ClearAllPoints()
        b:SetPoint("CENTER",Minimap,"CENTER",math.cos(r)*(Minimap:GetWidth()/2+5),math.sin(r)*(Minimap:GetHeight()/2+5))
    end
    local function move()
        local x,y=GetCursorPosition()
        local cx,cy=Minimap:GetCenter()
        local scale=Minimap:GetEffectiveScale()
        if cx and cy and scale and scale>0 then
            A.db.minimapAngle=math.deg(angle(y/scale-cy,x/scale-cx))
            position()
        end
    end
    position()
    b:RegisterForClicks("LeftButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnClick",function(self)
        if self.dragging then return end
        A.Toggle()
    end)
    b:SetScript("OnDragStart",function(self)
        self.dragging=true
        self:SetScript("OnUpdate",move)
    end)
    b:SetScript("OnDragStop",function(self)
        self:SetScript("OnUpdate",nil)
        move()
        C_Timer.After(0,function() self.dragging=false end)
    end)
    b:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:AddLine("ProfessionHelper")
        GameTooltip:AddLine(tr("Click: open/close guide"),1,1,1)
        GameTooltip:AddLine(tr("Drag: move button"),0.7,0.7,0.7)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
end

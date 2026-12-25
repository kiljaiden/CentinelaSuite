--[[
    Centinela Suite 6 - Botón del minimapa (propio, sin librerías)
      Clic izquierdo: centro de control. Clic derecho: modo edición. Arrastrar: moverlo alrededor del minimapa.
]]
local C = Centinela
local L = C.L

local M = {}
C.Minimap = M

local SQUARE = { SQUARE = true, ["CORNER-TOPLEFT"] = true, ["CORNER-TOPRIGHT"] = true,
                 ["CORNER-BOTTOMLEFT"] = true, ["CORNER-BOTTOMRIGHT"] = true }

local function Place(b, angle)
    local rad = math.rad(angle or 200)
    local x, y = math.cos(rad), math.sin(rad)
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    local w = (Minimap:GetWidth() / 2) + 5
    local h = (Minimap:GetHeight() / 2) + 5
    if SQUARE[shape] then
        x = math.max(-w, math.min(x * w * 1.42, w))
        y = math.max(-h, math.min(y * h * 1.42, h))
    else
        x, y = x * w, y * h
    end
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function OnUpdateDrag(self)
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local s = Minimap:GetEffectiveScale()
    cx, cy = cx / s, cy / s
    local angle = math.deg(math.atan2(cy - my, cx - mx)) % 360
    C.db.global.minimap.angle = angle
    Place(self, angle)
end

function M:Init()
    if self.button then return end
    local b = CreateFrame("Button", "CentinelaMinimapButton", Minimap)
    b:SetWidth(31); b:SetHeight(31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local icon = b:CreateTexture(nil, "BACKGROUND")
    icon:SetTexture(C.LOGO)
    icon:SetWidth(20); icon:SetHeight(20)
    icon:SetPoint("TOPLEFT", 6, -5)
    b.icon = icon
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetWidth(53); border:SetHeight(53)
    border:SetPoint("TOPLEFT")
    b:SetScript("OnMouseDown", function() icon:SetTexCoord(0.05, 0.95, 0.05, 0.95) end)
    b:SetScript("OnMouseUp", function() icon:SetTexCoord(0, 1, 0, 1) end)
    b:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", OnUpdateDrag); GameTooltip:Hide() end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then C.EditMode:Toggle() else C:ToggleControl() end
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(C.TITLE .. " |cff8a7a5a" .. C.VERSION .. "|r")
        GameTooltip:AddLine(L.MINIMAP_LEFT, 1, 1, 1)
        GameTooltip:AddLine(L.MINIMAP_RIGHT, 1, 1, 1)
        GameTooltip:AddLine(L.MINIMAP_DRAG, 0.62, 0.58, 0.5)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.button = b
    self:Update()
end

function M:Update()
    local b = self.button
    if not b or not C.db then return end
    local g = C.db.global.minimap
    Place(b, g.angle)
    if g.show then b:Show() else b:Hide() end
end

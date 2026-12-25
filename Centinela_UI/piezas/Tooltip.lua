--[[
    Centinela Suite - Informacion (3.8)
    Las ventanas de informacion (tooltips) con el estilo de Centinela:
      * fondo plano del tema y borde del color de la clase (unidades) o de la calidad (objetos)
      * nombre en color de clase, hermandad con rango, objetivo de la unidad, barra de vida con cifras
      * nivel de objeto, ID de hechizo y de objeto
      * posicion: la de siempre, junto al cursor o fija (movible en /cen editar)
      * ocultar en combate (o salvo con Mayus pulsada) y escala propia
      * los menus desplegables de Blizzard con el mismo fondo
    Ideas de EllesmereUI (tooltips separados, posicion movible, ID de hechizo, objetivo de la unidad) y
    la interfaz Forever (borde de clase, barra de vida); codigo propio.
]]
local C = Centinela_UI.Piezas
local L = C.L
local CreateFrame, GetItemInfo = C.API.CreateFrame, C.API.GetItemInfo
local S = C.Skin

local T = { ready = false }
C.Tooltip = T

local function db() return C.db.tooltip end
local function active() return db().enabled and C.db.enabled end
local WHITE = "Interface\\Buttons\\WHITE8X8"

local TIPS = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3",
               "WorldMapTooltip", "WorldMapCompareTooltip1", "WorldMapCompareTooltip2", "FriendsTooltip" }
local MENUS = { "DropDownList1Backdrop", "DropDownList2Backdrop", "DropDownList1MenuBackdrop", "DropDownList2MenuBackdrop" }

local function ClassColor(unit)
    if not unit or not UnitIsPlayer(unit) then return nil end
    local _, class = UnitClass(unit)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and { c.r, c.g, c.b } or nil
end

local function Hex(c) return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end

-------------------------------------------------------------------------------
-- Fondo propio: una capa detras del tooltip (los de Blizzard se dejan transparentes)
-------------------------------------------------------------------------------
local function Skin(tt)
    if not tt or tt.cenSkin then return tt and tt.cenSkin end
    local sk = CreateFrame("Frame", nil, tt)
    sk:SetAllPoints(tt)
    sk:SetFrameLevel(math.max(0, tt:GetFrameLevel() - 1))
    sk.border = C.CreateBorder(sk, "BACKGROUND")
    tt.cenSkin = sk
    return sk
end

local function HideBlizzardBackdrop(tt)
    if tt.SetBackdropColor and tt.GetBackdrop and tt:GetBackdrop() then
        tt:SetBackdropColor(0, 0, 0, 0); tt:SetBackdropBorderColor(0, 0, 0, 0)
    end
    if tt.NineSlice then tt.NineSlice:SetAlpha(0) end
end

local function Paint(tt, border)
    local sk = tt.cenSkin
    if not sk then return end
    if not active() or not db().skin then sk:Hide(); if tt.NineSlice then tt.NineSlice:SetAlpha(1) end return end
    local d = db()
    HideBlizzardBackdrop(tt)
    local bg = S.C.bg
    local b = border or (d.accentBorder and S.C.accent) or d.borderColor
    sk.border:SetColors({ bg[1], bg[2], bg[3] }, d.bgAlpha, { b[1], b[2], b[3] }, 1)
    sk:Show()
end

local function SkinAll()
    for _, n in ipairs(TIPS) do
        local tt = _G[n]
        if tt and not tt.cenSkin then
            Skin(tt)
            tt:HookScript("OnShow", function(self) Paint(self, self.cenBorder) end)
            tt:HookScript("OnHide", function(self) self.cenBorder = nil end)
        end
    end
end

local function SkinMenus()
    if not active() or not db().menus then return end
    for _, n in ipairs(MENUS) do
        local f = _G[n]
        if f and f.SetBackdropColor then
            if not f.cenMenu then
                f.cenMenu = true
                f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
                f:HookScript("OnShow", function(self)
                    if not active() or not db().menus then return end
                    local bg, b = S.C.bg, S.C.border2
                    self:SetBackdropColor(bg[1], bg[2], bg[3], db().bgAlpha)
                    self:SetBackdropBorderColor(b[1], b[2], b[3], 1)
                end)
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Unidades
-------------------------------------------------------------------------------
local function UnitOf(tt)
    local _, unit = tt:GetUnit()
    if not unit then
        local mf = GetMouseFocus and GetMouseFocus()
        unit = mf and mf.GetAttribute and mf:GetAttribute("unit")
    end
    if not unit and UnitExists("mouseover") then unit = "mouseover" end
    return unit
end

local function OnUnit(tt)
    if not active() then return end
    local d = db()
    local unit = UnitOf(tt)
    if not unit then return end
    local cc = ClassColor(unit)
    -- borde
    if d.classBorder then
        if cc then tt.cenBorder = cc
        elseif d.reactionBorder then
            local r = UnitReaction(unit, "player")
            local rc = r and FACTION_BAR_COLORS and FACTION_BAR_COLORS[r]
            if rc then tt.cenBorder = { rc.r, rc.g, rc.b } end
        end
    end
    -- nombre en color de clase
    local line1 = _G[tt:GetName() .. "TextLeft1"]
    if line1 and cc and d.className then line1:SetTextColor(cc[1], cc[2], cc[3]) end
    -- hermandad con rango (la linea 2 de los jugadores con hermandad)
    if UnitIsPlayer(unit) then
        local guild, rank = GetGuildInfo(unit)
        local line2 = _G[tt:GetName() .. "TextLeft2"]
        if guild and line2 and line2:GetText() and line2:GetText():find(guild, 1, true) then
            local mine = IsInGuild() and GetGuildInfo("player") == guild
            local gc = mine and { 0.25, 1, 0.45 } or S.C.accent
            line2:SetText(Hex(gc) .. "<" .. guild .. ">|r" .. ((d.guildRank and rank) and (" |cff999999" .. rank .. "|r") or ""))
        end
    end
    -- objetivo
    if d.target and UnitExists(unit .. "target") then
        local tu = unit .. "target"
        local name
        if UnitIsUnit(tu, "player") then name = "|cffff4040" .. L.TT_YOU .. "|r"
        else
            local tc = ClassColor(tu)
            name = (tc and Hex(tc) or "|cffffffff") .. (UnitName(tu) or "?") .. "|r"
        end
        tt:AddLine(L.TT_TARGET .. ": " .. name)
    end
    Paint(tt, tt.cenBorder)
    tt:Show()
end

-- Barra de vida: textura, alto y cifras
local hpText
local function StyleHealthBar()
    local bar = GameTooltipStatusBar
    if not bar then return end
    local d = db()
    if not active() or not d.healthBar then
        if not d.healthBar and bar.cenStyled then bar:SetHeight(8) end
        if hpText then hpText:Hide() end
        return
    end
    bar.cenStyled = true
    bar:SetStatusBarTexture(C.Media:Fetch("statusbar", d.texture) or WHITE)
    bar:SetHeight(d.healthHeight)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 1, -2)
    bar:SetPoint("TOPRIGHT", GameTooltip, "BOTTOMRIGHT", -1, -2)
    if not bar.cenBg then
        bar.cenBg = C.CreateBorder(bar, "BACKGROUND", 1)
    end
    local bg = S.C.bg
    bar.cenBg:SetColors({ bg[1], bg[2], bg[3] }, 0.9, { 0, 0, 0 }, 1)
    if not hpText then
        hpText = bar:CreateFontString(nil, "OVERLAY")
        hpText:SetPoint("CENTER", 0, 0)
    end
    C.Media:Style(hpText, d, math.max(8, d.healthHeight + 1))
    if d.healthText then hpText:Show() else hpText:Hide() end
end

local function Short(v)
    if v >= 1e6 then return string.format("%.1fm", v / 1e6) end
    if v >= 1e4 then return string.format("%.0fk", v / 1e3) end
    return tostring(v)
end

local function OnHealthChanged(bar, value)
    if not hpText or not active() or not db().healthText then return end
    local unit = UnitOf(GameTooltip)
    local cur, max = value, select(2, bar:GetMinMaxValues())
    if unit and UnitHealthMax(unit) and UnitHealthMax(unit) > 0 then cur, max = UnitHealth(unit), UnitHealthMax(unit) end
    if not max or max <= 0 or not cur then hpText:SetText(""); return end
    if UnitIsDeadOrGhost and unit and UnitIsDeadOrGhost(unit) then hpText:SetText(L.TT_DEAD) return end
    hpText:SetText(string.format("%s / %s (%d%%)", Short(cur), Short(max), cur / max * 100 + 0.5))
    if unit and db().classHealth then
        local cc = ClassColor(unit)
        if cc then bar:SetStatusBarColor(cc[1], cc[2], cc[3]) end
    end
end

-------------------------------------------------------------------------------
-- Objetos y hechizos
-------------------------------------------------------------------------------
local function OnItem(tt)
    if not active() then return end
    local d = db()
    local _, link = tt:GetItem()
    if not link then return end
    local _, _, quality, ilvl, _, _, _, _, equipLoc = GetItemInfo(link)
    if d.qualityBorder and quality and quality >= 1 and GetItemQualityColor then
        local r, g, b = GetItemQualityColor(quality)
        tt.cenBorder = { r, g, b }
    end
    if d.itemLevel and ilvl and ilvl > 1 and equipLoc and equipLoc ~= "" then
        tt:AddLine(string.format(L.TT_ILVL, ilvl), 1, 0.82, 0)
    end
    if d.ids then
        local id = link:match("item:(%d+)")
        if id then tt:AddLine(L.TT_ITEM_ID .. " " .. id, 0.55, 0.55, 0.6) end
    end
    Paint(tt, tt.cenBorder)
end

local function OnSpell(tt)
    if not active() or not db().ids then return end
    local _, _, id = tt:GetSpell()
    if id then tt:AddLine(L.TT_SPELL_ID .. " " .. id, 0.55, 0.55, 0.6); tt:Show() end
end

-- Auras: ID en los beneficios y perjuicios
local function OnAura(tt, unit, index, filter)
    if not active() or not db().ids or not UnitAura then return end
    local id = select(11, UnitAura(unit, index, filter))
    if type(id) == "number" then tt:AddLine(L.TT_SPELL_ID .. " " .. id, 0.55, 0.55, 0.6); tt:Show() end
end

-------------------------------------------------------------------------------
-- Posicion, combate y escala
-------------------------------------------------------------------------------
local anchor
local function OnDefaultAnchor(tt, parent)
    if not active() then return end
    local d = db()
    if d.combat == "hide" and InCombatLockdown() and not (d.combatShift and IsShiftKeyDown()) then tt:Hide() return end
    if d.anchor == "cursor" then
        tt:SetOwner(parent, "ANCHOR_CURSOR")
    elseif d.anchor == "fixed" and anchor then
        tt:ClearAllPoints()
        tt:SetPoint(d.fixedPoint or "BOTTOMRIGHT", anchor, d.fixedPoint or "BOTTOMRIGHT", 0, 0)
    end
end

local function BuildAnchor()
    anchor = CreateFrame("Frame", "CentinelaTooltipAnchor", C:Holder("tooltip"))
    anchor:SetWidth(160); anchor:SetHeight(60)
    anchor:SetMovable(true); anchor:SetClampedToScreen(true)
    anchor.tex = anchor:CreateTexture(nil, "OVERLAY")
    anchor.tex:SetAllPoints(); C.SetColor(anchor.tex, 0.25, 0.68, 1, 0.25); anchor.tex:Hide()
    anchor.label = anchor:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    anchor.label:SetPoint("CENTER"); anchor.label:SetText(L.NAV_TOOLTIP); anchor.label:Hide()
end

function T:SetUnlocked(state)
    if not anchor then return end
    if state and db().anchor == "fixed" then anchor.tex:Show(); anchor.label:Show() else anchor.tex:Hide(); anchor.label:Hide() end
end

function T:Apply()
    if not T.ready then return end
    local d = db()
    for _, n in ipairs(TIPS) do
        local tt = _G[n]
        if tt then tt:SetScale(active() and d.scale or 1); if tt:IsShown() then Paint(tt, tt.cenBorder) end end
    end
    StyleHealthBar()
    SkinMenus()
    C:ApplyPoint(anchor, d.point)
end

function T:ResetPosition()
    db().point = { unpack(C.defaults.tooltip.point) }
    T:Apply()
end

function T:Init()
    if T.ready then return end
    T.ready = true
    BuildAnchor()
    SkinAll()
    GameTooltip:HookScript("OnTooltipSetUnit", OnUnit)
    for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3" }) do
        local tt = _G[n]
        if tt then tt:HookScript("OnTooltipSetItem", OnItem) end
    end
    GameTooltip:HookScript("OnTooltipSetSpell", OnSpell)
    if GameTooltip.SetUnitAura then
        hooksecurefunc(GameTooltip, "SetUnitAura", OnAura)
        hooksecurefunc(GameTooltip, "SetUnitBuff", function(tt, u, i, f) OnAura(tt, u, i, f or "HELPFUL") end)
        hooksecurefunc(GameTooltip, "SetUnitDebuff", function(tt, u, i, f) OnAura(tt, u, i, f or "HARMFUL") end)
    end
    if GameTooltip_SetDefaultAnchor then hooksecurefunc("GameTooltip_SetDefaultAnchor", OnDefaultAnchor) end
    if GameTooltipStatusBar then GameTooltipStatusBar:HookScript("OnValueChanged", OnHealthChanged) end
    C:RegisterEvent("PLAYER_REGEN_DISABLED", function()
        local d = db()
        if active() and d.combat == "hide" and not (d.combatShift and IsShiftKeyDown()) and GameTooltip:IsShown()
            and GameTooltip:GetOwner() == UIParent then GameTooltip:Hide() end
    end)
    T:Apply()
end

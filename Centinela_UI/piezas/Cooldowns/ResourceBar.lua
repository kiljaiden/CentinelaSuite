--[[
    Centinela - Barra de recursos personal (centrada bajo el personaje, junto al gestor de CD)
      * Vida (color de clase o propio) y poder (mana, ira, energia, foco, poder runico)
      * Mana del druida mientras esta en forma de oso/felino
      * Recurso de clase: puntos de combo (picaro, druida felino), runas (caballero de la muerte),
        totems (chaman) con su tiempo restante; en Pandaria, poder sagrado, chi, orbes, fragmentos, ascuas, furia y eclipse
    Todo configurable en Opciones > Barra de recursos; se mueve con /cen editar.
]]
local C = Centinela_UI.Piezas
local CreateFrame = C.API.CreateFrame
local L = C.L

local R = {}
C.Resource = R

local function db() return C.db.resource end

local POWER_COLORS = {
    [0] = { 0.0, 0.55, 1.0 },   -- mana
    [1] = { 0.9, 0.1, 0.1 },    -- ira
    [2] = { 1.0, 0.5, 0.25 },   -- foco
    [3] = { 1.0, 0.85, 0.1 },   -- energia
    [6] = { 0.0, 0.82, 1.0 },   -- poder runico
    [8] = { 0.35, 0.55, 0.95 }, [11] = { 0.0, 0.5, 1.0 }, [13] = { 0.6, 0.3, 0.95 }, [17] = { 0.79, 0.26, 0.99 }, [18] = { 1.0, 0.61, 0.0 },   -- 7.0: astral, voragine, demencia, furia y dolor
}
R.POWER_COLORS = POWER_COLORS
local RUNE_COLORS = { { 1, 0.15, 0.2 }, { 0.2, 0.85, 0.2 }, { 0.2, 0.7, 1 }, { 0.75, 0.35, 1 } }
local RUNE_ORDER = { 1, 2, 5, 6, 3, 4 } -- sangre, escarcha, profano (como la interfaz de Blizzard)
local TOTEM_COLORS = { { 1, 0.35, 0.1 }, { 0.65, 0.45, 0.2 }, { 0.2, 0.6, 1 }, { 0.85, 0.85, 1 } }
R.RUNE_COLORS, R.RUNE_ORDER, R.TOTEM_COLORS = RUNE_COLORS, RUNE_ORDER, TOTEM_COLORS

local anchor, health, power, altMana, segments = nil, nil, nil, nil, {}
local playerClass

local function NewBar(parent)
    local b = CreateFrame("StatusBar", nil, parent)
    b:SetMinMaxValues(0, 1)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.border = CreateFrame("Frame", nil, b)
    b.border:SetPoint("TOPLEFT", -1, 1); b.border:SetPoint("BOTTOMRIGHT", 1, -1)
    b.border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    b.border:SetBackdropBorderColor(0, 0, 0, 1)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetPoint("CENTER", 0, 0)
    return b
end

local function StyleBar(b, height, width)
    local d = db()
    b:SetHeight(height); b:SetWidth(width)
    local tex = C.Media:Fetch("statusbar", d.texture)
    b:SetStatusBarTexture(tex)
    b.bg:SetTexture(tex)
    b.bg:SetVertexColor(0, 0, 0, d.bgAlpha)
    if d.border then b.border:Show() else b.border:Hide() end
    -- aspecto del gestor de CD (cristal / dividido / contorno, bordes, sombras)
    if C.CDM and C.CDM.ApplyBarLook and C.db.cdm.look.applyResource then C.CDM.ApplyBarLook(b) end
    C.Media:Style(b.text, d, math.max(7, math.min(d.fontSize, height + 4)))
end

local function FormatValue(cur, max, mode)
    if mode == "none" or not max or max <= 0 then return "" end
    local pct = math.floor(cur / max * 100 + 0.5)
    local val = cur >= 10000 and string.format("%.1fk", cur / 1000) or tostring(cur)
    if mode == "percent" then return pct .. "%" end
    if mode == "value" then return val end
    return val .. " · " .. pct .. "%"
end

-- Que recurso de clase toca: "combo" | "runes" | "totems" | nil
local function ClassResource()
    if playerClass == "ROGUE" or (playerClass == "DRUID" and UnitPowerType("player") == 3) then return "combo", (select(2, C.ClassPower.Combo())) end
    if playerClass == "DEATHKNIGHT" then return "runes", 6 end
    if playerClass == "SHAMAN" then return "totems", 4 end
    return C.ClassPower.Kind()      -- recursos de las expansiones siguientes
end

function R:ApplySettings()
    if not anchor then return end
    local d = db()
    anchor:SetScale(d.scale)
    local width = R.attachedTo and R.attachedWidth or d.width
    anchor:SetWidth(width)
    if R.attachedTo then
        anchor:SetScale(1)
    else
        C:ApplyPoint(anchor, d.point)
    end
    local y = 0
    local function Place(b, show, height)
        b:ClearAllPoints()
        if not show then b:Hide(); return end
        StyleBar(b, height, width)
        b:SetPoint("TOP", anchor, "TOP", 0, -y)
        b:Show()
        y = y + height + d.spacing
    end
    Place(health, d.showHealth, d.healthHeight)
    Place(power, d.showPower, d.powerHeight)
    local showAlt = d.showPower and d.showManaInForms and C.ClassPower.HasAltMana()
    Place(altMana, showAlt, math.max(4, math.floor(d.powerHeight / 2)))
    local kind, n = ClassResource()
    R.kind, R.segCount = kind, n
    for i = 1, 6 do
        local s = segments[i]
        s:ClearAllPoints()
        if d.showClass and kind and i <= n then
            local gap = 3
            local w = (width - gap * (n - 1)) / n
            StyleBar(s, d.classHeight, w)
            s:SetPoint("TOPLEFT", anchor, "TOPLEFT", (i - 1) * (w + gap), -y)
            s:Show()
        else
            s:Hide()
        end
    end
    if d.showClass and kind then y = y + d.classHeight end
    anchor:SetHeight(math.max(4, y))
end

local function ClassColor()
    local c = RAID_CLASS_COLORS[playerClass or ""]
    if c then return c.r, c.g, c.b end
    return 0.2, 0.9, 0.3
end

function R:Update()
    if not anchor then return end
    local d = db()
    local previewing = C.unlocked or C.Options:IsPreviewing("resource")
    if not d.enabled or not C.db.enabled or (UnitHasVehicleUI and UnitHasVehicleUI("player")) then
        anchor:Hide()
        return
    end
    local inCombat = UnitAffectingCombat("player")
    local alpha = (R.attachedTo or inCombat or previewing or (d.showWithTarget and UnitExists("target"))) and 1 or d.oocAlpha
    if alpha <= 0 then anchor:Hide() return end
    anchor:Show()
    anchor:SetAlpha(alpha)
    if previewing and not R.attachedTo then anchor.bg:Show() else anchor.bg:Hide() end

    -- cambio de forma (druida): rehace la disposicion
    local kind, count = ClassResource()
    local pt = UnitPowerType("player")
    if kind ~= R.kind or count ~= R.segCount or pt ~= R.lastPowerType then R.lastPowerType = pt; R:ApplySettings() end

    if health:IsShown() then
        local cur, max = UnitHealth("player") or 0, UnitHealthMax("player") or 0
        health:SetValue(max > 0 and cur / max or 0)
        local hc = C.db.cdm.look.healthColor
        if hc and hc ~= "default" then local c = C.CDM.ColorOf(hc, { 0.2, 0.85, 0.3 }); health:SetStatusBarColor(c[1], c[2], c[3])
        elseif d.classColorHealth then health:SetStatusBarColor(ClassColor())
        else local c = d.healthColor; health:SetStatusBarColor(c[1], c[2], c[3]) end
        health.text:SetText(FormatValue(cur, max, d.healthText))
    end
    if power:IsShown() then
        local cur, max = UnitPower("player", pt) or 0, UnitPowerMax("player", pt) or 0
        power:SetValue(max > 0 and cur / max or 0)
        local c = POWER_COLORS[pt] or POWER_COLORS[0]
        local pc = C.db.cdm.look.powerColor
        if pc and pc ~= "default" then c = C.CDM.ColorOf(pc, c) end
        power:SetStatusBarColor(c[1], c[2], c[3])
        power.text:SetText(FormatValue(cur, max, d.powerText))
    end
    if altMana:IsShown() then
        local cur, max = UnitPower("player", 0) or 0, UnitPowerMax("player", 0) or 0
        altMana:SetValue(max > 0 and cur / max or 0)
        altMana:SetStatusBarColor(POWER_COLORS[0][1], POWER_COLORS[0][2], POWER_COLORS[0][3])
        altMana.text:SetText("")
    end

    if R.kind == "combo" then
        local cp = C.ClassPower.Combo()
        if previewing and cp == 0 then cp = 3 end
        for i = 1, R.segCount do
            local s = segments[i]
            s:SetValue(i <= cp and 1 or 0)
            local r, g = 1, 0.85 - (i - 1) * 0.15
            s:SetStatusBarColor(r, g, 0.1)
            s.text:SetText("")
        end
    elseif R.kind == "runes" then
        local now = GetTime()
        for i = 1, 6 do
            local s = segments[i]
            local rune, c = C.ClassPower.Rune(i, RUNE_ORDER, RUNE_COLORS)
            local start, duration, ready = GetRuneCooldown(rune)
            if ready or not start or not duration or duration <= 0 then
                s:SetValue(1); s:SetStatusBarColor(c[1], c[2], c[3]); s.text:SetText("")
            else
                local rem = start + duration - now
                s:SetValue(1 - rem / duration)
                s:SetStatusBarColor(c[1] * 0.5, c[2] * 0.5, c[3] * 0.5)
                s.text:SetText(d.classText and math.ceil(rem) or "")
            end
        end
    elseif R.kind == "totems" then
        local now = GetTime()
        for i = 1, 4 do
            local s = segments[i]
            local have, _, start, duration = GetTotemInfo(i)
            local c = TOTEM_COLORS[i]
            s:SetStatusBarColor(c[1], c[2], c[3])
            if have and duration and duration > 0 then
                local rem = start + duration - now
                s:SetValue(math.max(0, rem / duration))
                s.text:SetText(d.classText and (rem >= 60 and string.format("%dm", math.ceil(rem / 60)) or math.ceil(rem)) or "")
            else
                s:SetValue(previewing and 0.6 or 0)
                s.text:SetText("")
            end
        end
    elseif R.kind then
        for i = 1, R.segCount do
            local v, r, g, b, text = C.ClassPower.Segment(R.kind, i, previewing)
            segments[i]:SetValue(v); segments[i]:SetStatusBarColor(r, g, b)
            segments[i].text:SetText(d.classText and text or "")
        end
    end
end

-- El gestor de CD coloca la barra dentro de su bloque (parent = nil la devuelve a su sitio). Devuelve el alto.
function R:Attach(parent, y, width)
    if not anchor then return 0 end
    if not parent then
        if R.attachedTo then
            R.attachedTo = nil
            anchor:SetParent(C:Holder("resource"))
            R:ApplySettings()
        end
        return 0
    end
    local relayout = R.attachedTo ~= parent or R.attachedWidth ~= width
    R.attachedTo, R.attachedWidth = parent, width
    anchor:SetParent(parent)
    anchor:ClearAllPoints()
    anchor:SetPoint("TOP", parent, "TOP", 0, -y)
    if relayout then R:ApplySettings(); anchor:ClearAllPoints(); anchor:SetPoint("TOP", parent, "TOP", 0, -y) end
    if not db().enabled then return 0 end
    return anchor:GetHeight()
end

function R:SetUnlocked(state)
    if not anchor then return end
    -- dentro del bloque del gestor de CD se mueve con el bloque
    anchor:EnableMouse(state and not R.attachedTo)
    if state and not R.attachedTo then anchor.label:Show() else anchor.label:Hide() end
    R:Update()
end

function R:ResetPosition()
    db().point = { unpack(C.defaults.resource.point) }
    R:ApplySettings()
end

function R:Init()
    local _, cls = UnitClass("player")
    playerClass = cls
    anchor = CreateFrame("Frame", "CentinelaResourceBar", C:Holder("resource"))
    anchor:SetFrameStrata("MEDIUM")
    anchor:SetMovable(true); anchor:SetClampedToScreen(true)
    anchor:RegisterForDrag("LeftButton")
    anchor:SetScript("OnDragStart", function(self) self:StartMoving() end)
    anchor:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); C:SavePoint(self, db().point) end)
    anchor.bg = anchor:CreateTexture(nil, "BACKGROUND")
    anchor.bg:SetPoint("TOPLEFT", -4, 4); anchor.bg:SetPoint("BOTTOMRIGHT", 4, -4)
    C.SetColor(anchor.bg, 0.1, 0.6, 1, 0.25); anchor.bg:Hide()
    anchor.label = anchor:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    anchor.label:SetPoint("BOTTOM", anchor, "TOP", 0, 6)
    anchor.label:SetText(L.ANCHOR_RESOURCE); anchor.label:Hide()
    health, power, altMana = NewBar(anchor), NewBar(anchor), NewBar(anchor)
    for i = 1, 6 do segments[i] = NewBar(anchor) end
    R:ApplySettings()
    local acc = 0
    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(_, el)
        acc = acc + el
        if acc < 0.08 then return end
        acc = 0
        R:Update()
    end)
    C:RegisterEvent("PLAYER_LOGIN", function()
        local _, c = UnitClass("player")
        playerClass = c
        R:ApplySettings()
    end)
    C.Media:OnChanged(function() R:ApplySettings() end)
end

--[[
    Centinela Boss Mods - barra central del encuentro (arriba, en el centro)
      Todas las barras de recurso de un jefe salen aquí, en el mismo sitio: corporalidad de Halion, barrera de maná
      de Lady Susurramuerte, poder de sangre de Libramorte, vida de Valithria y el contador de dentro de la espada.
      La registra C.EncounterBarPanel (Modules\Compat.lua). Si hay varias a la vez, se apilan hacia abajo.

      def = { title =, active = fn(), defaults = {...}, ticks = fn(d) -> { 0..1 }, update = fn(s, d, ahora) }
      s   = { value, max, center, valueText, color, leftIcon, rightIcon, leftGlow, rightGlow, leftText, rightText,
              sub = 0..1 (barra fina de abajo), subWarn, big = "número grande debajo", bigWarn }
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local T = { list = {}, rows = {} }
BM.Central = T
local WIDTH, HEIGHT, GAP = 340, 26, 16
local WHITE = "Interface\\Buttons\\WHITE8X8"

local function db() return BM.db.central end
function T:Enabled() return BM.db ~= nil and db().enabled end

local driver = CreateFrame("Frame")
driver:Hide()

local function Mix(a, b, t) return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t end

-------------------------------------------------------------------------------
-- Marco
-------------------------------------------------------------------------------
local function NewIcon(r, point, rel, x)
    local size = HEIGHT + 8
    local f = CreateFrame("Frame", nil, r)
    f:SetWidth(size); f:SetHeight(size)
    f:SetPoint(point, r, rel, x, 0)
    BM:Backdrop(f, 0.9)
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetPoint("TOPLEFT", 1, -1); f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f.glow = f:CreateTexture(nil, "OVERLAY")
    f.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    f.glow:SetBlendMode("ADD")
    f.glow:SetPoint("CENTER"); f.glow:SetWidth(size * 1.9); f.glow:SetHeight(size * 1.9)
    f.glow:SetVertexColor(1, 0.25, 0.15)
    f.text = f:CreateFontString(nil, "OVERLAY")
    BM:SetFont(f.text, 12, "OUTLINE")
    f.text:SetPoint("TOP", f, "BOTTOM", 0, -2)
    f.text:SetTextColor(1, 0.3, 0.2)
    return f
end

local function Row(i)
    local r = T.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, T.frame)
    r:SetWidth(WIDTH); r:SetHeight(HEIGHT)
    BM:Backdrop(r, 0.85)
    r.bar = CreateFrame("StatusBar", nil, r)
    r.bar:SetPoint("TOPLEFT", 1, -1); r.bar:SetPoint("BOTTOMRIGHT", -1, 1)
    r.bar:SetStatusBarTexture(BM:BarTexture())
    r.bar:SetMinMaxValues(0, 1)
    r.bg = r.bar:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(); r.bg:SetTexture(WHITE)
    r.ticks = {}
    r.center = r.bar:CreateFontString(nil, "OVERLAY")
    BM:SetFont(r.center, 14, "OUTLINE")
    r.center:SetPoint("CENTER")
    r.value = r.bar:CreateFontString(nil, "OVERLAY")
    BM:SetFont(r.value, 14, "OUTLINE")
    r.value:SetPoint("RIGHT", -6, 0)
    r.sub = CreateFrame("StatusBar", nil, r)
    r.sub:SetPoint("TOPLEFT", r, "BOTTOMLEFT", 0, -2); r.sub:SetPoint("TOPRIGHT", r, "BOTTOMRIGHT", 0, -2)
    r.sub:SetHeight(5)
    r.sub:SetStatusBarTexture(WHITE)
    r.sub:SetMinMaxValues(0, 1)
    local sbg = r.sub:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints(); sbg:SetTexture(WHITE); sbg:SetVertexColor(0, 0, 0, 0.7)
    r.left = NewIcon(r, "RIGHT", "LEFT", -4)
    r.right = NewIcon(r, "LEFT", "RIGHT", 4)
    r.big = r:CreateFontString(nil, "OVERLAY")
    BM:SetFont(r.big, 34, "OUTLINE")
    r.big:SetPoint("TOP", r, "BOTTOM", 0, -2)
    r:Hide()
    T.rows[i] = r
    return r
end

local function PaintIcon(f, icon, glow, text)
    if type(icon) == "number" then icon = C.SpellIcon(icon) end
    if not icon then f:Hide() return end
    f.tex:SetTexture(icon)
    if glow then f.glow:Show() else f.glow:Hide() end
    f.text:SetText(text or "")
    f:Show()
end

local function PaintTicks(r, ticks)
    for i = 1, math.max(#ticks, #r.ticks) do
        local t = r.ticks[i]
        if not ticks[i] then t:Hide()
        else
            if not t then
                t = r.bar:CreateTexture(nil, "OVERLAY")
                t:SetTexture(WHITE); t:SetVertexColor(0, 0, 0, 0.65); t:SetWidth(1)
                r.ticks[i] = t
            end
            local x = (WIDTH - 2) * ticks[i]
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", r.bar, "TOPLEFT", x, 0); t:SetPoint("BOTTOMLEFT", r.bar, "BOTTOMLEFT", x, 0)
            t:Show()
        end
    end
end

-- Pinta la barra y devuelve el alto que ocupa
local NONE = {}
local function Paint(r, def, s)
    local d = def.defaults or NONE
    local p = math.max(0, math.min(1, s.value / s.max))
    r.bar:SetValue(p)
    if s.color then
        r.bar:SetStatusBarColor(s.color[1], s.color[2], s.color[3])
    elseif d.colorLow and d.colorHigh then
        local mid = d.colorMid or d.colorHigh
        if p < 0.5 then r.bar:SetStatusBarColor(Mix(d.colorLow, mid, p * 2))
        else r.bar:SetStatusBarColor(Mix(mid, d.colorHigh, (p - 0.5) * 2)) end
    else
        r.bar:SetStatusBarColor(0.78, 0.64, 0.35)
    end
    local bg = d.bgColor
    if bg then r.bg:SetVertexColor(bg[1], bg[2], bg[3], 0.6) else r.bg:SetVertexColor(0, 0, 0, 0.4) end
    PaintTicks(r, def.ticks and def.ticks(d) or NONE)
    r.center:SetText(s.center or (def.title and def.title()) or "")
    r.value:SetText(s.valueText or string.format("%.0f%%", p * 100))
    PaintIcon(r.left, s.leftIcon, s.leftGlow, s.leftText)
    PaintIcon(r.right, s.rightIcon, s.rightGlow, s.rightText)
    local h = HEIGHT + GAP
    if s.sub then
        r.sub:SetValue(s.sub)
        if s.subWarn then r.sub:SetStatusBarColor(1, 0.3, 0.2) else r.sub:SetStatusBarColor(0.75, 0.75, 0.75) end
        r.sub:Show()
    else r.sub:Hide() end
    if s.big then
        r.big:SetText(s.big)
        if s.bigWarn then r.big:SetTextColor(1, 0.25, 0.15) else r.big:SetTextColor(1, 0.9, 0.55) end
        r.big:Show()
        h = h + 30
    else r.big:Hide() end
    return h
end

-------------------------------------------------------------------------------
-- Ciclo: solo durante el combate de un jefe que tenga barra
-------------------------------------------------------------------------------
local state = {}
local function Show(n, y, def, s)
    local r = Row(n)
    local h = Paint(r, def, s)
    r:ClearAllPoints()
    r:SetPoint("TOP", T.frame, "TOP", 0, -y)
    r:Show()
    return y + h
end

local function Tick()
    local n, y, now, alive = 0, 0, GetTime(), false
    if T.sample then
        alive = true
        for _, e in ipairs(T.sample) do n = n + 1; y = Show(n, y, e.def, e.s) end
    elseif BM.db.enabled and T:Enabled() then
        for _, e in ipairs(T.list) do
            if e.mod.inCombat then
                alive = true
                wipe(state)
                if (not e.def.active or e.def.active(now)) and e.def.update(state, e.def.defaults or NONE, now) ~= false
                    and state.value and state.max and state.max > 0 then
                    n = n + 1
                    y = Show(n, y, e.def, state)
                end
            end
        end
    end
    for i = n + 1, #T.rows do T.rows[i]:Hide() end
    if n > 0 then T.frame:Show() else T.frame:Hide() end
    if not alive then driver:Hide() end
end

local acc = 0
driver:SetScript("OnUpdate", function(_, el)
    acc = acc + el
    if acc < 0.1 then return end
    acc = 0
    local ok, err = pcall(Tick)
    if not ok then driver:Hide(); geterrorhandler()(err) end
end)

function T:Register(mod, def) T.list[#T.list + 1] = { mod = mod, def = def } end

-------------------------------------------------------------------------------
-- Ejemplo (botón de prueba y modo edición): corporalidad y contador de la espada
-------------------------------------------------------------------------------
local function Sample()
    return {
        { def = { defaults = { bgColor = { 0.35, 0.22, 0.55 } }, ticks = function() return { 0.5 } end },
          s = { value = 6, max = 10, center = L.EB_corporeality, valueText = "60%", color = { 1, 0.55, 0.25 }, sub = 0.6,
                leftIcon = "Interface\\Icons\\Spell_Fire_Incinerate", rightIcon = "Interface\\Icons\\Spell_Shadow_Twilight",
                leftGlow = true, leftText = L.CORP_STOP } },
        { def = { defaults = {} },
          s = { value = 24, max = 40, center = L.LK_FM_OUT, valueText = "", color = { 0.35, 0.7, 1 }, big = "24", leftIcon = 72350 } },
    }
end
function T:SetSample(on)
    if not T.frame then return end
    T.sample = on and Sample() or nil
    driver:Show()
end
function T:Test()
    T:SetSample(true)
    BM:UnscheduleOwner(T)
    BM:Schedule(10, function() if not BM.unlocked then T:SetSample(false) end end, T)
end

function T:Init()
    if T.frame then return end
    local holder = BM:Holder("bossmods")
    T.anchor = CreateFrame("Frame", "CentinelaBMCentral", holder)
    T.anchor:SetWidth(WIDTH); T.anchor:SetHeight(HEIGHT + GAP)
    BM:Movable(T.anchor, L.CENTRAL_TITLE, "central", { "TOP", "TOP", 0, -110 })
    T.frame = CreateFrame("Frame", nil, holder)
    T.frame:SetFrameStrata("MEDIUM")
    T.frame:SetWidth(WIDTH); T.frame:SetHeight(HEIGHT)
    T.frame:SetPoint("TOP", T.anchor, "TOP", 0, 0)
    T.frame:Hide()
    C:Listen("CENTINELA_ENCOUNTER_START", function() driver:Show() end, T)
    C:Listen("CENTINELA_EDITMODE", function(active) T:SetSample(active and T:Enabled()) end, T)
    BM:OnApply(function() T.frame:SetScale(db().scale); driver:Show() end)
end

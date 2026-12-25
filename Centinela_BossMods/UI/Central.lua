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

local H, cur = {}, nil          -- cabecera del encuentro (al final)
BM.Encounter = H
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
    C:Listen("CENTINELA_EDITMODE", function(active) T:SetSample(active and T:Enabled()); if active then H:Test() elseif cur and cur.test then H:Stop() end end, T)
    BM:OnApply(function() T.frame:SetScale(db().scale); driver:Show() end)
    BM.Encounter:Init()
end

-------------------------------------------------------------------------------
-- (6.6) Cabecera del encuentro: retrato, vida con estela y marcas de fase y de tu mejor intento, fase, tiempo, intento,
-- muertes y cuanto le queda a este ritmo (en rojo si no llegas al enfurecimiento). Y los avisos grandes.
-------------------------------------------------------------------------------
local HW, HH = 380, 58
-- cur = { mod, hp (vista), trail, real, low, phase, rec, samples }
local function edb() return BM.db.encounter end
local function Pct(v) return v < 10 and string.format("%.1f", v) or string.format("%d", v + 0.5) end
local function Font(fs, size, r, g, b) BM:SetFont(fs, size, "OUTLINE"); fs:SetTextColor(r or 1, g or 1, b or 1) end

function H:Build()
    local holder = BM:Holder("bossmods")
    H.anchor = CreateFrame("Frame", "CentinelaBMEncounter", holder)
    H.anchor:SetWidth(HW); H.anchor:SetHeight(HH)
    BM:Movable(H.anchor, L.ENC_TITLE, "encounter", { "TOP", "TOP", 0, -38 })
    local f = CreateFrame("Frame", nil, holder)
    H.frame = f
    f:SetWidth(HW); f:SetHeight(HH); f:SetFrameStrata("MEDIUM")
    f:SetPoint("TOP", H.anchor, "TOP", 0, 0)
    f.shade = f:CreateTexture(nil, "BACKGROUND")
    f.shade:SetTexture(BM.MEDIA .. "glow"); f.shade:SetVertexColor(0, 0, 0, 0.75)
    f.shade:SetPoint("TOPLEFT", -40, 26); f.shade:SetPoint("BOTTOMRIGHT", 40, -26)
    -- retrato
    f.pic = CreateFrame("Frame", nil, f); f.pic:SetWidth(52); f.pic:SetHeight(52); f.pic:SetPoint("LEFT", 0, 0)
    f.picGlow = f.pic:CreateTexture(nil, "BACKGROUND"); f.picGlow:SetTexture(BM.MEDIA .. "glow"); f.picGlow:SetBlendMode("ADD")
    f.picGlow:SetPoint("CENTER"); f.picGlow:SetWidth(100); f.picGlow:SetHeight(100)
    f.face = f.pic:CreateTexture(nil, "ARTWORK"); f.face:SetPoint("CENTER"); f.face:SetWidth(44); f.face:SetHeight(44)
    f.ring = f.pic:CreateTexture(nil, "OVERLAY"); f.ring:SetTexture(BM.MEDIA .. "forever_ring"); f.ring:SetPoint("CENTER"); f.ring:SetWidth(60); f.ring:SetHeight(60)
    -- nombre, fase y tiempo
    f.name = f:CreateFontString(nil, "OVERLAY"); Font(f.name, 14, 1, 0.92, 0.75); f.name:SetPoint("TOPLEFT", 60, -2); f.name:SetHeight(16); f.name:SetJustifyH("LEFT")
    f.time = f:CreateFontString(nil, "OVERLAY"); Font(f.time, 15); f.time:SetPoint("TOPRIGHT", 0, -1)
    f.phase = f:CreateFontString(nil, "OVERLAY"); Font(f.phase, 12, 0.35, 1, 0.6); f.phase:SetPoint("RIGHT", f.time, "LEFT", -10, 0)
    f.name:SetPoint("RIGHT", f.phase, "LEFT", -6, 0)
    -- vida
    local b = CreateFrame("Frame", nil, f); f.box = b
    b:SetPoint("TOPLEFT", 58, -20); b:SetPoint("TOPRIGHT", 0, -20); b:SetHeight(20)
    BM:Backdrop(b, 0.9)
    f.trail = CreateFrame("StatusBar", nil, b); f.trail:SetPoint("TOPLEFT", 1, -1); f.trail:SetPoint("BOTTOMRIGHT", -1, 1)
    f.trail:SetStatusBarTexture(WHITE); f.trail:SetStatusBarColor(1, 0.85, 0.6, 0.75); f.trail:SetMinMaxValues(0, 100)
    f.hp = CreateFrame("StatusBar", nil, f.trail); f.hp:SetAllPoints(); f.hp:SetFrameLevel(f.trail:GetFrameLevel() + 1)
    f.hp:SetStatusBarTexture(BM:BarTexture()); f.hp:SetMinMaxValues(0, 100)
    f.spark = f.hp:CreateTexture(nil, "OVERLAY"); f.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark"); f.spark:SetBlendMode("ADD"); f.spark:SetWidth(18); f.spark:SetHeight(42)
    f.pct = f.hp:CreateFontString(nil, "OVERLAY"); Font(f.pct, 14); f.pct:SetPoint("RIGHT", -6, 0)
    f.bestT = f.hp:CreateTexture(nil, "OVERLAY"); f.bestT:SetTexture(WHITE); f.bestT:SetVertexColor(1, 0.82, 0.2, 1); f.bestT:SetWidth(2)
    f.marks = {}
    -- linea de abajo
    f.info = f:CreateFontString(nil, "OVERLAY"); Font(f.info, 11, 0.85, 0.82, 0.75); f.info:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 2, -3)
    f.pace = f:CreateFontString(nil, "OVERLAY"); Font(f.pace, 11, 0.6, 0.9, 1); f.pace:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -2, -3)
    f:Hide()
    -- aviso grande
    H.bannerAnchor = CreateFrame("Frame", "CentinelaBMBanner", holder)
    H.bannerAnchor:SetWidth(520); H.bannerAnchor:SetHeight(70)
    BM:Movable(H.bannerAnchor, L.ENC_ANCHOR_BANNER, "encbanner", { "CENTER", "CENTER", 0, 262 })
    local n = CreateFrame("Frame", nil, holder); H.banner = n
    n:SetWidth(520); n:SetHeight(70); n:SetFrameStrata("HIGH"); n:SetPoint("CENTER", H.bannerAnchor, "CENTER", 0, 0)
    n.bg = n:CreateTexture(nil, "BACKGROUND"); n.bg:SetTexture(BM.MEDIA .. "glow"); n.bg:SetVertexColor(0, 0, 0, 0.8); n.bg:SetPoint("CENTER"); n.bg:SetHeight(120)
    n.lines = {}
    for i = 1, 4 do
        local t = n:CreateTexture(nil, "ARTWORK"); t:SetTexture(WHITE); t:SetHeight(2)
        t:SetPoint(i % 2 == 1 and "RIGHT" or "LEFT", n, "CENTER", 0, i <= 2 and 33 or -33)
        n.lines[i] = t
    end
    n.big = n:CreateFontString(nil, "OVERLAY"); BM:SetFont(n.big, 30, "THICKOUTLINE"); n.big:SetPoint("CENTER", 0, 8)
    n.sub = n:CreateFontString(nil, "OVERLAY"); BM:SetFont(n.sub, 14, "OUTLINE"); n.sub:SetPoint("CENTER", 0, -18); n.sub:SetTextColor(0.95, 0.9, 0.8)
    n:Hide()
    n:SetScript("OnUpdate", function(self)
        local age = GetTime() - self.at
        local open = math.min(1, age / 0.35); open = 1 - (1 - open) ^ 3
        if age > 3.2 then self:Hide(); if H.queue then local q = H.queue; H.queue = nil; H:Banner(q[1], q[2], q[3]) end return end
        self:SetAlpha(age > 2.5 and (3.2 - age) / 0.7 or open)
        for _, t in ipairs(self.lines) do t:SetWidth(math.max(1, 250 * open)) end
        self.bg:SetWidth(math.max(1, 620 * open))
        self:SetScale(edb().scale * (1 + 0.25 * (1 - open)))
    end)
end

-- Aviso grande: dos rayas que se abren y el texto. "last" espera a que acabe el que este puesto
function H:Banner(big, sub, color, last)
    local n = H.banner
    if not n or not BM.db.enabled or not edb().banners then return end
    if last and n:IsShown() then H.queue = { big, sub, color } return end
    local c = color or { 1, 0.82, 0.3 }
    n.big:SetText(big); n.big:SetTextColor(c[1], c[2], c[3]); n.sub:SetText(sub or "")
    for i, t in ipairs(n.lines) do
        if i % 2 == 1 then t:SetGradientAlpha("HORIZONTAL", c[1], c[2], c[3], 0, c[1], c[2], c[3], 1)
        else t:SetGradientAlpha("HORIZONTAL", c[1], c[2], c[3], 1, c[1], c[2], c[3], 0) end
    end
    n.at = GetTime(); n:SetAlpha(0); n:Show()
end

local function RecordOf(mod)
    local key = mod.id .. "|" .. (mod.difficulty and mod.difficulty.key or "n5")
    local r = BM.global.encounter[key]
    if not r then r = { n = 0 }; BM.global.encounter[key] = r end
    return r
end

local function BestText(rec) return rec.best and string.format(L.ENC_BEST, Pct(rec.best)) or L.ENC_FIRST end

function H:Start(mod)
    if cur and cur.mod.inCombat and not cur.test then return end          -- ya hay otro jefe en la cabecera
    local rec = RecordOf(mod)
    if rec.last and time() - rec.last > 8 * 3600 then rec.n = 0 end        -- otro dia: se cuentan los intentos de nuevo
    rec.n, rec.last = rec.n + 1, time()
    cur = { mod = mod, rec = rec, phase = mod.phase or 1, hp = 100, trail = 100, best = rec.best, samples = {}, name = mod:GetName() }
    H.face = nil
    H:Banner(cur.name, string.format(L.ENC_TRY, rec.n) .. "  ·  " .. BestText(rec), { 1, 0.45, 0.25 })
    H.driver:Show()
end

function H:Finish(id, _, victory, duration)
    if not cur or cur.mod.id ~= id then return end
    local rec, low = cur.rec, cur.low
    if victory then
        local s = BM.global.stats[id]; s = s and s[cur.mod.difficulty and cur.mod.difficulty.key or "n5"]
        local record = s and s.kills > 1 and s.best and duration <= s.best
        H:Banner(L.ENC_KILL, cur.name .. "  ·  " .. C.FormatTime(duration) .. (record and ("  ·  |cffffd100" .. L.ENC_RECORD .. "|r") or ""), { 0.4, 1, 0.5 })
        rec.n, rec.best = 0, nil
    else
        local sub = cur.name .. "  ·  " .. C.FormatTime(duration)
        if low and low < 100 and (not cur.best or low < cur.best) then
            rec.best = low
            if cur.best then sub = "|cffffd100" .. L.ENC_NEWBEST .. "|r  ·  " .. C.FormatTime(duration) end
        elseif cur.best then sub = sub .. "  ·  " .. string.format(L.ENC_BEST, Pct(cur.best)) end
        H:Banner(low and string.format(L.ENC_WIPE, Pct(low)) or L.ENC_WIPE0, sub, { 1, 0.3, 0.25 })
    end
    H.queue = nil
end

-- Vida del jefe: la suya, o la media en los consejos (el que falte cuenta como la ultima vez que se vio)
local function ReadHealth(mod)
    local sum, n, unit = 0, 0, nil
    for cid in pairs(mod.cidSet or NONE) do
        local u, hp = mod.healthUnit[cid], mod.health[cid]
        if u and UnitExists(u) and C.GetCID(UnitGUID(u)) == cid and UnitHealthMax(u) > 0 then
            hp = UnitHealth(u) / UnitHealthMax(u) * 100
            unit = unit or u
        end
        if hp then sum, n = sum + hp, n + 1 end
    end
    if n > 0 then return sum / n, unit end
end

-- Segundos que le quedan al ritmo de los ultimos 40 s
local function Pace(now, hp)
    local s = cur.samples
    if #s == 0 or now - s[#s].t >= 1 then s[#s + 1] = { t = now, hp = hp }; if #s > 40 then table.remove(s, 1) end end
    local first = s[1]
    if now - first.t < 12 or first.hp - hp < 1 then return nil end
    return hp / ((first.hp - hp) / (now - first.t))
end

local function Marks(f, mod)
    local w, n = f.hp:GetWidth(), 0
    for _, trig in ipairs(mod.healthTriggers or NONE) do
        if trig.pct > 2 and trig.pct < 98 then
            n = n + 1
            local t = f.marks[n]
            if not t then t = f.hp:CreateTexture(nil, "OVERLAY"); t:SetTexture(WHITE); t:SetVertexColor(1, 1, 1, 0.35); t:SetWidth(1); f.marks[n] = t end
            t:ClearAllPoints(); t:SetPoint("TOP", f.hp, "TOPLEFT", w * trig.pct / 100, 0); t:SetPoint("BOTTOM", f.hp, "BOTTOMLEFT", w * trig.pct / 100, 0); t:Show()
        end
    end
    for i = n + 1, #f.marks do f.marks[i]:Hide() end
    if cur.best and cur.best < 98 then
        f.bestT:ClearAllPoints(); f.bestT:SetPoint("TOP", f.hp, "TOPLEFT", w * cur.best / 100, 3); f.bestT:SetPoint("BOTTOM", f.hp, "BOTTOMLEFT", w * cur.best / 100, -3); f.bestT:Show()
    else f.bestT:Hide() end
end

local slow = 0
local function Update(el)
    local f, mod, now = H.frame, cur.mod, GetTime()
    -- estela y barra se mueven en cada fotograma
    if cur.real then
        cur.hp = cur.hp + (cur.real - cur.hp) * math.min(1, el * 8)
        if cur.trail < cur.hp then cur.trail = cur.hp else cur.trail = cur.trail + (cur.hp - cur.trail) * math.min(1, el * 1.6) end
        f.hp:SetValue(cur.hp); f.trail:SetValue(cur.trail)
        local p = cur.hp / 100
        local r, g, b = Mix({ 1, 0.18, 0.12 }, { 0.95, 0.55, 0.15 }, math.min(1, p * 2.5))
        if p > 0.4 then r, g, b = Mix({ 0.95, 0.55, 0.15 }, { 0.72, 0.16, 0.22 }, (p - 0.4) / 0.6) end
        f.hp:SetStatusBarColor(r, g, b)
        f.spark:ClearAllPoints(); f.spark:SetPoint("CENTER", f.hp, "LEFT", f.hp:GetWidth() * p, 0)
        f.picGlow:SetVertexColor(r, g, b); f.picGlow:SetAlpha(0.45 + 0.3 * math.sin(now * (2 + 4 * (1 - p))))
        f.pct:SetText(Pct(cur.hp) .. "%")
    end
    slow = slow + el
    if slow < 0.15 then return end
    slow = 0
    f:SetScale(edb().scale)
    local hp, unit
    if cur.test then hp = math.max(1, 62 - (now - cur.at) * 1.4) else hp, unit = ReadHealth(mod) end
    if hp then
        cur.real = hp
        if hp > 0 and (not cur.low or hp < cur.low) then cur.low = hp end
        if cur.best and cur.low < cur.best and not cur.beaten and hp > 0 then
            cur.beaten = true
            H:Banner(L.ENC_NEWBEST, cur.name .. "  ·  " .. Pct(hp) .. "%", { 1, 0.82, 0.2 })
        end
    end
    if unit and H.face ~= UnitGUID(unit) then H.face = UnitGUID(unit); SetPortraitTexture(f.face, unit); f.face:SetTexCoord(0, 1, 0, 1)
    elseif not H.face then
        H.face = "?"
        if not (SetPortraitToTexture and pcall(SetPortraitToTexture, f.face, "Interface\\Icons\\Achievement_Boss_LichKing")) then f.face:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull") end
    end
    if hp then f.box:Show() else f.box:Hide() end
    f.name:SetText(cur.name)
    local t = cur.test and 214 + now - cur.at or mod:GetCombatTime()
    f.time:SetText(string.format("%d:%02d", math.floor(t / 60), math.floor(t % 60)))
    local ph = cur.test and 2 or mod.phase or 1
    if ph ~= cur.phase then
        cur.phase = ph
        cur.phased = true
        H:Banner(string.format(L.ENC_PHASE, ph), cur.name .. (hp and ("  ·  " .. Pct(hp) .. "%") or ""), { 0.35, 1, 0.6 })
    end
    f.phase:SetText(cur.phased and string.format(L.ENC_PHASE, ph) or "")
    local info = string.format(L.ENC_TRY, cur.rec.n)
    if cur.best then info = info .. "  ·  |cffffd133" .. string.format(L.ENC_BEST, Pct(cur.best)) .. "|r" end
    local dead = cur.test and 2 or mod.deathCount or 0
    if dead > 0 then info = info .. "  ·  |cffff6655" .. string.format(L.ENC_DEATHS, dead) .. "|r" end
    f.info:SetText(info)
    -- ritmo y enfurecimiento
    local ttk = hp and Pace(now, hp)
    if cur.test then ttk = hp / 1.4 end
    local rage
    if not cur.test then for _, bar in ipairs(BM.Bars:ListOwner(mod)) do if bar.color == "berserk" then rage = bar.endTime - now end end end
    if ttk and ttk < 1800 then
        local late = rage and ttk > rage
        f.pace:SetText((late and "|cffff5544" or "") .. string.format(L.ENC_DIES, C.FormatTime(ttk)) .. (late and "|r" or ""))
    elseif rage and rage < 120 then f.pace:SetText("|cffff8844" .. string.format(L.ENC_BERSERK, C.FormatTime(rage)) .. "|r")
    else f.pace:SetText("") end
    Marks(f, mod)
end

function H:Stop() cur = nil; H.driver:Hide(); H.frame:Hide() end
function H:Test()
    if cur and not cur.test then return end
    local mod = (C.mods and (C.mods.ICC_LichKing or select(2, next(C.mods)))) or { healthTriggers = NONE }
    cur = { test = true, at = GetTime(), mod = mod, rec = { n = 4 }, phase = 1, hp = 70, trail = 70, best = 48, samples = {},
            name = mod.GetName and mod:GetName() or "Centinela" }
    H.face = nil
    H:Banner(cur.name, string.format(L.ENC_TRY, 4) .. "  ·  " .. string.format(L.ENC_BEST, 48), { 1, 0.45, 0.25 })
    H.driver:Show()
end

function H:Init()
    H:Build()
    local d = CreateFrame("Frame"); d:Hide()
    H.driver = d
    d:SetScript("OnUpdate", function(_, el)
        if not cur or (cur.test and GetTime() - cur.at > (BM.unlocked and 3600 or 16)) or (not cur.test and not cur.mod.inCombat) then H:Stop() return end
        if not (BM.db.enabled and edb().enabled) then H.frame:Hide() return end
        H.frame:Show()
        local ok, err = pcall(Update, el)
        if not ok then H:Stop(); geterrorhandler()(err) end
    end)
    C:Listen("CENTINELA_ENCOUNTER_START", function(id)
        for _, mod in ipairs(C.activeMods) do if mod.id == id then H:Start(mod) end end
    end, H)
    C:Listen("CENTINELA_ENCOUNTER_END", function(...) H:Finish(...) end, H)
end

--[[
    Centinela Boss Mods - panel de jefe (sustituye al Rastreador de jefe, las barras de encuentro y el cronometro)
    Aparece pegado a las barras SOLO durante el combate de su jefe. Lleva:
      * cabecera: nombre, tiempo de combate, fase y vida del jefe
      * las lineas de mod:NewPanel(titulo, fn(out, ahora)) y de mod:SetStopwatchInfo
      * los paneles y barras de encuentro de los modulos trasladados de la 5.0 (C.Panels / C.EncounterBars,
        ver la capa de compatibilidad al final)
    Linea: { izq, der, r, g, b, icon =, pct = 0..1, header = bool, barColor = {r,g,b} }  (o una cadena)
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local P = { frames = {}, byMod = {} }
BM.Panels = P
local MAX_LINES = 24

local function db() return BM.db.panel end

-------------------------------------------------------------------------------
-- Marco
-------------------------------------------------------------------------------
local function NewFrame()
    local f = CreateFrame("Frame", nil, BM:Holder("bossmods"))
    f:SetFrameStrata("MEDIUM")
    BM:Backdrop(f, db().bgAlpha)
    f.accent = f:CreateTexture(nil, "ARTWORK")
    f.accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    f.accent:SetVertexColor(BM.COLORS.bronze[1], BM.COLORS.bronze[2], BM.COLORS.bronze[3], 1)
    f.accent:SetPoint("TOPLEFT", 1, -1); f.accent:SetPoint("TOPRIGHT", -1, -1); f.accent:SetHeight(2)
    f.title = f:CreateFontString(nil, "OVERLAY")
    f.title:SetPoint("TOPLEFT", 6, -6)
    f.title:SetJustifyH("LEFT")
    f.clock = f:CreateFontString(nil, "OVERLAY")
    f.clock:SetPoint("TOPRIGHT", -6, -6)
    f.clock:SetJustifyH("RIGHT")
    f.hp = CreateFrame("StatusBar", nil, f)
    f.hp:SetMinMaxValues(0, 100)
    f.hp:SetHeight(3)
    f.hp:SetPoint("TOPLEFT", 6, -21); f.hp:SetPoint("TOPRIGHT", -6, -21)
    f.rows = {}
    for i = 1, MAX_LINES do
        local r = CreateFrame("Frame", nil, f)
        r.bar = r:CreateTexture(nil, "BORDER")
        r.bar:SetTexture("Interface\\Buttons\\WHITE8X8")
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.left = r:CreateFontString(nil, "OVERLAY"); r.left:SetJustifyH("LEFT")
        r.right = r:CreateFontString(nil, "OVERLAY"); r.right:SetJustifyH("RIGHT")
        r.sb = CreateFrame("StatusBar", nil, r)      -- barra de encuentro (poder de sangre, corporalidad...)
        r.sb:SetAllPoints()
        r.sb.text = r.sb:CreateFontString(nil, "OVERLAY")
        r.sb.text:SetPoint("CENTER")
        r.sb.l = r.sb:CreateFontString(nil, "OVERLAY"); r.sb.l:SetPoint("LEFT", 4, 0)
        r.sb.r = r.sb:CreateFontString(nil, "OVERLAY"); r.sb.r:SetPoint("RIGHT", -4, 0)
        r:Hide()
        f.rows[i] = r
    end
    f:Hide()
    return f
end

local function StyleFrame(f)
    local d = db()
    local fs = d.fontSize
    f:SetWidth(d.width)
    BM:SetFont(f.title, fs + 1, "OUTLINE")
    BM:SetFont(f.clock, fs + 1, "OUTLINE")
    f.title:SetTextColor(0.96, 0.82, 0.54)
    f.title:SetPoint("RIGHT", f.clock, "LEFT", -4, 0)
    f.hp:SetStatusBarTexture(BM:BarTexture())
    f.hp:SetStatusBarColor(0.8, 0.15, 0.1)
    for _, r in ipairs(f.rows) do
        r:SetHeight(d.lineHeight)
        r.icon:SetWidth(d.lineHeight - 3); r.icon:SetHeight(d.lineHeight - 3)
        r.icon:ClearAllPoints(); r.icon:SetPoint("LEFT", 0, 0)
        BM:SetFont(r.left, fs, "OUTLINE"); BM:SetFont(r.right, fs, "OUTLINE")
        BM:SetFont(r.sb.text, fs + 1, "OUTLINE"); BM:SetFont(r.sb.l, fs, "OUTLINE"); BM:SetFont(r.sb.r, fs, "OUTLINE")
        r.sb:SetStatusBarTexture(BM:BarTexture())
    end
    f.styled = P.styleVersion
end

-------------------------------------------------------------------------------
-- Colocacion: al lado de las barras (o debajo)
-------------------------------------------------------------------------------
function P:Reanchor()
    local bars = BM.Bars
    if not bars or not bars.anchor then return end
    local side = db().side
    local prev
    local list = C.activeMods
    if P.testMod then
        list = { P.testMod }
        for _, m in ipairs(C.activeMods) do list[#list + 1] = m end
    end
    for _, mod in ipairs(list) do
        local f = P.byMod[mod]
        if f and f:IsShown() then
            f:ClearAllPoints()
            if prev then
                f:SetPoint("TOP", prev, "BOTTOM", 0, -4)
            elseif side == "BELOW" then
                local tail = bars:Tail()
                f:SetPoint("TOPLEFT", tail, "BOTTOMLEFT", 0, -6)
            elseif side == "LEFT" then
                f:SetPoint("TOPRIGHT", bars.anchor, "TOPLEFT", -(BM.db.bars.height + 10), -2)
            else
                f:SetPoint("TOPLEFT", bars.anchor, "TOPRIGHT", 10, -2)
            end
            prev = f
        end
    end
end

-------------------------------------------------------------------------------
-- Contenido
-------------------------------------------------------------------------------
local out = {}
local function PctOf(mod)
    local low
    for _, hp in pairs(mod.health) do if not low or hp < low then low = hp end end
    return low
end

local function Collect(mod, now)
    wipe(out)
    for _, p in ipairs(mod.panels) do
        local before = #out
        if p.title and p.title ~= "" then
            out[#out + 1] = { type(p.title) == "function" and p.title(mod) or p.title, "", header = true }
        end
        local ok, err = pcall(p.fn, out, now)
        if not ok then geterrorhandler()(err) end
        if #out == before + 1 and out[#out].header then out[#out] = nil end   -- titulo sin lineas: fuera
    end
    if mod.stopwatchInfo then
        local info = {}
        local ok, err = pcall(mod.stopwatchInfo, mod, info)
        if not ok then geterrorhandler()(err) end
        for _, s in ipairs(info) do out[#out + 1] = s end
    end
    P:CollectCompat(mod, out, now)
    return out
end

local function Fill(f, mod, now)
    local d = db()
    if f.styled ~= P.styleVersion then StyleFrame(f) end
    local phase = mod.phaseText and (type(mod.phaseText) == "function" and mod.phaseText(mod) or mod.phaseText)
        or ((mod.phase or 1) > 1 and string.format(L.WARN_phase, tostring(mod.phase)) or nil)
    f.title:SetText(mod:GetName() .. (phase and ("  |cff9ad0ff" .. phase .. "|r") or ""))
    local t = mod:GetCombatTime()
    f.clock:SetText(string.format("%d:%02d", math.floor(t / 60), math.floor(t % 60)))
    local hp = PctOf(mod)
    if hp then f.hp:SetValue(hp); f.hp:Show() else f.hp:Hide() end
    local lines = Collect(mod, now)
    local y = -27
    local n = math.min(#lines, d.maxLines, MAX_LINES)
    for i = 1, MAX_LINES do
        local r = f.rows[i]
        local e = i <= n and lines[i]
        if not e then r:Hide()
        else
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", f, "TOPLEFT", 6, y); r:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, y)
            if type(e) ~= "table" then e = { tostring(e), "" } end
            if e.encbar then
                local s = e.encbar
                r:SetHeight(d.lineHeight + 6)
                r.left:Hide(); r.right:Hide(); r.icon:Hide(); r.bar:Hide()
                local c = s.color or { 0.8, 0.1, 0.1 }
                r.sb:SetMinMaxValues(0, s.max or 100); r.sb:SetValue(s.value or 0)
                r.sb:SetStatusBarColor(c[1], c[2], c[3])
                r.sb.text:SetText(s.center or ""); r.sb.l:SetText(s.left or s.leftText or ""); r.sb.r:SetText(s.right or s.rightText or "")
                r.sb:Show()
                y = y - (d.lineHeight + 8)
            else
                r:SetHeight(d.lineHeight)
                r.sb:Hide(); r.left:Show(); r.right:Show()
                local x = 0
                if e.icon then
                    local icon = e.icon
                    if type(icon) == "number" then icon = C.SpellIcon(icon) end
                    r.icon:SetTexture(icon); r.icon:Show(); x = d.lineHeight
                else r.icon:Hide() end
                r.left:ClearAllPoints(); r.left:SetPoint("LEFT", x, 0); r.left:SetPoint("RIGHT", r.right, "LEFT", -4, 0)
                r.right:ClearAllPoints(); r.right:SetPoint("RIGHT", 0, 0)
                r.left:SetText(e[1] or ""); r.right:SetText(e[2] or "")
                if e.header then r.left:SetTextColor(0.4, 0.8, 1)
                else r.left:SetTextColor(e[3] or 1, e[4] or 1, e[5] or 1) end
                if e.pct and e.pct > 0 then
                    local bc = e.barColor or { 0.78, 0.64, 0.35 }
                    r.bar:ClearAllPoints(); r.bar:SetPoint("TOPLEFT", x, 0); r.bar:SetPoint("BOTTOMLEFT", x, 0)
                    r.bar:SetWidth(math.max(1, (d.width - 12 - x) * math.min(1, e.pct)))
                    r.bar:SetVertexColor(bc[1], bc[2], bc[3], 0.35); r.bar:Show()
                else r.bar:Hide() end
                y = y - d.lineHeight
            end
            r:Show()
        end
    end
    f:SetHeight(-y + 6)
end

-------------------------------------------------------------------------------
-- Ciclo
-------------------------------------------------------------------------------
local driver = CreateFrame("Frame")
driver:Hide()
local acc = 0
driver:SetScript("OnUpdate", function(self, el)
    acc = acc + el
    if acc < 0.2 then return end
    acc = 0
    local now = GetTime()
    local any = false
    for mod, f in pairs(P.byMod) do
        if mod.inCombat then
            any = true
            local ok, err = pcall(Fill, f, mod, now)
            if not ok then geterrorhandler()(err) end
            if not f:IsShown() then f:Show(); P:Reanchor() end
        end
    end
    if not any then self:Hide() end
end)

local function HasContent(mod)
    if mod.wantsPanel then return true end
    for _, e in ipairs(P.compat) do
        if e.boss == mod.id then return true end
    end
    return false
end

function P:OnStart(mod)
    if not db().enabled or not HasContent(mod) then return end
    local f = P.byMod[mod] or table.remove(P.frames) or NewFrame()
    P.byMod[mod] = f
    f:Hide()
    driver:Show()
end
function P:OnEnd(mod)
    local f = P.byMod[mod]
    if not f then return end
    P.byMod[mod] = nil
    f:Hide()
    P.frames[#P.frames + 1] = f
    P:Reanchor()
end
function P:ApplySettings()
    P.styleVersion = (P.styleVersion or 0) + 1
    for _, f in pairs(P.byMod) do BM:Backdrop(f, db().bgAlpha) end
    P:Reanchor()
end
BM:OnApply(function() P:ApplySettings() end)

-- Vista de ejemplo (modo prueba)
function P:Test()
    local mod = { id = "test", inCombat = true, health = { 62 }, panels = {}, phase = 2, combatStart = GetTime() - 95,
                  GetName = function() return L.TEST_BOSS or "Jefe" end, GetCombatTime = function(m) return GetTime() - m.combatStart end }
    mod.panels[1] = { title = L.PANEL_SAMPLE or "", fn = function(o)
        o[#o + 1] = { "Jaina", "64%", 0.41, 0.8, 0.94, icon = 69065, pct = 0.64 }
        o[#o + 1] = { "Thrall", "91%", 0, 0.44, 0.87, icon = 69065, pct = 0.91 }
    end }
    -- el jefe de ejemplo NO entra en C.activeMods (el bucle de combate lo trataria como un encuentro real)
    if P.testMod then P:OnEnd(P.testMod) end
    P.testMod = mod
    local f = table.remove(P.frames) or NewFrame()
    P.byMod[mod] = f
    driver:Show()
    BM:Schedule(10, function()
        if P.testMod == mod then P.testMod = nil end
        P:OnEnd(mod)
    end, P)
end

-------------------------------------------------------------------------------
-- Compatibilidad con los modulos de la 5.0 (C.Panels, C.EncounterBars, C.TimerTrackers)
-- Lo de cada jefe acaba en SU panel de jefe; sus ajustes van a BM.db.panels / encbars / timers.
-------------------------------------------------------------------------------
P.compat = {}
local function OwnerOf(def) return def.boss or C.lastModId end

local CP = { list = {}, byKey = {} }
C.Panels = C.Panels or CP
BM.CompatPanels = CP
function CP:Register(def)
    if CP.byKey[def.key] then return CP.byKey[def.key] end
    local e = { key = def.key, def = def, boss = OwnerOf(def), kind = "panel" }
    def.boss = e.boss
    e.d = function() return BM.db.panels[def.key] end
    CP.list[#CP.list + 1] = e
    CP.byKey[def.key] = e
    P.compat[#P.compat + 1] = e
    local defaults = BM.Fill({ enabled = true }, def.defaults or {})
    BM:SubDefaults("panels", def.key, defaults)
    local mod = e.boss and C.mods[e.boss]
    if mod then mod.wantsPanel = true end
    return e
end
function CP:Get(key) return CP.byKey[key] end
function CP:IsEnabled(key)
    local d = BM.db and BM.db.panels[key]
    return (d and d.enabled ~= false and BM.db.enabled and db().enabled) and true or false
end
function CP.ClassColor(nameOrUnit) return BM.HeadMarks.ClassRGB(nameOrUnit) end
function CP.ClassColorOf(class)
    local c = class and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end
function CP.PctColor(p, low, mid)
    if p < (low or 30) then return "|cffff4444" elseif p < (mid or 60) then return "|cffffcc33" end
    return "|cff55ff55"
end
function CP.Time(sec)
    sec = math.max(0, sec or 0)
    if sec >= 60 then return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60)) end
    return string.format("%d s", math.floor(sec + 0.5))
end
function CP:ApplySettings() end
function CP:Wake() driver:Show() end

local EB = { list = {}, byKey = {} }
C.EncounterBars = C.EncounterBars or EB
BM.CompatEncBars = EB
function EB:Register(def)
    if EB.byKey[def.key] then return EB.byKey[def.key] end
    local e = { key = def.key, def = def, boss = OwnerOf(def), kind = "encbar", state = {} }
    def.boss = e.boss
    e.d = function() return BM.db.encbars[def.key] end
    EB.list[#EB.list + 1] = e
    EB.byKey[def.key] = e
    P.compat[#P.compat + 1] = e
    BM:SubDefaults("encbars", def.key, BM.Fill({ enabled = true }, def.defaults or {}))
    local mod = e.boss and C.mods[e.boss]
    if mod then mod.wantsPanel = true end
    return e
end
function EB:Get(key) return EB.byKey[key] end
function EB:Wake() driver:Show() end
function EB:ApplySettings() end

-- Lineas de los paneles y barras trasladados que pertenecen a ese jefe
function P:CollectCompat(mod, lines, now)
    for _, e in ipairs(P.compat) do
        if e.boss == mod.id then
            local d = e.d()
            if d and d.enabled ~= false and (not e.def.active or e.def.active()) then
                if e.kind == "panel" then
                    local before = #lines
                    local title = e.def.title and e.def.title()
                    if title then lines[#lines + 1] = { title, "", header = true } end
                    local ok, err = pcall(e.def.update, lines, d, now)
                    if not ok then geterrorhandler()(err) end
                    if title and #lines == before + 1 then lines[#lines] = nil end
                else
                    wipe(e.state)
                    local ok, res = pcall(e.def.update, e.state, d, now)
                    if ok and res ~= false and e.state.max then lines[#lines + 1] = { encbar = e.state } end
                    if not ok then geterrorhandler()(res) end
                end
            end
        end
    end
end

-- Rastreadores de temporizador de la 5.0 (Segador de almas...): ahora son barras normales con su prefijo
local TT = { list = {}, byKey = {} }
C.TimerTrackers = C.TimerTrackers or TT
BM.CompatTimers = TT
function TT:Register(def)
    if TT.byKey[def.key] then return TT.byKey[def.key] end
    local t = { key = def.key, def = def, boss = OwnerOf(def) }
    def.boss = t.boss
    t.d = function() return BM.db.timers[def.key] end
    TT.list[#TT.list + 1] = t
    TT.byKey[def.key] = t
    BM:SubDefaults("timers", def.key, BM.Fill({ enabled = true }, def.defaults or {}))
    return t
end
function TT:Get(key) return TT.byKey[key] end
function TT:IsEnabled(key)
    local d = BM.db and BM.db.timers[key]
    return (d and d.enabled ~= false and BM.db.enabled) and true or false
end
function TT:Start(key, id, text, duration, icon, colorKey, owner)
    if not TT:IsEnabled(key) then return end
    return BM.Bars:Start("tt:" .. key .. ":" .. tostring(id), text, duration, icon, colorKey, owner)
end
function TT:Stop(key, id) BM.Bars:Stop("tt:" .. key .. ":" .. tostring(id)) end
function TT:StopAll(key) BM.Bars:StopPrefix("tt:" .. key .. ":") end
function TT:StopOwner(owner) BM.Bars:StopOwner(owner) end
function TT:GetRemaining(key, id) return BM.Bars:GetRemaining("tt:" .. key .. ":" .. tostring(id)) end
function TT:ApplySettings() end
function TT:Test(key)
    local t = TT.byKey[key]
    if t and t.def.sample then pcall(t.def.sample, TT) end
end

-- Lo que la 5.0 llamaba RaidWatch: ¿es sanador?
if C.RaidWatch == nil then
    C.RaidWatch = {
        healers = {},
        IsHealer = function(self, name, unit)
            if name and self.healers[name] then return true end
            if name == UnitName("player") or unit == "player" then return BM:PlayerRole() == "healer" end
            return false
        end,
    }
end

--[[
    Centinela Suite - Golpes y tiempo global (3.8)
    Barras de golpe automatico (mano principal, secundaria y a distancia) y barra del tiempo global de
    reutilizacion (GCD), cada una movible en /cen editar.
      * golpes: se reinician con cada golpe blanco (acierte o falle) y con las habilidades "al siguiente golpe"
        (Golpe heroico, Rajar, Magullar, Golpe de raptor, Golpe de runa); con dos armas se distingue la mano por
        el tiempo transcurrido; el disparo automatico reinicia la de distancia
      * GCD: un hechizo de referencia de la clase sin reutilizacion propia; si su enfriamiento es <= 1,5 s es el global
    Ideas de EllesmereUI (SwingBars) y la interfaz Forever (golpes, tiempo global); codigo propio.
]]
local C = Centinela_UI.Piezas
local L = C.L
local CreateFrame = C.API.CreateFrame
local S = C.Skin

local W = { ready = false, bars = {} }
C.Swing = W

local function db() return C.db.swing end
local function active() return db().enabled and C.db.enabled end
local WHITE = "Interface\\Buttons\\WHITE8X8"
local playerGUID

-- Habilidades "al siguiente golpe": reinician la mano principal como un golpe blanco
local NEXT_SWING_IDS = { 78, 845, 6807, 2973, 56815 }
local nextSwing = {}
-- Hechizo de referencia para el GCD (sin enfriamiento propio)
local GCD_REF = { WARRIOR = 6673, PALADIN = 635, HUNTER = 1978, ROGUE = 1752, PRIEST = 585, DEATHKNIGHT = 45902,
                  SHAMAN = 403, MAGE = 133, WARLOCK = 686, DRUID = 5176, MONK = 100780, DEMONHUNTER = 162243, EVOKER = 361469 }
local gcdSpell

-------------------------------------------------------------------------------
-- Barras
-------------------------------------------------------------------------------
local function NewBar(key, name)
    local f = CreateFrame("Frame", name, C:Holder("swing"))
    f:SetMovable(true); f:SetClampedToScreen(true)
    f.key = key
    f.bar = CreateFrame("StatusBar", nil, f)
    f.bar:SetAllPoints()
    f.bar:SetMinMaxValues(0, 1)
    f.border = C.CreateBorder(f, "BACKGROUND", 1)
    f.spark = f.bar:CreateTexture(nil, "OVERLAY")
    f.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
    f.spark:SetBlendMode("ADD"); f.spark:SetWidth(12)
    f.label = f.bar:CreateFontString(nil, "OVERLAY")
    f.label:SetPoint("LEFT", 4, 0)
    f.time = f.bar:CreateFontString(nil, "OVERLAY")
    f.time:SetPoint("RIGHT", -4, 0)
    f.start, f.dur = 0, 0
    f:Hide()
    f:SetScript("OnUpdate", function(self)
        local d = db()
        if self.dur <= 0 then return end
        local p = (GetTime() - self.start) / self.dur
        if p >= 1 then
            if self.key == "gcd" or not (d.keepIdle and UnitAffectingCombat("player")) then
                if not W.unlocked then self:Hide() end
                return
            end
            p = 1
        end
        self.bar:SetValue(p)
        self.spark:SetPoint("CENTER", self.bar, "LEFT", self.bar:GetWidth() * p, 0)
        if self.key ~= "gcd" and d.showTime then self.time:SetText(string.format("%.1f", math.max(0, self.dur - (GetTime() - self.start)))) end
    end)
    W.bars[key] = f
    return f
end

local function Start(key, dur)
    local f = W.bars[key]
    if not f or not active() or not dur or dur <= 0 then return end
    local d = db()
    if key ~= "gcd" and not d[key] then return end
    if key == "gcd" and not d.gcd then return end
    f.start, f.dur = GetTime(), dur
    f:Show()
end

-------------------------------------------------------------------------------
-- Golpes
-------------------------------------------------------------------------------
local function MHSpeed() local mh = UnitAttackSpeed("player"); return mh end
local function OHSpeed() local _, oh = UnitAttackSpeed("player"); return oh end

local function MeleeSwing(isOffHand)
    local oh = OHSpeed()
    if oh and oh > 0 and isOffHand == nil then
        -- sin la marca del cliente: se asigna a la mano cuyo tiempo esta mas cerca de cumplirse
        local m, o = W.bars.mh, W.bars.oh
        local mLeft = m.dur - (GetTime() - m.start)
        local oLeft = o.dur - (GetTime() - o.start)
        isOffHand = math.abs(oLeft) < math.abs(mLeft)
    end
    if isOffHand then Start("oh", oh) else Start("mh", MHSpeed()) end
end

local function OnCombatLog(_, _, sub, ...)
    -- 3.3.5: (timestamp, subevento, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, ...)
    local srcGUID = select(1, ...)
    if srcGUID ~= playerGUID then return end
    if sub == "SWING_DAMAGE" then
        -- el 10.º argumento extra (isOffHand) solo existe en clientes modernos
        local isOff = select(16, ...)
        MeleeSwing(type(isOff) == "boolean" and isOff or nil)
    elseif sub == "SWING_MISSED" then
        local isOff = select(9, ...)
        MeleeSwing(type(isOff) == "boolean" and isOff or nil)
    elseif sub == "SPELL_DAMAGE" or sub == "SPELL_MISSED" then
        local spellName = select(8, ...)
        if spellName and nextSwing[spellName] then Start("mh", MHSpeed()) end
    end
end

local function OnSpellSucceeded(_, unit, a, b, _, d)
    if unit ~= "player" then return end
    -- 3.3.5: (unidad, nombre, rango, linea, id); modernos: (unidad, castGUID, id)
    local spellName, spellId = a, d
    if type(a) == "string" and a:find("^Cast%-") then spellName, spellId = GetSpellInfo(b), b end
    -- Disparo automatico (75) y Lanzar (2764 / 3018 segun cliente)
    if spellId == 75 or spellId == 3018 or spellId == 2764 or spellName == W.autoShot then
        local speed = UnitRangedDamage("player")
        Start("ranged", speed)
    end
    W:CheckGCD()
end

-------------------------------------------------------------------------------
-- Tiempo global
-------------------------------------------------------------------------------
function W:CheckGCD()
    if not gcdSpell or not active() or not db().gcd then return end
    local start, dur = GetSpellCooldown(gcdSpell)
    if start and dur and start > 0 and dur > 0 and dur <= 1.6 then
        local f = W.bars.gcd
        f.start, f.dur = start, dur
        f:Show()
    end
end

-------------------------------------------------------------------------------
-- Ajustes
-------------------------------------------------------------------------------
local ORDER = { "mh", "oh", "ranged", "gcd" }

function W:Apply()
    if not W.ready then return end
    local d = db()
    local tex = C.Media:Fetch("statusbar", d.texture) or WHITE
    local bg = S.C.bg
    for _, key in ipairs(ORDER) do
        local f = W.bars[key]
        local c = d.colors[key]
        local h = key == "gcd" and d.gcdHeight or d.height
        f:SetWidth(key == "gcd" and d.gcdWidth or d.width); f:SetHeight(h)
        f:SetScale(d.scale)
        f.bar:SetStatusBarTexture(tex)
        f.bar:SetStatusBarColor(c[1], c[2], c[3], 1)
        f.border:SetColors({ bg[1], bg[2], bg[3] }, d.bgAlpha, d.borderColor, 1)
        f.spark:SetHeight(h * 2.2)
        if d.spark then f.spark:Show() else f.spark:Hide() end
        C.Media:Style(f.label, d, d.fontSize); C.Media:Style(f.time, d, d.fontSize)
        f.label:SetText((key ~= "gcd" and d.showLabel) and L["SW_" .. key] or "")
        if key == "gcd" or not d.showTime then f.time:SetText("") end
        C:ApplyPoint(f, d.points[key])
        local on = active() and ((key == "gcd" and d.gcd) or (key ~= "gcd" and d[key]))
        if not on then f:Hide() end
    end
end

function W:SetUnlocked(state)
    W.unlocked = state
    if not W.ready then return end
    for _, key in ipairs(ORDER) do
        local f = W.bars[key]
        if state and active() then f.bar:SetValue(0.6); f.spark:SetPoint("CENTER", f.bar, "LEFT", f.bar:GetWidth() * 0.6, 0); f:Show()
        elseif f.dur <= 0 or GetTime() - f.start >= f.dur then f:Hide() end
    end
end

function W:Test()
    if not W.ready then return end
    Start("mh", 2.6); Start("oh", 1.8); Start("ranged", 2.9)
    local f = W.bars.gcd
    if db().gcd then f.start, f.dur = GetTime(), 1.5; f:Show() end
end

function W:ResetPositions()
    local def = C.defaults.swing.points
    for k, p in pairs(def) do db().points[k] = { unpack(p) } end
    W:Apply()
end

function W:Init()
    if W.ready then return end
    W.ready = true
    playerGUID = UnitGUID("player")
    for _, id in ipairs(NEXT_SWING_IDS) do local n = GetSpellInfo(id); if n then nextSwing[n] = true end end
    W.autoShot = GetSpellInfo(75)
    local _, class = UnitClass("player")
    gcdSpell = GCD_REF[class] and GetSpellInfo(GCD_REF[class])
    NewBar("mh", "CentinelaSwingMH"); NewBar("oh", "CentinelaSwingOH")
    NewBar("ranged", "CentinelaSwingRanged"); NewBar("gcd", "CentinelaGCDBar")
    C:OnCombatLog({ "SWING_DAMAGE", "SWING_MISSED", "SPELL_DAMAGE", "SPELL_MISSED" }, OnCombatLog, active)
    C:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", OnSpellSucceeded)
    C:RegisterEvent("SPELL_UPDATE_COOLDOWN", function() W:CheckGCD() end)
    C:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        if W.unlocked then return end
        C:Schedule(0.5, function() for _, k in ipairs({ "mh", "oh", "ranged" }) do W.bars[k]:Hide() end end, W)
    end)
    W:Apply()
end

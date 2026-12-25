-- Centinela 6: RS_Halion (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RS_Halion", "RS", function()
local UnitDebuff = C.API.UnitDebuff
-- Halion
local mod = C:NewMod("RS_Halion")
mod:SetInstance("RS", "crepusculo")
mod:SetBerserk(480)
mod:SetLocale({
    enUS = { CUTTER = "Twilight Cutter", PHYSICAL = "Halion (physical)", TWILIGHT = "Halion (twilight)" },
    esES = { CUTTER = "Cortador Crepuscular", PHYSICAL = "Halion (físico)", TWILIGHT = "Halion (crepuscular)" },
})
mod:SetYells({
    enUS = {
        phase2 = "You will find only suffering within the realm of twilight! Enter if you dare!",
        phase3 = "I am the light and the darkness! Cower, mortals, before the herald of Deathwing!",
        cutter = "The orbiting spheres pulse with dark energy!",
    },
    esES = {
        phase2 = "En el reino del crepúsculo solo encontraréis sufrimiento. ¡Entrad si os atrevéis!",
        phase3 = "¡Yo soy la luz y la oscuridad! ¡Temed, mortales, la llegada de Alamuerte!",
        cutter = "¡Las esferas que orbitan emiten energía oscura!",
    },
})

local PHYSICAL, TWILIGHT = 39863, 40142
local METEOR       = { 74648, 75877, 75878, 75879 }
local COMBUSTION   = 74562
local CONSUMPTION  = 74792
local PHASING      = 74808

local warnMeteor      = mod:NewAnnounce("cast", 74648)
local warnCombustion  = mod:NewAnnounce("target", COMBUSTION)
local warnConsumption = mod:NewAnnounce("target", CONSUMPTION)
local warnCutter      = mod:NewAnnounce("spell", nil, { key = "warn_cutter", text = function(m) return m.L.CUTTER end })
local warnPhase       = mod:NewAnnounce("phase")
local warnPhaseSoon   = mod:NewAnnounce("phasesoon")
local specCombustion  = mod:NewSpecial("run", COMBUSTION)
local specConsumption = mod:NewSpecial("run", CONSUMPTION)
local specCutter      = mod:NewSpecial("move", nil, { key = "spec_cutter", text = function(m) return m.L.CUTTER end })
local timerMeteor     = mod:NewTimer("cd", 40, 74648)
local timerCombustion = mod:NewTimer("cd", 25, COMBUSTION)
local timerConsumption = mod:NewTimer("cd", 20, CONSUMPTION)
local timerCutter     = mod:NewTimer("next", 30, nil, { key = "timer_cutter", text = function(m) return m.L.CUTTER end,
                                     icon = "Interface\\Icons\\Spell_Shadow_ShadowWordDominate" })
local sayCombustion   = mod:NewSay(COMBUSTION)
local sayConsumption  = mod:NewSay(CONSUMPTION)

-- Registro de fallos
mod:AddFail("meteor", 74648)
mod:AddFail("cutter", 74769)
mod:AddFail("combustion", 74630)
mod:AddFail("consumption", 74802)

local function SetPhase(self, p)
    if self.phase >= p then return end
    self.phase = p
    warnPhase:Show(p)
    if p == 2 then
        timerMeteor:Stop()
        timerCombustion:Stop()
        timerConsumption:Start(17)
        timerCutter:Start(35)
    elseif p == 3 then
        timerMeteor:Start(30)
        timerCombustion:Start(20)
    end
end

mod:OnHealth(PHYSICAL, 79, function(self) if self.phase == 1 then warnPhaseSoon:Show(2) end end)
mod:OnHealth(TWILIGHT, 54, function(self) if self.phase == 2 then warnPhaseSoon:Show(3) end end)
mod:OnHealth(TWILIGHT, 50, function(self) SetPhase(self, 3) end)

function mod:OnCombatStart(delay)
    timerMeteor:Start(20 - delay)
    timerCombustion:Start(15 - delay)
end

mod:OnYell("phase2", function(self) SetPhase(self, 2) end)
mod:OnYell("phase3", function(self) SetPhase(self, 3) end)
mod:On("SPELL_CAST_START", PHASING, function(self) SetPhase(self, 2) end)

mod:OnEmote("cutter", function(self)
    if not self:Throttle("cutter", 8) then return end      -- en algunos servidores el emote llega dos veces
    warnCutter:Show()
    specCutter:Show()
    timerCutter:Start()
end)

mod:On("SPELL_CAST_START", METEOR, function(self)
    warnMeteor:Show()
    timerMeteor:Start()
end)

C.CircleSource(mod, "halion", COMBUSTION, { label = function() return C.SpellName(COMBUSTION) .. " / " .. C.SpellName(CONSUMPTION) .. " (Halion)" end })
local function MarkHead(name, spell, color)
    local unit = C.GroupUnitByName(name)
    local expires, duration
    if unit then
        local _, _, _, _, _, dur, exp = UnitDebuff(unit, C.SpellName(spell) or "")
        if exp and exp > 0 then expires, duration = exp, dur end
    end
    C.HeadMarks:Set("halion", name, { icon = spell, color = color, label = C.SpellName(spell), expires = expires, duration = duration, keep = 30 })
end
mod:On("SPELL_AURA_REMOVED", { COMBUSTION, CONSUMPTION }, function(self, args) C.HeadMarks:Remove("halion", args.destName) end)
function mod:OnCombatEnd() C.HeadMarks:Clear("halion") end

mod:On("SPELL_AURA_APPLIED", COMBUSTION, function(self, args)
    warnCombustion:Show(args.destName)
    MarkHead(args.destName, COMBUSTION, { 1, 0.45, 0.1 })
    timerCombustion:Start()
    if args:IsPlayer() then specCombustion:Show(); sayCombustion:Say() end
end)

mod:On("SPELL_AURA_APPLIED", CONSUMPTION, function(self, args)
    warnConsumption:Show(args.destName)
    MarkHead(args.destName, CONSUMPTION, { 0.65, 0.3, 1 })
    timerConsumption:Start()
    if args:IsPlayer() then specConsumption:Show(); sayConsumption:Say() end
end)
---------------------------------------------------------------------------
-- (2.3) Corporalidad (fase 3), como el WeakAura "HalionHelper" de OhanaUI: barra 0-10 (5 = equilibrado),
-- texto del reino en el que estas, "PARAR" en el lado que debe dejar de pegar y barra de 15 s hasta el
-- siguiente cambio. El aura la lleva cada Halion: el valor se gira si viene del Halion fisico.
---------------------------------------------------------------------------
local L = C.L
local CORP = { [74836] = 0, [74835] = 1, [74834] = 2, [74833] = 3, [74832] = 4, [74826] = 5,
               [74827] = 6, [74828] = 7, [74829] = 8, [74830] = 9, [74831] = 10 }
local CORP_IDS = {}
for id in pairs(CORP) do CORP_IDS[#CORP_IDS + 1] = id end
local TWILIGHT_REALM = 74807
local corp = {}
local specStop = mod:NewSpecial("stop", nil, { key = "spec_corp_stop", voice = "dpsstop",
                                text = function() return L.CORP_STOP_DPS end })
local specMore = mod:NewSpecial("custom", nil, { key = "spec_corp_more", default = false, voice = "dpsmore",
                                text = function() return L.CORP_MORE_DPS end })

local function PlayerRealm()
    return UnitDebuff("player", C.SpellName(TWILIGHT_REALM) or "") and "twilight" or "physical"
end

-- v > 5: el reino fisico pega de mas (debe parar); v < 5: el crepuscular
local function Status(v, realm)
    if not v or v == 5 then return "balanced" end
    local physStop = v > 5
    if realm == "physical" then return physStop and "stop" or "more" end
    return physStop and "more" or "stop"
end

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_REFRESH" }, CORP_IDS, function(self, args)
    local raw = CORP[args.spellId]
    if not raw then return end
    local src = C.GetCID(args.sourceGUID or args.destGUID)
    local v = (src == PHYSICAL) and (10 - raw) or raw
    corp.value, corp.at = v, GetTime()
    if self.phase < 3 then SetPhase(self, 3) end
    local st = Status(v, PlayerRealm())
    if st ~= corp.status then
        corp.status = st
        if st == "stop" then specStop:Show() elseif st == "more" then specMore:Show() end
    end
    if C.FireWA then C:FireWA("CENTINELA_CORPOREALITY", v, PlayerRealm()) end
end)

local STATUS_TEXT = { stop = "CORP_STOP_DPS", more = "CORP_MORE_DPS", balanced = "CORP_BALANCED" }
local function FillCorp(s, d, v, at, now, realm)
    if not v then return false end
    s.value, s.max = v, 10
    local st = Status(v, realm)
    s.center = (realm == "twilight" and L.CORP_TWILIGHT or L.CORP_PHYSICAL) .. ": " .. L[STATUS_TEXT[st]]
    s.valueText = string.format("%d%%", v * 10)
    local warm = { 1, 0.85, 0.66 }
    s.color = (v > 5 and { 1, 0.55, 0.25 }) or (v < 5 and { 0.62, 0.42, 1 }) or warm
    s.leftIcon, s.rightIcon = "Interface\\Icons\\Spell_Fire_Incinerate", "Interface\\Icons\\Spell_Shadow_Twilight"
    s.leftGlow, s.rightGlow = v > 5, v < 5
    s.leftText = v > 5 and L.CORP_STOP or ""
    s.rightText = v < 5 and L.CORP_STOP or ""
    s.left, s.right = L.CORP_PHYSICAL, L.CORP_TWILIGHT
    local period = d.period or 15
    local rem = period - (now - (at or now))
    s.sub = math.max(0, rem) / period
    s.subWarn = rem <= (d.subWarnAt or 5)
end

C.EncounterBarPanel(mod, {  -- (6.0) barra de encuentro -> linea del panel del jefe
    key = "corporeality", icon = "Spell_Shadow_Twilight",
    title = function() return L.EB_corporeality end,
    help = function() return L.EB_corporeality_HELP end,
    active = function() return mod.inCombat and corp.value ~= nil end,
    defaults = { width = 350, height = 30, centerSize = 15, icons = true, iconSize = 36, sub = true, subHeight = 6,
                 valueText = false, period = 15, subWarnAt = 5, colorLow = { 0.62, 0.42, 1 }, colorMid = { 1, 0.85, 0.66 },
                 colorHigh = { 1, 0.55, 0.25 }, bgColor = { 0.35, 0.22, 0.55 }, bgAlpha = 0.6,
                 point = { "CENTER", "CENTER", 0, 200 } },
    ticks = function() local t = {}; for i = 1, 9 do t[i] = i / 10 end; return t end,
    update = function(s, d, now) return FillCorp(s, d, corp.value, corp.at, now, PlayerRealm()) end,
    sample = function(s, d, now)
        local v = math.floor((now / 3) % 11)
        FillCorp(s, d, v, now - (now % 15), now, (math.floor(now / 15) % 2 == 0) and "physical" or "twilight")
    end,
    options = function(b, d)
        b:SetColumns(true)
        b:Slider(L.EB_OPT_period, 10, 20, 1, function() return d().period end, function(v) d().period = v end)
        b:Slider(L.EB_OPT_subWarnAt, 0, 10, 1, function() return d().subWarnAt end, function(v) d().subWarnAt = v end)
        b:SetColumns(false)
    end,
})

local prevEnd = mod.OnCombatEnd
function mod:OnCombatEnd()
    wipe(corp)
    if prevEnd then prevEnd(self) end
end
local prevStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(corp)
    prevStart(self, delay)
end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(74792, { default = true, kind = "aura", key = "consumption", ids = { 74792 }, color = { 0.6, 0.4, 1 } })
mod:Circle(74525, { default = false, kind = "cast", key = "flamebreath", ids = { 74525, 74526, 74527, 74528 }, dur = 2, color = { 1, 0.75, 0.2 } })
mod:Circle(74806, { default = false, kind = "cast", key = "darkbreath", ids = { 74806, 75954, 75955, 75956 }, dur = 2, color = { 1, 0.75, 0.2 } })
end)

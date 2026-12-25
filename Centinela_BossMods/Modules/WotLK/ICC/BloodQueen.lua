-- Centinela 6: ICC_BloodQueen (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_BloodQueen", "ICC", function()
local UnitBuff, UnitDebuff = C.API.UnitBuff, C.API.UnitDebuff
local mod = C:NewMod("ICC_BloodQueen")
mod:SetInstance("ICC", "carmesi")
local d_bloodqueen = C.PanelSettings(mod, { showBites = true, biteLines = 6, warnBelow = 15, width = 220, maxLines = 24, point = { "RIGHT", "RIGHT", -260, 60 } },
    { showBites = function() return C.L.BQ_OPT_showBites end })

mod:SetLocale({
    enUS = { BITE_NOW = "Frenzied Bloodthirst - BITE SOMEONE!" },
    esES = { BITE_NOW = "Sed de sangre frenética - ¡MUERDE A ALGUIEN!" },
})
mod:SetBerserk(320)

local PACT          = 71340
local SWARMING      = { 71264, 71265 }
local BITE          = { 71726, 70946 }
local ESSENCE       = { 70867, 70871, 70879, 71473, 71525, 71530, 71531, 71532, 71533 }
local BLOODTHIRST   = { 70877, 71474 }
local FRENZY_MC     = 70923
local INCITE_TERROR = 73070
local TWILIGHT_BOLT = { 71446, 71478, 71479, 71480 }

local warnPact       = mod:NewAnnounce("target", PACT)
local warnSwarming   = mod:NewAnnounce("target", 71264)
local warnBite       = mod:NewAnnounce("target", 71726)
local warnMC         = mod:NewAnnounce("target", FRENZY_MC)
local warnAir        = mod:NewAnnounce("spell", INCITE_TERROR)
local warnAirSoon    = mod:NewAnnounce("soon", INCITE_TERROR)
local warnBolt       = mod:NewAnnounce("target", 71446, { default = false })
local specPact       = mod:NewSpecial("you", PACT)
local specSwarming   = mod:NewSpecial("run", 71264)
local specBloodthirst = mod:NewSpecial("custom", 70877, { text = function(m) return m.L.BITE_NOW end })
local timerPact      = mod:NewTimer("cd", 30, PACT)
local timerSwarming  = mod:NewTimer("cd", 30, 71264)
local timerFirstBite = mod:NewTimer("cast", 15, 71726)
local timerAir       = mod:NewTimer("next", 103, INCITE_TERROR)
local timerEssence   = mod:NewTimer("active", 60, 70867, { key = "timer_essence_self" })
local timerBloodthirst = mod:NewTimer("active", 15, 70877, { key = "timer_bloodthirst" })
local saySwarming    = mod:NewSay(71264)
local sayPact        = mod:NewSay(PACT, { default = false })

function mod:OnCombatStart(delay)
    timerFirstBite:Start(15 - delay)
    timerPact:Start(20 - delay)
    timerSwarming:Start(30 - delay)
    timerAir:Start(129.5 - delay)
    warnAirSoon:Schedule(124.5 - delay)
end

mod:On("SPELL_AURA_APPLIED", PACT, function(self, args)
    warnPact:CombinedShow(0.4, args.destName)
    if args:IsPlayer() then specPact:Show(); sayPact:Say() end
    if self:Throttle("pact", 5) then timerPact:Start() end
end)

mod:On("SPELL_AURA_APPLIED", SWARMING, function(self, args)
    warnSwarming:Show(args.destName)
    if args:IsPlayer() then specSwarming:Show(); saySwarming:Say() end
    timerSwarming:Start()
end)

mod:On("SPELL_AURA_APPLIED", BITE, function(self, args)
    warnBite:Show(args.destName)
end)

mod:On("SPELL_AURA_APPLIED", ESSENCE, function(self, args)
    if args:IsPlayer() then
        timerEssence:Start(self:Is25() and 60 or 75)
    end
end)

mod:On("SPELL_AURA_APPLIED", BLOODTHIRST, function(self, args)
    if args:IsPlayer() then
        specBloodthirst:Show()
        timerBloodthirst:Start()
    end
end)

mod:On("SPELL_AURA_REMOVED", BLOODTHIRST, function(self, args)
    if args:IsPlayer() then timerBloodthirst:Stop() end
end)

mod:On("SPELL_AURA_APPLIED", FRENZY_MC, function(self, args)
    warnMC:CombinedShow(0.5, args.destName)
end)

mod:On("SPELL_AURA_APPLIED", TWILIGHT_BOLT, function(self, args)
    warnBolt:CombinedShow(0.5, args.destName)
end)

mod:On("SPELL_CAST_START", INCITE_TERROR, function(self)
    warnAir:Show()
    timerAir:Start()
    warnAirSoon:Schedule(98)
    -- Tras la fase aerea los temporizadores se desplazan
    timerPact:Stop(); timerSwarming:Stop()
    timerPact:Start(24)
    timerSwarming:Start(39)
end)

-- Registro de fallos
mod:AddFail("shadows", 71277)
mod:AddFail("frenzy", 70923, { kind = "aura" })

-------------------------------------------------------------------------------
-- Panel (1.8): vampiros (Esencia de la Reina de Sangre) con su tiempo, quien tiene que morder y las mordidas
-------------------------------------------------------------------------------
local L = C.L
local vamps, bites = {}, {}

C.CircleSource(mod, "bloodqueen", 70877, { label = function() return C.SpellName(70877) .. " (" .. L.BQ_MUST_BITE .. ")" end, default = false })

local function Vamp(name)
    local v = vamps[name]
    if not v then v = { name = name }; vamps[name] = v end
    return v
end

local function AuraExpires(name, spellId, fallback)
    local unit = C.GroupUnitByName(name)
    local spell = C.SpellName(spellId)
    if unit and spell then
        for _, fn in ipairs({ UnitBuff, UnitDebuff }) do
            local _, _, _, _, _, duration, expires = fn(unit, spell)
            if expires and expires > 0 then return expires, duration end
        end
    end
    return GetTime() + fallback, fallback
end

local function VampLines(out, d, list, biteList)
    local now = GetTime()
    local sorted = {}
    for _, v in pairs(list) do
        if (v.essence and v.essence > now) or (v.thirst and v.thirst > now) or v.mc then sorted[#sorted + 1] = v end
    end
    table.sort(sorted, function(a, b)
        local at, bt = a.thirst and a.thirst > now, b.thirst and b.thirst > now
        if at ~= bt then return at and true or false end
        return (a.essence or 0) < (b.essence or 0)
    end)
    if #sorted > 0 then out[#out + 1] = { string.format(L.BQ_VAMPS, #sorted), "", header = true } end
    for _, v in ipairs(sorted) do
        local r, g, b = C.PanelUtil.ClassColor(v.name)
        local right, pct, bar
        if v.mc then
            right, pct, bar = "|cffff44ff" .. L.BQ_MC .. "|r", 1, { 1, 0.3, 1 }
        elseif v.thirst and v.thirst > now then
            right = "|cffff4444" .. string.format(L.BQ_BITE_IN, v.thirst - now) .. "|r"
            pct, bar = (v.thirst - now) / 15, { 1, 0.2, 0.2 }
        else
            local rem = v.essence - now
            right = (rem < d.warnBelow and "|cffffcc33" or "|cff55ff55") .. C.PanelUtil.Time(rem) .. "|r"
            pct, bar = rem / (v.essenceDur or 60), { 0.8, 0.1, 0.25 }
        end
        out[#out + 1] = { v.name, right, r, g, b, icon = C.SpellIcon(v.thirst and v.thirst > now and 70877 or 70867), pct = pct, barColor = bar }
    end
    if d.showBites and #biteList > 0 then
        out[#out + 1] = { L.BQ_BITES, "", header = true }
        for i = #biteList, math.max(1, #biteList - d.biteLines + 1), -1 do
            local e = biteList[i]
            local r, g, b = C.PanelUtil.ClassColor(e.to)
            out[#out + 1] = { C.ColorName(e.from) .. " > " .. e.to, C.PanelUtil.Time(now - e.at), r, g, b }
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "bloodqueen")
local panelUpdate_bloodqueen = function(out, d) VampLines(out, d, vamps, bites) end
C.BossPanel(mod, C.L.PANEL_bloodqueen, function(out) panelUpdate_bloodqueen(out, d_bloodqueen) end)

mod:On("SPELL_AURA_APPLIED", ESSENCE, function(self, args)
    local v = Vamp(args.destName)
    v.essence, v.essenceDur = AuraExpires(args.destName, 70867, self:Is25() and 60 or 75)
    v.thirst = nil
    C.HeadMarks:Remove("bloodqueen", args.destName)
end)

mod:On("SPELL_AURA_REMOVED", ESSENCE, function(self, args)
    local v = vamps[args.destName]
    if v then v.essence = nil end
end)

mod:On("SPELL_AURA_APPLIED", BLOODTHIRST, function(self, args)
    local v = Vamp(args.destName)
    v.thirst = AuraExpires(args.destName, 70877, 15)
    C.HeadMarks:Set("bloodqueen", args.destName, { icon = 70877, color = { 1, 0.15, 0.2 }, expires = v.thirst, duration = 15,
                                                   label = L.BQ_MUST_BITE })
end)

mod:On("SPELL_AURA_REMOVED", BLOODTHIRST, function(self, args)
    local v = vamps[args.destName]
    if v then v.thirst = nil end
    C.HeadMarks:Remove("bloodqueen", args.destName)
end)

mod:On("SPELL_AURA_APPLIED", FRENZY_MC, function(self, args)
    local v = Vamp(args.destName)
    v.mc, v.thirst = true, nil
    C.HeadMarks:Remove("bloodqueen", args.destName)
end)

mod:On("SPELL_AURA_REMOVED", FRENZY_MC, function(self, args)
    local v = vamps[args.destName]
    if v then v.mc = nil end
end)

mod:On("SPELL_AURA_APPLIED", BITE, function(self, args)
    if args.sourceName and args.destName and args.sourceName ~= args.destName then
        bites[#bites + 1] = { from = args.sourceName, to = args.destName, at = GetTime() }
    end
end)

local baseStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(vamps); wipe(bites)
    C.HeadMarks:Clear("bloodqueen")
    baseStart(self, delay)
end
function mod:OnCombatEnd() C.HeadMarks:Clear("bloodqueen") end

-------------------------------------------------------------------------------
-- (2.3) DBM: Torbellino de Descarga de sangre crepuscular (6 s: dispersarse), su reutilizacion y Espejo de sangre
-------------------------------------------------------------------------------
local WHIRL = 71772
local specWhirl   = mod:NewSpecial("spread", WHIRL, { voice = "scatter" })
local timerWhirl  = mod:NewTimer("active", 6, WHIRL)
local timerBoltCD = mod:NewTimer("cd", 10, 71818, { default = false })
local warnMirror  = mod:NewAnnounce("target", 71510, { default = false })
mod:On("SPELL_AURA_APPLIED", WHIRL, function(self) specWhirl:Show(); timerWhirl:Start() end)
mod:On("SPELL_CAST_SUCCESS", { 71818, 71819, 71820, 71821 }, function(self)
    if self:Throttle("boltcd", 5) then timerBoltCD:Start() end
end)
mod:On("SPELL_AURA_APPLIED", { 71510, 70838 }, function(self, args)
    if self:Throttle("mirror", 3) then warnMirror:Show(args.destName) end
end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(71340, { default = true, kind = "aura", key = "pact", ids = { 71340, 71341 }, color = { 1, 0.35, 0.3 } })
mod:Circle(71264, { default = true, kind = "aura", key = "swarming", ids = { 71264, 71265, 71266, 71277 }, color = { 1, 0.35, 0.3 } })
mod:Circle(70867, { default = true, kind = "aura", key = "essence", ids = { 70867, 70879, 71473, 71525 }, color = { 0.4, 0.75, 1 } })
mod:Circle(70838, { default = true, kind = "aura", key = "mirror", ids = { 70838, 70821 }, color = { 0.6, 0.4, 1 } })
mod:Circle(73070, { default = false, kind = "cast", key = "terror", ids = { 73070 }, dur = 1.5, color = { 1, 0.75, 0.2 } })
end)

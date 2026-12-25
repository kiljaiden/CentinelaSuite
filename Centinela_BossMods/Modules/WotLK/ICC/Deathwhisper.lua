-- Centinela 6: ICC_Deathwhisper (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Deathwhisper", "ICC", function()
local GetSpellInfo, UnitMana, UnitManaMax, GetNumRaidMembers, IsRaidLeader = C.API.GetSpellInfo, C.API.UnitMana, C.API.UnitManaMax, C.API.GetNumRaidMembers, C.API.IsRaidLeader
local IsRaidOfficer, IsPartyLeader = C.API.IsRaidOfficer, C.API.IsPartyLeader
local L = C.L
local mod = C:NewMod("ICC_Deathwhisper")
mod:SetInstance("ICC", "inferior")
local d_ladyspirits = C.PanelSettings(mod, { showActive = true, showTotals = true, activeKeep = 12, width = 220, maxLines = 16, hideEmpty = true, numbered = true, showMarks = true, markSpirits = false, sayOnMe = false, markPlayers = false, point = { "RIGHT", "RIGHT", -260, 120 } },
    { showActive = function() return C.L.LADY_OPT_showActive end, showTotals = function() return C.L.LADY_OPT_showTotals end, numbered = function() return C.L.LADY_OPT_numbered end, showMarks = function() return C.L.LADY_OPT_showMarks end, markSpirits = function() return C.L.LADY_OPT_markSpirits end, markPlayers = function() return C.L.LADY_OPT_markPlayers end, sayOnMe = function() return C.L.LADY_OPT_sayOnMe end })

mod:SetLocale({
    enUS = { ADDS = "Cult adds", MANA = "Mana Barrier", SHADE = "Vengeful Shade" },
    esES = { ADDS = "Adeptos del Culto", MANA = "Barrera de maná", SHADE = "Espíritu vengativo" },
})
mod:SetBerserk(600)

local MANA_BARRIER  = 70842
local DOMINATE_MIND = 71289
local DEATH_DECAY   = { 71001, 72108, 72109, 72110 }
local TOUCH         = 71204
local FROSTBOLT     = { 71420, 72007, 72501, 72502 }
local FROST_VOLLEY  = { 72905, 72906, 72907, 72908 }
local SUMMON_SPIRIT = 71426

local warnAdds      = mod:NewAnnounce("adds", nil, { key = "warn_adds", text = function(m) return m.L.ADDS end })
local warnPhase     = mod:NewAnnounce("phase")
local warnDominate  = mod:NewAnnounce("target", DOMINATE_MIND)
local warnTouch     = mod:NewAnnounce("stack", TOUCH)
local warnSpirits   = mod:NewAnnounce("spell", SUMMON_SPIRIT)
local warnVolley    = mod:NewAnnounce("cast", 72905)
local specDnD       = mod:NewSpecial("move", 71001)
local specFrostbolt = mod:NewSpecial("interrupt", 71420, { default = false })
local timerAdds     = mod:NewTimer("adds", 60, nil, { key = "timer_adds", text = function(m) return m.L.ADDS end,
                                    icon = "Interface\\Icons\\Spell_Shadow_RaiseDead" })
local timerDominate = mod:NewTimer("cd", 40, DOMINATE_MIND)
local timerTouch    = mod:NewTimer("target", 30, TOUCH)
local timerSpirits  = mod:NewTimer("cd", 12, SUMMON_SPIRIT)
local timerDecay    = mod:NewTimer("cd", 20, 71001)
local timerVolley   = mod:NewTimer("cd", 19, 72905)

local warnShade     = mod:NewAnnounce("target", SUMMON_SPIRIT, { key = "warn_shade_target", text = function(m) return m.L.SHADE end })
local specShade     = mod:NewSpecial("run", SUMMON_SPIRIT, { key = "spec_shade_you", text = function(m) return m.L.SHADE end })

-- Registro de fallos
mod:AddFail("dnd", 71001)
mod:AddOption("fail_blast", true, function() return string.format(L.OPT_FAIL, C.SpellName(71544)) end, "fails", 71544)

-------------------------------------------------------------------------------
-- Espiritus vengativos: a quien persigue cada uno, cuantos persiguieron a cada jugador y el dano que hicieron
--   * El espiritu aparece con SPELL_SUMMON (su GUID). Su objetivo se lee en cuanto alguien lo tiene a la vista
--     (objetivo, foco, raton u objetivo de alguien del grupo).
--   * Si nadie lo selecciona, el perseguido es a quien golpea cuerpo a cuerpo o el primero al que alcanza la explosion.
-------------------------------------------------------------------------------
local SHADE_CID = 38222
local shades, order, stats = {}, {}, {}
-- (2.5) oleadas: los espiritus invocados con menos de 5 s de diferencia son una oleada y se numeran 1, 2, 3...
local wave, waveIdx, lastSummon = 0, 0, 0
-- marcas de banda para cada espiritu de la oleada (calavera, cruz, circulo, rombo, triangulo, luna)
local SHADE_MARKS = { 8, 7, 2, 3, 4, 5 }

local function Stat(name)
    local s = stats[name]
    if not s then s = { chased = 0, damage = 0, hits = 0 }; stats[name] = s end
    return s
end

local function Shade(guid)
    if not guid or C.GetCID(guid) ~= SHADE_CID then return nil end
    local s = shades[guid]
    if not s then
        local now = GetTime()
        if now - lastSummon > 5 then wave, waveIdx = wave + 1, 0 end
        lastSummon = now
        waveIdx = waveIdx + 1
        s = { guid = guid, at = now, damage = 0, hits = 0, wave = wave, idx = waveIdx, pre = {} }
        shades[guid] = s
        order[#order + 1] = s
        if #order > 40 then shades[table.remove(order, 1).guid] = nil end
    end
    return s
end

-- predicted = el objetivo sale de mirar a quien apunta Lady al invocar (2.5.6); un golpe real lo corrige
C.CircleSource(mod, "ladyspirits", SUMMON_SPIRIT, { label = function() return mod.L.SHADE end })

local function SetTarget(self, s, name, predicted)
    if not name then return end
    if s.target then
        if not s.predicted or predicted or s.target == name then return end
        -- correccion: el espiritu golpeo a otro
        local old = Stat(s.target); old.chased = math.max(0, old.chased - 1)
        s.target, s.predicted = nil, nil
    end
    s.target, s.predicted = name, predicted or nil
    Stat(name).chased = Stat(name).chased + 1
    -- (2.9) circulo sobre el perseguido (uno por espiritu)
    if s.hmName and s.hmName ~= name then C.HeadMarks:Remove("ladyspirits", s.hmName, s.guid) end
    s.hmName = name
    C.HeadMarks:Set("ladyspirits", name, { sub = s.guid, icon = SUMMON_SPIRIT, color = { 0.62, 0.35, 1 }, keep = 12,
                                           label = self.L.SHADE })
    if true then
        warnShade:CombinedShow(0.4, name)
        if name == UnitName("player") then
            specShade:Show()
            local d = d_ladyspirits
            if d and d.sayOnMe and GetTime() - (self.saidAt or 0) > 3 then
                self.saidAt = GetTime()
                SendChatMessage(string.format(L.LADY_SAY, self.L.SHADE), "SAY")
            end
        end
    end
end

local function CanMark() return IsRaidLeader() or IsRaidOfficer() or (GetNumRaidMembers() == 0 and IsPartyLeader()) end

local LADY_CID = 36855
local ladyTargets = {}            -- { t, name } de los ultimos cambios de objetivo de Lady
local predicted                   -- { name, t }: perseguido de la ultima invocacion
local lastSummonCast = 0

local function StableTank()
    local now = GetTime()
    for i = #ladyTargets, 1, -1 do
        if now - ladyTargets[i].t > 0.8 then return ladyTargets[i].name end
    end
    return ladyTargets[1] and ladyTargets[1].name or nil
end

-- asigna el perseguido a los espiritus recien salidos que aun no lo tienen
local function ApplyPending(self)
    -- los espiritus pueden tardar varios segundos en aparecer tras el lanzamiento (viajan desde Lady)
    if not predicted or GetTime() - predicted.t > 14 then return end
    for _, sh in ipairs(order) do
        if not sh.target and not sh.exploded and sh.at >= predicted.t - 1 and sh.at - predicted.t < 14 then
            SetTarget(self, sh, predicted.name, true)
        end
    end
end

local function PollLadyTarget(self, tries, tank)
    local name = self:GetBossTarget(LADY_CID)
    local valid = name and C.GroupUnitByName(name)
    if valid and (name ~= tank or tries <= 0) then
        predicted = { name = name, t = GetTime() }
        ApplyPending(self)
        return
    end
    if tries > 0 then self:Schedule(0.1, PollLadyTarget, tries - 1, tank) end
end

C:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, ...)
    if not mod.inCombat or not unit or C.API.CastEventSpell(...) ~= GetSpellInfo(SUMMON_SPIRIT) then return end
    if C.GetCID(UnitGUID(unit)) ~= LADY_CID then return end
    local now = GetTime()
    if now - lastSummonCast < 1 then return end          -- el mismo lanzamiento llega por boss1, target, focus...
    lastSummonCast = now
    PollLadyTarget(mod, 5, StableTank())
end)

C:RegisterEvent("UNIT_TARGET", function(_, unit)
    if not mod.inCombat or not unit or C.GetCID(UnitGUID(unit)) ~= LADY_CID then return end
    local name = UnitName(unit .. "target")
    local last = ladyTargets[#ladyTargets]
    if name and (not last or last.name ~= name) then
        ladyTargets[#ladyTargets + 1] = { t = GetTime(), name = name }
        if #ladyTargets > 8 then table.remove(ladyTargets, 1) end
    end
end)

-------------------------------------------------------------------------------
-- (2.5.7) Perseguido por AGRO, como el WA "[WG] Track espiritus - Lady" (codigo de Cheeta):
-- al aparecer, el espiritu pone a su victima con agro maximo (UnitThreatSituation == 3).
--   * 0 - 0.9 s: quien ya tiene agro maximo se apunta en una lista aparte (tanques de adds, etc.)
--   * 0.9 - 2.2 s: el primero que GANA agro maximo y no esta en esa lista ni es tanque es el perseguido
--   * a los 2.2 s, si no hubo nadie: se prueba con los de la lista (que no sean el tanque de Lady)
--   * cuando el perseguido pierde el agro maximo, el espiritu ya no esta (exploto o desaparecio)
-- Corrige la prevision por el objetivo de Lady y la marca de banda del perseguido es opcional.
-------------------------------------------------------------------------------
local function ThreatNames()
    local t = {}
    for _, u in ipairs(C:GetGroupUnits()) do
        if UnitExists(u) and not UnitIsDeadOrGhost(u) and UnitThreatSituation(u) == 3 then
            local n = UnitName(u)
            if n then t[n] = u end
        end
    end
    return t
end

local function IsTankUnit(u)
    return GetPartyAssignment and (GetPartyAssignment("MAINTANK", u) or GetPartyAssignment("MAINASSIST", u)) and true or false
end

local function MarkPlayer(sh, u)
    local d = d_ladyspirits
    if not (d and d.markPlayers and u and CanMark()) then return end
    local mark = SHADE_MARKS[sh.idx or 1]
    if mark then SetRaidTarget(u, mark); sh.markedPlayer, sh.playerMark = UnitName(u), mark end
end

local function UnmarkPlayer(sh)
    if sh.hmName then C.HeadMarks:Remove("ladyspirits", sh.hmName, sh.guid); sh.hmName = nil end
    if not sh.markedPlayer then return end
    local u = C.GroupUnitByName(sh.markedPlayer)
    if u and CanMark() and GetRaidTargetIndex(u) == sh.playerMark then SetRaidTarget(u, 0) end
    sh.markedPlayer = nil
end

local function ThreatAssign(self, sh, name, u)
    sh.threatName = name
    SetTarget(self, sh, name)
    MarkPlayer(sh, u)
end

local function ThreatScan(self)
    local now, again = GetTime(), false
    local threat = ThreatNames()
    local taken = {}
    for _, sh in ipairs(order) do if sh.threatName and not sh.exploded then taken[sh.threatName] = true end end
    local tank = StableTank()
    for _, sh in ipairs(order) do
        local age = now - sh.at
        if not sh.exploded and age < 12 then
            if not sh.threatName then
                if age < 0.9 then
                    for n in pairs(threat) do sh.pre[n] = true end
                    again = true
                elseif age <= 2.2 then
                    for n, u in pairs(threat) do
                        if not taken[n] and not sh.pre[n] and not IsTankUnit(u) then
                            ThreatAssign(self, sh, n, u); taken[n] = true
                            break
                        end
                    end
                    if not sh.threatName then again = true end
                elseif not sh.threatTried then
                    sh.threatTried = true
                    for n, u in pairs(threat) do
                        if not taken[n] and sh.pre[n] and n ~= tank and not IsTankUnit(u) then
                            ThreatAssign(self, sh, n, u); taken[n] = true
                            break
                        end
                    end
                end
            else
                -- seguimiento: sin agro maximo, el espiritu ya no persigue a nadie
                local u = C.GroupUnitByName(sh.threatName)
                if age > 2.5 and (not u or UnitThreatSituation(u) ~= 3) then
                    sh.exploded = true
                    UnmarkPlayer(sh)
                else
                    again = true
                end
            end
        elseif sh.markedPlayer then
            UnmarkPlayer(sh)
        end
    end
    if again then self:Schedule(0.15, ThreatScan) end
end

local function ScanShades(self)
    local pending = false
    local now = GetTime()
    local d = d_ladyspirits
    if d and d.markSpirits and CanMark() then
        for _, s in ipairs(order) do
            if not s.marked and not s.exploded and now - s.at < 10 then
                local unit = C.FindUnitByGUID(s.guid)
                local mark = SHADE_MARKS[s.idx or 1]
                if unit and mark then
                    if not GetRaidTargetIndex(unit) then SetRaidTarget(unit, mark) end
                    s.marked = true
                elseif not unit then
                    pending = true
                end
            end
        end
    end
    for _, s in ipairs(order) do
        if (not s.target or s.predicted) and not s.exploded and now - s.at < 10 then
            local unit = C.FindUnitByGUID(s.guid)
            local name = unit and UnitName(unit .. "target")
            if name and C.GroupUnitByName(name) then SetTarget(self, s, name) elseif not s.target then pending = true end
        end
    end
    if pending then self:Schedule(0.2, ScanShades) end
end

local function SpiritLines(out, d, list, totals)
    local now = GetTime()
    if d.showActive then
        local shown = 0
        for _, s in ipairs(list) do
            if not s.exploded and now - s.at < d.activeKeep then
                if shown == 0 then
                    out[#out + 1] = { s.wave and string.format(L.LADY_WAVE, s.wave) or L.LADY_ACTIVE, "", header = true }
                end
                shown = shown + 1
                local r, g, b = 1, 1, 1
                if s.target then r, g, b = C.PanelUtil.ClassColor(s.target) end
                local mark = d.showMarks and SHADE_MARKS[s.idx or 0]
                local prefix = (d.numbered and s.idx) and ("|cffaaaaaa" .. s.idx .. ".|r ") or ""
                out[#out + 1] = { prefix .. (s.target or ("|cff888888" .. L.LADY_UNKNOWN .. "|r")), string.format("%d s", now - s.at), r, g, b,
                                  icon = mark and ("Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. mark) or C.SpellIcon(SUMMON_SPIRIT),
                                  pct = math.max(0, 1 - (now - s.at) / d.activeKeep), barColor = { 0.6, 0.3, 0.9 } }
                if s.target == UnitName("player") then out[#out].barColor = { 1, 0.2, 0.2 } end
            end
        end
    end
    if d.showTotals then
        local sorted = {}
        for name, s in pairs(totals) do sorted[#sorted + 1] = { name = name, s = s } end
        table.sort(sorted, function(a, b)
            if a.s.chased ~= b.s.chased then return a.s.chased > b.s.chased end
            if a.s.damage ~= b.s.damage then return a.s.damage > b.s.damage end
            return a.name < b.name
        end)
        if #sorted > 0 then out[#out + 1] = { L.LADY_TOTALS, "", header = true } end
        for _, e in ipairs(sorted) do
            local r, g, b = C.PanelUtil.ClassColor(e.name)
            out[#out + 1] = { e.name, string.format(L.LADY_TOTAL_LINE, e.s.chased, C.ShortNumber(e.s.damage)), r, g, b }
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "ladyspirits")
local panelUpdate_ladyspirits = function(out, d) SpiritLines(out, d, order, stats) end
C.BossPanel(mod, C.L.PANEL_ladyspirits, function(out) panelUpdate_ladyspirits(out, d_ladyspirits) end)

mod:SetStopwatchInfo(function(self, out)
    if (self.phase or 1) == 1 then
        local unit = self.healthUnit[36855]
        if unit and UnitExists(unit) and (UnitManaMax(unit) or 0) > 0 then
            out[#out + 1] = string.format("%s: |cff66aaff%.0f%%|r", self.L.MANA, UnitMana(unit) / UnitManaMax(unit) * 100)
        end
    else
        local n, now = 0, GetTime()
        for _, s in ipairs(order) do if not s.exploded and now - s.at < 12 then n = n + 1 end end
        if n > 0 then out[#out + 1] = string.format(L.LADY_SW_ACTIVE, n) end
    end
end)

function mod:OnFailReport(add)
    local sorted = {}
    for name, s in pairs(stats) do sorted[#sorted + 1] = { name = name, s = s } end
    if #sorted == 0 then return end
    table.sort(sorted, function(a, b) if a.s.damage ~= b.s.damage then return a.s.damage > b.s.damage end return a.s.chased > b.s.chased end)
    local parts = {}
    for _, e in ipairs(sorted) do
        parts[#parts + 1] = string.format(L.LADY_NOTE_ENTRY, C.ColorName(e.name), e.s.chased, C.ShortNumber(e.s.damage), e.s.hits)
    end
    add("|cff66ccff" .. self.L.SHADE .. ":|r " .. table.concat(parts, "; "))
end

mod:On("SPELL_SUMMON", SUMMON_SPIRIT, function(self, args)
    if Shade(args.destGUID) then
        ApplyPending(self)
        self:Unschedule(ThreatScan)
        ThreatScan(self)
        self:Unschedule(ScanShades)
        ScanShades(self)
    end
end)

mod:On({ "SWING_DAMAGE", "SWING_MISSED" }, nil, function(self, args)
    local s = Shade(args.sourceGUID)
    if s and args:IsDestTypePlayer() then SetTarget(self, s, args.destName) end
end)

-- Explosion vengativa: el dano se apunta al jugador al que perseguia el espiritu
mod:On("SPELL_DAMAGE", nil, function(self, args)
    local s = Shade(args.sourceGUID)
    if not s or not args:IsDestTypePlayer() then return end
    if not s.target then SetTarget(self, s, args.destName) end
    s.exploded = true
    UnmarkPlayer(s)
    local amount = args.amount or 0
    s.damage, s.hits = s.damage + amount, s.hits + 1
    local st = Stat(s.target)
    st.damage, st.hits = st.damage + amount, st.hits + 1
    if self:GetOption("fail_blast") then
        if C.Fails and C.Fails.Add then C.Fails:Add(self, s.target, "blast", amount, args.spellName or C.SpellName(71544), C.SpellIcon(args.spellId or 71544)) end
    end
end)

local function AddsWave(self)
    warnAdds:Show()
    local cd = self:IsHeroic() and 45 or 60
    if self.phase == 1 or self:IsHeroic() then
        timerAdds:Start(cd)
        self:Schedule(cd, AddsWave)
    end
end

function mod:OnCombatStart(delay)
    shades, order, stats = {}, {}, {}
    wave, waveIdx, lastSummon = 0, 0, 0
    wipe(ladyTargets); predicted, lastSummonCast = nil, 0
    self.barrier = nil
    timerAdds:Start(7 - delay)
    timerDecay:Start(10 - delay)
    self:Schedule(7 - delay, AddsWave)
    if not self:IsDifficulty("n10") then
        timerDominate:Start(27 - delay)
    end
end

mod:On("SPELL_AURA_REMOVED", MANA_BARRIER, function(self)
    self.phase = 2
    warnPhase:Show(2)
    self:Unschedule(AddsWave)
    timerAdds:Stop()
    if self:IsHeroic() then            -- (6.3) la fase 2 reinicia la cuenta de los adds
        timerAdds:Start(45)
        self:Schedule(45, AddsWave)
    end
    timerSpirits:Start(13)
    timerVolley:Start(19)
end)

mod:On("SPELL_AURA_APPLIED", DOMINATE_MIND, function(self, args)
    warnDominate:CombinedShow(0.5, args.destName)
    if self:Throttle("dominate", 5) then timerDominate:Start() end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, TOUCH, function(self, args)
    warnTouch:Show(args.destName, args.amount or 1)
    timerTouch:Start(nil, args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", DEATH_DECAY, function(self)
    if self:Throttle("decay", 5) then timerDecay:Start() end
end)

mod:On("SPELL_AURA_APPLIED", DEATH_DECAY, function(self, args)
    if args:IsPlayer() then specDnD:Show() end
end)

mod:On("SPELL_CAST_START", FROSTBOLT, function(self, args)
    specFrostbolt:Show(args.sourceName)
end)

mod:On("SPELL_CAST_START", FROST_VOLLEY, function(self)
    warnVolley:Show()
    timerVolley:Start()
end)

-- en UltimoWoW solo llega la invocación
mod:On({ "SPELL_CAST_SUCCESS", "SPELL_SUMMON" }, SUMMON_SPIRIT, function(self)
    if self:Throttle("spirits", 5) then
        warnSpirits:Show()
        timerSpirits:Start()
    end
end)

-------------------------------------------------------------------------------
-- (2.3) Lo que DBM tiene y faltaba: Transformacion/Potenciacion oscura, Poderio vampirico (disipar),
-- Martirio oscuro (cuerpo a cuerpo: correr), Maldicion de torpor. Barra de la Barrera de mana.
-------------------------------------------------------------------------------
local LADY          = 36855
local DARK_TRANSF   = 70900
local DARK_EMPOWER  = 70901
local VAMP_MIGHT    = 70674
local MARTYRDOM     = { 72499, 72500, 72497, 72496 }
local TORPOR        = 71237

local warnTransform = mod:NewAnnounce("cast", DARK_TRANSF)
local warnEmpower   = mod:NewAnnounce("cast", DARK_EMPOWER)
local specVampMight = mod:NewSpecial("dispel", VAMP_MIGHT, { default = false })
local specMartyrdom = mod:NewSpecial("run", 71236, { voice = "justrun" })
local specTorpor    = mod:NewSpecial("you", TORPOR)

mod:On("SPELL_CAST_START", DARK_TRANSF, function(self) warnTransform:Show() end)
mod:On("SPELL_CAST_START", DARK_EMPOWER, function(self) warnEmpower:Show() end)
mod:On("SPELL_CAST_START", MARTYRDOM, function(self)
    specMartyrdom:Show()
end)
mod:On("SPELL_AURA_APPLIED", TORPOR, function(self, args) if args:IsPlayer() then specTorpor:Show() end end)
mod:On("SPELL_AURA_APPLIED", VAMP_MIGHT, function(self, args)
    if not args:IsDestTypePlayer() and UnitGUID("target") == args.destGUID then specVampMight:Show(args.destName) end
end)

C.EncounterBarPanel(mod, {  -- (6.0) barra de encuentro -> linea del panel del jefe
    key = "manabarrier", icon = "Spell_Shadow_DetectInvisibility",
    title = function() return C.SpellName(MANA_BARRIER) or mod.L.MANA end,
    help = function() return L.EB_manabarrier_HELP end,
    active = function() return mod.inCombat and (mod.phase or 1) == 1 end,
    defaults = { width = 280, height = 22, colorLow = { 0.15, 0.25, 0.8 }, colorMid = { 0.25, 0.45, 1 },
                 colorHigh = { 0.35, 0.65, 1 }, icons = false, sub = false, valueFormat = "percent",
                 point = { "CENTER", "CENTER", 0, 260 } },
    ticks = function() return { 0.25, 0.5, 0.75 } end,
    update = function(s)
        local unit = mod:FindUnitByCID(LADY)
        local max = unit and UnitManaMax(unit)
        if max and max > 0 then mod.barrier = { UnitMana(unit), max } end
        if not mod.barrier then return false end
        s.value, s.max = mod.barrier[1], mod.barrier[2]
        max = s.max
        s.center = C.SpellName(MANA_BARRIER) or mod.L.MANA
        s.valueText = string.format("%.0f%%", s.value / max * 100)
    end,
    sample = function(s, _, now)
        s.value, s.max = 100 - (now * 7) % 100, 100
        s.center = C.SpellName(MANA_BARRIER) or mod.L.MANA
    end,
})

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(71420, { default = false, kind = "cast", key = "frostbolt", ids = { 71420, 72007, 72501, 72502 }, dur = 2, interrupt = true, color = { 1, 0.75, 0.2 } })
mod:Circle(72905, { default = false, kind = "cast", key = "volley", ids = { 72905, 72906, 72907, 72908 }, dur = 2, color = { 1, 0.75, 0.2 } })
mod:Circle(71289, { default = true, kind = "aura", key = "dominate", ids = { 71289 }, color = { 0.6, 0.4, 1 } })
mod:Circle(71204, { default = true, kind = "aura", key = "touch", ids = { 71204 }, color = { 1, 0.35, 0.3 } })
mod:Circle(71237, { default = true, kind = "aura", key = "sleep", ids = { 71237 }, color = { 0.4, 0.75, 1 } })
end)

-- Centinela 6: ICC_Valithria (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Valithria", "ICC", function()
local UnitBuff, UnitDebuff = C.API.UnitBuff, C.API.UnitDebuff
local mod = C:NewMod("ICC_Valithria")
mod:SetInstance("ICC", "alaescarcha")
local d_valithria = C.PanelSettings(mod, { showHealth = true, showPortals = true, warnBelow = 8, width = 230, maxLines = 16, point = { "RIGHT", "RIGHT", -260, 60 } },
    { showHealth = function() return C.L.VAL_OPT_showHealth end, showPortals = function() return C.L.VAL_OPT_showPortals end })

-- Valithria es AMISTOSA: el combate se detecta porque ella entra en combate (o por su grito),
-- la victoria por su grito final o por fin de combate con la banda viva, y el wipe si muere.
mod:SetDetection({ log = false })
mod.wipeOnDeath = { [36789] = true }

mod:SetYells({
    enUS = {
        pull   = "Heroes, lend me your aid. I... I cannot hold them off much longer. You must heal my wounds!",
        portal = "I have opened a portal into the Dream. Your salvation lies within, heroes...",
        win    = "I AM RENEWED! Ysera grant me the favor to lay these foul creatures to rest!",
    },
    esES = {
        pull   = "Han entrado intrusos en el Sagrario Interior",
        portal = "He abierto un portal al Sueño. Vuestra salvación está dentro, héroes...",
        -- falta «win»: capturalo con /cen yells y pegalo aqui
    },
})
mod:SetPullYell("pull")
mod:SetKillYell("win")
mod:SetLocale({
    enUS = { PORTALS = "Dream portals" },
    esES = { PORTALS = "Portales del Sueño" },
})

local LAY_WASTE  = 69325
local GUT_SPRAY  = { 70633, 71283, 72025, 72026 }
local CORROSION  = 70751
local MANA_VOID  = 71086
local EMERALD_VIGOR = 70873

local warnPortals  = mod:NewAnnounce("spell", nil, { key = "warn_portals", text = function(m) return m.L.PORTALS end })
local warnPortalsSoon = mod:NewAnnounce("soon", nil, { key = "warn_portals_soon", text = function(m) return m.L.PORTALS end })
local warnLayWaste = mod:NewAnnounce("cast", LAY_WASTE)
local warnGutSpray = mod:NewAnnounce("target", 70633)
local warnCorrosion = mod:NewAnnounce("stack", CORROSION, { default = false })
local specManaVoid = mod:NewSpecial("move", MANA_VOID)
local specLayWaste = mod:NewSpecial("run", LAY_WASTE, { default = false })
local timerPortals = mod:NewTimer("next", 46.5, nil, { key = "timer_portals", text = function(m) return m.L.PORTALS end,
                                  icon = "Interface\\Icons\\Spell_Nature_WispSplodeGreen" })
local timerPortalOpen = mod:NewTimer("active", 15, nil, { key = "timer_portal_open", text = function(m) return m.L.PORTALS end,
                                  icon = "Interface\\Icons\\Spell_Nature_WispSplode" })
local timerLayWaste = mod:NewTimer("active", 12, LAY_WASTE)
local timerVigor   = mod:NewTimer("active", 15, EMERALD_VIGOR, { key = "timer_vigor_self", default = false })

function mod:OnCombatStart(delay)
    timerPortals:Start(46.5 - delay)
    warnPortalsSoon:Schedule(41.5 - delay)
end

mod:OnYell("portal", function(self)
    warnPortals:Show()
    timerPortalOpen:Start()
    timerPortals:Start()
    warnPortalsSoon:Schedule(41.5)
    if self.OnPortals then self:OnPortals() end
end)

mod:On("SPELL_CAST_START", LAY_WASTE, function(self)
    warnLayWaste:Show()
    specLayWaste:Show()
    timerLayWaste:Start()
end)

mod:On("SPELL_AURA_APPLIED", GUT_SPRAY, function(self, args)
    warnGutSpray:CombinedShow(0.4, args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", CORROSION, function(self, args)
    if (args.amount or 0) >= 3 then warnCorrosion:Show(args.destName, args.amount) end
end)

mod:On("SPELL_AURA_APPLIED", MANA_VOID, function(self, args)
    if args:IsPlayer() then specManaVoid:Show() end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_REFRESH", "SPELL_AURA_APPLIED_DOSE" }, EMERALD_VIGOR, function(self, args)
    if args:IsPlayer() then timerVigor:Start() end
end)

-- Registro de fallos
mod:AddFail("column", 70702)
mod:AddFail("manavoid", 71086)

-------------------------------------------------------------------------------
-- (2.9) Panel "Sueño Esmeralda": lo que necesita saber quien dirige Valithria, de un vistazo
--   * Vida de Valithria con su TENDENCIA (cuánto sube o baja cada 5 s): si baja, faltan sanadores fuera.
--   * Ciclo de portales: cuánto falta para los siguientes o cuánto les queda abiertos.
--   * Sanadores: quién está DENTRO del sueño (Estado de sueño), sus cargas de Vigor esmeralda (o Pesadillas
--     retorcidas en heroico) y lo que les queda; en amarillo los que se les acaba, ordenados por cargas.
-------------------------------------------------------------------------------
local L = C.L
local HEALER_BUFFS = { EMERALD_VIGOR, 71941 }
local DREAM_STATE = 70766
local VIGOR_DUR = 40
local buffs = {}      -- [nombre] = { name, spell, stacks, expires, duration }
local dreamers = {}   -- [nombre] = true mientras esta dentro del sueño
local hpLog = {}      -- { t, hp } de los ultimos segundos (tendencia)
local cycle = {}      -- nextAt (siguientes portales), openUntil (abiertos hasta)

local function BuffExpires(name, spellId)
    local unit = C.GroupUnitByName(name)
    local spell = C.SpellName(spellId)
    if unit and spell then
        local _, _, _, count, _, duration, expires = UnitBuff(unit, spell)
        if not expires then _, _, _, count, _, duration, expires = UnitDebuff(unit, spell) end
        if expires and expires > 0 then return expires, duration, count end
    end
    return GetTime() + VIGOR_DUR, VIGOR_DUR
end

local function Trend(hp, now)
    if not hp then return nil end
    local last = hpLog[#hpLog]
    if not last or now - last.t >= 1 then hpLog[#hpLog + 1] = { t = now, hp = hp } end
    while #hpLog > 1 and now - hpLog[1].t > 6 do table.remove(hpLog, 1) end
    local first = hpLog[1]
    if not first or now - first.t < 2 then return nil end
    return (hp - first.hp) / (now - first.t) * 5
end

local function ValLines(out, d, st)
    local now = GetTime()
    -- vida y tendencia
    if d.showHealth and st.hp then
        local tr = st.trend
        local trText = ""
        if tr then
            trText = (tr >= 0 and "|cff55ff55+" or "|cffff5555") .. string.format("%.1f", tr) .. "%|r  "
        end
        out[#out + 1] = { mod:GetName(), trText .. C.PanelUtil.PctColor(st.hp, 25, 60) .. string.format("%.0f%%", st.hp) .. "|r",
                          header = true, pct = st.hp / 100, barColor = (tr and tr < 0) and { 0.9, 0.3, 0.2 } or { 0.2, 0.8, 0.3 } }
    end
    -- portales
    if d.showPortals then
        if st.openUntil and st.openUntil > now then
            out[#out + 1] = { "|cff66ff99" .. L.VAL_PORTALS_OPEN .. "|r", C.PanelUtil.Time(st.openUntil - now),
                              icon = "Interface\\Icons\\Spell_Nature_WispSplode", pct = (st.openUntil - now) / 15, barColor = { 0.3, 1, 0.6 } }
        elseif st.nextAt and st.nextAt > now then
            local rem = st.nextAt - now
            out[#out + 1] = { L.VAL_PORTALS_NEXT, (rem < 6 and "|cffffcc33" or "") .. C.PanelUtil.Time(rem) .. (rem < 6 and "|r" or ""),
                              icon = "Interface\\Icons\\Spell_Nature_WispSplodeGreen", pct = 1 - rem / 46.5, barColor = { 0.4, 0.6, 1 } }
        end
    end
    -- sanadores: dentro del sueño primero, luego por cargas
    local list = {}
    for _, v in pairs(st.buffs) do if v.expires > now then list[#list + 1] = v end end
    for name in pairs(st.dreamers) do if not st.buffs[name] then list[#list + 1] = { name = name, stacks = 0 } end end
    table.sort(list, function(a, b)
        local ia, ib = st.dreamers[a.name] and 1 or 0, st.dreamers[b.name] and 1 or 0
        if ia ~= ib then return ia > ib end
        if (a.stacks or 0) ~= (b.stacks or 0) then return (a.stacks or 0) > (b.stacks or 0) end
        return a.name < b.name
    end)
    if #list > 0 then out[#out + 1] = { L.VAL_HEALERS, "", header = true } end
    for _, v in ipairs(list) do
        local r, g, b = C.PanelUtil.ClassColor(v.name)
        local inside = st.dreamers[v.name]
        local tag = inside and ("|cff66ff99" .. L.VAL_IN_DREAM .. "|r ") or ""
        local right
        if v.expires then
            local rem = v.expires - now
            local col = rem < d.warnBelow and "|cffffcc33" or "|cff55ff55"
            right = tag .. (v.stacks and v.stacks > 0 and ("x" .. v.stacks .. "  ") or "") .. col .. C.PanelUtil.Time(rem) .. "|r"
        else
            right = tag
        end
        out[#out + 1] = { v.name, right, r, g, b, icon = C.SpellIcon(v.spell or EMERALD_VIGOR),
                          pct = v.expires and (v.expires - now) / (v.duration or VIGOR_DUR) or 0,
                          barColor = (v.expires and v.expires - now < d.warnBelow) and { 1, 0.8, 0.2 } or { 0.25, 0.9, 0.45 } }
    end
end

-- (6.0) panel del jefe (antes: panel suelto "valithria")
local panelUpdate_valithria = function(out, d)
        local now = GetTime()
        local hp = mod:GetHealth(36789)
        ValLines(out, d, { hp = hp, trend = Trend(hp, now), buffs = buffs, dreamers = dreamers,
                           nextAt = cycle.nextAt, openUntil = cycle.openUntil })
    end
C.BossPanel(mod, C.L.PANEL_valithria, function(out) panelUpdate_valithria(out, d_valithria) end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_REFRESH", "SPELL_AURA_APPLIED_DOSE" }, HEALER_BUFFS, function(self, args)
    if not args.destName then return end
    local expires, duration, count = BuffExpires(args.destName, args.spellId or EMERALD_VIGOR)
    local v = buffs[args.destName] or { name = args.destName }
    buffs[args.destName] = v
    v.spell, v.expires, v.duration = args.spellId or EMERALD_VIGOR, expires, duration
    v.stacks = count or args.amount or v.stacks or 1
end)

mod:On("SPELL_AURA_REMOVED", HEALER_BUFFS, function(self, args)
    buffs[args.destName or ""] = nil
end)

mod:On("SPELL_AURA_APPLIED", DREAM_STATE, function(self, args)
    if args.destName then dreamers[args.destName] = true end
end)
mod:On("SPELL_AURA_REMOVED", DREAM_STATE, function(self, args)
    if args.destName then dreamers[args.destName] = nil end
end)

-- ciclo de portales para el panel (lo llama el grito "portal", los mismos tiempos que los temporizadores)
function mod:OnPortals()
    cycle.openUntil = GetTime() + 15
    cycle.nextAt = GetTime() + 46.5
end

local baseStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(buffs); wipe(dreamers); wipe(hpLog); wipe(cycle)
    cycle.nextAt = GetTime() + 46.5 - (delay or 0)
    baseStart(self, delay)
end

-------------------------------------------------------------------------------
-- (2.3) Oleadas de DBM: Supresores, Esqueleto llameante y Abominacion glotona (cada vez antes),
-- y barra con la vida de Valithria
-------------------------------------------------------------------------------
local SUPPRESSER, SKELETON, ABOM = 70935, 70933, 70922
local timerSuppr  = mod:NewTimer("adds", 57, SUPPRESSER, { key = "timer_adds_suppressers", text = function() return L.VAL_SUPPRESSERS end })
local timerSkel   = mod:NewTimer("adds", 50, SKELETON, { key = "timer_adds_skeleton", icon = "Interface\\Icons\\Spell_Fire_Fire" })
local timerAbom   = mod:NewTimer("adds", 50, ABOM, { key = "timer_adds_abom" })
local specSuppr   = mod:NewSpecial("switch", SUPPRESSER, { voice = "killmob", text = function() return L.VAL_SUPPRESSERS end })

-- (6.3) Llegadas medidas en el registro de UltimoWoW (10 combates). Cada oleada se corrige sola con la llegada real
-- del primero de su tipo (mod:OnAddSeen, desde UI\\Adds.lua); si nadie lo ve en 6 s, se da por llegada a su hora.
local WAVES = {
    [37863] = { first = 74, steps = { 58, 57, 50, 57 }, rest = 55, timer = timerSuppr, warn = true },
    [36791] = { first = 33, steps = { 59, 55, 50, 46, 40 }, rest = 35, timer = timerSkel },
    [37886] = { first = 29, steps = { 60, 56, 50, 47, 37 }, rest = 35, timer = timerAbom },
}
local function Expect(self, w, sec)
    w.timer:Stop()
    w.timer:Start(sec, w.n + 1)
    self:Unschedule(w.missed)
    self:Schedule(sec + 6, w.missed)
    if w.warn then
        self:Unschedule(w.alert)
        self:Schedule(math.max(0.1, sec - 3), w.alert)
    end
end
local function Arrived(self, w, late)
    w.n = w.n + 1
    w.last = GetTime() - late
    Expect(self, w, (w.steps[w.n] or w.rest) - late)
end
for _, w in pairs(WAVES) do
    w.missed = function(self) Arrived(self, w, 6) end
    w.alert = function() specSuppr:Show() end
end
function mod:OnAddSeen(cid)
    local w = WAVES[cid]
    if not w or not w.last or GetTime() - w.last < 25 then return end       -- de la misma oleada
    Arrived(self, w, 0)
end

local prevStart2 = mod.OnCombatStart
function mod:OnCombatStart(delay)
    prevStart2(self, delay)
    for _, w in pairs(WAVES) do
        w.n, w.last = 0, GetTime() - delay
        Expect(self, w, w.first - delay)
    end
end

C.EncounterBarPanel(mod, {  -- (6.0) barra de encuentro -> linea del panel del jefe
    key = "valithria", icon = "Spell_Nature_WispSplodeGreen",
    title = function() return L.EB_valithria end,
    help = function() return L.EB_valithria_HELP end,
    active = function() return mod.inCombat end,
    defaults = { width = 300, height = 22, colorLow = { 0.9, 0.15, 0.1 }, colorMid = { 1, 0.8, 0.1 },
                 colorHigh = { 0.2, 0.9, 0.3 }, icons = false, sub = false, point = { "CENTER", "CENTER", 0, 290 } },
    ticks = function() return { 0.5, 0.75 } end,
    update = function(s)
        local hp = mod:GetHealth(36789)
        if not hp then return false end
        s.value, s.max = hp, 100
        s.center = mod:GetName()
    end,
    sample = function(s, _, now)
        s.value, s.max = 30 + (now * 4) % 70, 100
        s.center = mod:GetName()
    end,
})

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(70873, { default = true, kind = "aura", key = "vigor", ids = { 70873, 71941 }, color = { 0.4, 0.75, 1 } })
mod:Circle(70766, { default = true, kind = "aura", key = "dream", ids = { 70766 }, color = { 0.6, 0.4, 1 } })
mod:Circle(70744, { default = true, kind = "aura", key = "acid", ids = { 70744, 71733, 72017, 72018 }, color = { 1, 0.35, 0.3 } })
mod:Circle(70633, { default = true, kind = "aura", key = "gutspray", ids = { 70633, 71283, 72025, 72026 }, color = { 1, 0.35, 0.3 } })
end)

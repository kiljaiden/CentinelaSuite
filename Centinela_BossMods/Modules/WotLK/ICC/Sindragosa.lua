-- Centinela 6: ICC_Sindragosa (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Sindragosa", "ICC", function()
local UnitDebuff, GetNumRaidMembers = C.API.UnitDebuff, C.API.GetNumRaidMembers
local L = C.L
local mod = C:NewMod("ICC_Sindragosa")
mod:SetInstance("ICC", "alaescarcha")
local d_sindragps = C.PanelSettings(mod, { showBeacons = true, showUnchained = true, showResults = true, warnSide = true, saySide = false, announce = false, icons = false, order = "log", startRight = false, p3Sides = true, printBacklash = true, stackWarn = 5, warnLayout = true, beaconKeep = 25, resultKeep = 30, width = 220, maxLines = 20, hideEmpty = false, point = { "RIGHT", "RIGHT", -260, 60 } },
    { p3Sides = function() return L.GPS_OPT_p3Sides end, startRight = function() return L.GPS_OPT_startRight end, saySide = function() return L.GPS_OPT_saySide end })

mod:SetBerserk(600)
mod:SetYells({
    enUS = {
        air    = "Your incursion ends here! None shall survive!",
        phase3 = "Now, feel my master's limitless power and despair!",
    },
    esES = {
        air    = "¡Aquí termina vuestra incursión! ¡Nadie sobrevivirá!",
        phase3 = "¡Ahora sentid el poder sin fin de mi maestro y desesperad!",
    },
})

local FROST_BEACON = 70126
local UNCHAINED    = 69762
local INSTABILITY  = 69766
local BACKLASH     = { 69770, 71044, 71045, 71046 }
local CHILLED      = 70106
local ICY_GRIP     = 70117
local BLISTERING   = { 70123, 71047, 71048, 71049 }
local ICE_TOMB     = 70157
local MYSTIC_BUFFET = 70127
local MYSTIC_BUFFET_IDS = { 70127, 70128, 72528, 72529, 72530 }
local FROST_BOMB   = 69845

local warnBeacon     = mod:NewAnnounce("target", FROST_BEACON)
local warnUnchained  = mod:NewAnnounce("target", UNCHAINED)
local warnTomb       = mod:NewAnnounce("target", ICE_TOMB)
local warnGrip       = mod:NewAnnounce("spell", ICY_GRIP)
local warnAir        = mod:NewAnnounce("custom", nil, { key = "warn_air", text = function() return C.L.AIR_PHASE end })
local warnPhase      = mod:NewAnnounce("phase")
local warnPhaseSoon  = mod:NewAnnounce("phasesoon")
local specBeacon     = mod:NewSpecial("you", FROST_BEACON)
local specUnchained  = mod:NewSpecial("stop", UNCHAINED)
local specInstability = mod:NewSpecial("stack", INSTABILITY)
local specChilled    = mod:NewSpecial("stack", CHILLED, { default = false })
local specBlistering = mod:NewSpecial("run", 70123)
local specBuffet     = mod:NewSpecial("stack", MYSTIC_BUFFET, { default = false })
local timerUnchained = mod:NewTimer("cd", 30, UNCHAINED)
local timerGrip      = mod:NewTimer("next", 67, ICY_GRIP)
local timerBlistering = mod:NewTimer("cast", 5, 70123)
local timerAir       = mod:NewTimer("next", 110, nil, { key = "timer_air", text = function() return C.L.AIR_PHASE end,
                                   icon = "Interface\\Icons\\Ability_Mount_Drake_Blue" })
local timerLanding   = mod:NewTimer("custom", 45, nil, { key = "timer_landing", text = function() return C.L.GROUND_PHASE end,
                                   icon = "Interface\\Icons\\Spell_Frost_FrostShock" })
local timerBreath = mod:NewTimer("next", 21, 69649)
local timerTail   = mod:NewTimer("cd", 23, 71077)
local timerBeaconP3 = mod:NewTimer("cd", 15, FROST_BEACON, { key = "timer_beacon_p3" })
local timerInstability = mod:NewTimer("active", 5, INSTABILITY, { key = "timer_instability", default = false })
local sayBeacon      = mod:NewSay(FROST_BEACON, { default = false })

-- Registro de fallos
mod:AddFail("blistering", 70123)
mod:AddFail("frostbomb", FROST_BOMB)
mod:AddFail("buffet", MYSTIC_BUFFET, { kind = "stack", min = 7 })
mod:AddFail("instability", INSTABILITY, { kind = "stack", min = 6 })
mod:AddFail("chilled", CHILLED, { kind = "stack", min = 6 })
mod:AddOption("fail_backlash", true, function() return string.format(L.OPT_FAIL, C.SpellName(69770)) end, "fails", 69770)

mod:OnHealth(36853, 38, function(self) warnPhaseSoon:Show(3) end)

-------------------------------------------------------------------------------
-- Sindra GPS: reparto de los marcados (Izquierda / Centro / Derecha) y Magia desencadenada
-------------------------------------------------------------------------------
local SIDE_COLOR = { L = "|cff55aaff", C = "|cffffdd44", R = "|cffff6655" }
local SIDE_RGB   = { L = { 0.33, 0.67, 1 }, C = { 1, 0.87, 0.27 }, R = { 1, 0.4, 0.33 } }
local SIDE_ORDER = { L = 1, C = 2, R = 3 }
local gps = { pending = {}, assigned = {}, wave = 0, p3count = 0, unchained = {}, stats = {}, results = {}, blasts = {} }
local function pd() return d_sindragps end
C.CircleSource(mod, "sindragps", 70126, { label = function() return C.SpellName(70126) .. " (Sindragosa)" end })
local function SideName(s) return L["GPS_SIDE_" .. s] end
local function SideTitle(s) return (SideName(s):gsub("^al ", ""):gsub("^a la ", ""):gsub("^%l", string.upper)) end   -- «la derecha» -> «Derecha»

-- Reparto por numero de marcados (igual que DBM con 2, 5 y 6 para que toda la banda vea lo mismo)
local function Distribution(n)
    if n <= 1 then return { "C" } end
    if n == 2 then return { "L", "R" } end
    if n == 3 then return { "L", "C", "R" } end
    if n == 4 then return { "L", "L", "R", "R" } end
    if n == 5 then return { "L", "L", "C", "R", "R" } end
    if n == 6 then return { "L", "L", "C", "C", "R", "R" } end
    local out = {}
    for i = 1, n do out[i] = (i <= n / 3) and "L" or ((i <= 2 * n / 3) and "C" or "R") end
    return out
end

local MIRROR = { L = "R", R = "L", C = "C" }

local function RaidIndex(name)
    for i = 1, GetNumRaidMembers() do
        if GetRaidRosterInfo(i) == name then return i end
    end
    return 99
end

local function ShowSide(side, count)
    local d = pd()
    if not d.warnSide or not true then return end
    local text = string.format(L.GPS_YOU, SideName(side))
    if count then text = "#" .. count .. " " .. text end
    C.ShowSpecialText(mod, SIDE_COLOR[side] .. text .. "|r", C.SpellIcon(FROST_BEACON), mod:PickSound(FROST_BEACON, "special"))
    if d.saySide and IsInInstance() then
        SendChatMessage(string.format(L.GPS_SAY, C.SpellName(FROST_BEACON), SideName(side)), "SAY")
    end
end

local function Announce(list)
    local d = pd()
    if not true then return end
    local lead = C:IsLeaderOrAssist() and GetNumRaidMembers() > 0
    if d.icons and lead then
        for i, a in ipairs(list) do if i <= 8 then SetRaidTarget(a.name, i) end end
    end
    if d.announce and lead then
        local by = { L = {}, C = {}, R = {} }
        for _, a in ipairs(list) do table.insert(by[a.side], a.name) end
        local parts = {}
        for _, s in ipairs(d.startRight and { "R", "C", "L" } or { "L", "C", "R" }) do
            if #by[s] > 0 then parts[#parts + 1] = SideTitle(s) .. ": " .. table.concat(by[s], ", ") end
        end
        SendChatMessage("Centinela GPS - " .. table.concat(parts, "  |  "), "RAID")
    end
end

-- Duracion restante de la Baliza de un jugador (si su unidad esta a la vista), o la normal
local function BeaconExpires(name)
    local unit = C.GroupUnitByName(name)
    local spell = C.SpellName(FROST_BEACON)
    if unit and spell then
        local _, _, _, _, _, duration, expires = UnitDebuff(unit, spell)
        if expires and expires > 0 then return expires, duration end
    end
    return GetTime() + 7, 7
end

-- Circulo con temporizador encima de cada marcado (color y nombre del lado)
local function MarkHeads(list)
    for _, a in ipairs(list) do
        local expires, duration = BeaconExpires(a.name)
        C.HeadMarks:Set("sindragps", a.name, { icon = FROST_BEACON, color = a.side and SIDE_RGB[a.side] or { 0.6, 0.85, 1 },
            label = a.side and SideTitle(a.side) or nil, expires = expires, duration = duration })
    end
end

-- Aviso en pantalla con el reparto: "Izquierda: A, B  -  Centro: C  -  Derecha: D, E"
local function ShowLayout(list)
    local d = pd()
    if not d.warnLayout or not true then return end
    local by = { L = {}, C = {}, R = {} }
    for _, a in ipairs(list) do if a.side then table.insert(by[a.side], C.ClassColorName(a.name)) end end
    local parts = {}
    for _, s in ipairs(d.startRight and { "R", "C", "L" } or { "L", "C", "R" }) do
        if #by[s] > 0 then parts[#parts + 1] = SIDE_COLOR[s] .. SideTitle(s) .. ":|r " .. table.concat(by[s], ", ") end
    end
    if #parts > 0 then C.ShowWarningText(mod, table.concat(parts, "  |cff888888-|r  "), C.SpellIcon(FROST_BEACON), { 1, 1, 1 }, mod:PickSound(FROST_BEACON, "normal")) end
end

local function AssignWave(self)
    local names = gps.pending
    gps.pending = {}
    if #names == 0 then return end
    local d = pd()
    if d.order == "name" then
        table.sort(names)
    elseif d.order == "roster" then
        table.sort(names, function(a, b) return RaidIndex(a) < RaidIndex(b) end)
    end
    local sides = Distribution(#names)
    gps.wave = gps.wave + 1
    gps.assigned = {}
    local me = UnitName("player")
    for i, n in ipairs(names) do
        local side = d.startRight and MIRROR[sides[i]] or sides[i]
        gps.assigned[#gps.assigned + 1] = { name = n, side = side, at = GetTime() }
        if n == me then ShowSide(side) end
    end
    Announce(gps.assigned)
    ShowLayout(gps.assigned)
    MarkHeads(gps.assigned)
end

local function AssignP3(self, name)
    local d = pd()
    gps.p3count = gps.p3count + 1
    local side
    if d.p3Sides then side = (gps.p3count % 2 == 1) and "L" or "R" end
    if side and d.startRight then side = MIRROR[side] end
    gps.assigned = { { name = name, side = side, at = GetTime(), count = gps.p3count } }
    MarkHeads(gps.assigned)
    if side then
        if name == UnitName("player") then ShowSide(side, gps.p3count) end
        Announce(gps.assigned)
    end
end

local function Stats(name)
    local s = gps.stats[name]
    if not s then
        s = { marks = 0, maxStacks = 0, explosions = 0, damage = 0, hits = 0 }
        gps.stats[name] = s
    end
    return s
end

-- Cierra una explosion de Inestabilidad: cargas acumuladas y dano total del Contragolpe
local function FinishBlast(self, name)
    local b = gps.blasts[name]
    if not b then return end
    gps.blasts[name] = nil
    local s = Stats(name)
    s.explosions = s.explosions + 1
    s.damage = s.damage + b.damage
    s.hits = s.hits + b.others
    table.insert(gps.results, 1, { name = name, stacks = b.stacks, damage = b.damage, others = b.others, at = GetTime() })
    if #gps.results > 8 then table.remove(gps.results) end
    if pd().printBacklash and true then
        C:Print(string.format(L.GPS_BACKLASH_MSG, C.ColorName(name), b.stacks, C.ShortNumber(b.damage), b.others))
    end
end

local function GPSLines(out, d, data)
    local now = GetTime()
    if d.showBeacons and #data.assigned > 0 and now - data.assigned[1].at < d.beaconKeep then
        local first = data.assigned[1]
        out[#out + 1] = { first.count and string.format(L.GPS_BEACON_N, first.count) or string.format(L.GPS_WAVE, data.wave), "", header = true }
        local list = {}
        for _, a in ipairs(data.assigned) do list[#list + 1] = a end
        table.sort(list, function(a, b)
            local sa, sb = SIDE_ORDER[a.side or "C"], SIDE_ORDER[b.side or "C"]
            if d.startRight then sa, sb = -sa, -sb end
            if sa ~= sb then return sa < sb end
            return a.name < b.name
        end)
        for _, a in ipairs(list) do
            local r, g, b = C.PanelUtil.ClassColor(a.name)
            out[#out + 1] = { a.name, a.side and (SIDE_COLOR[a.side] .. SideTitle(a.side) .. "|r") or "", r, g, b,
                              pct = a.side and 1 or nil, barColor = a.side and SIDE_RGB[a.side] or nil, icon = C.SpellIcon(FROST_BEACON) }
        end
    end
    if d.showUnchained then
        local list = {}
        for name, u in pairs(data.unchained) do
            if u.active or u.stacks > 0 then list[#list + 1] = { name = name, stacks = u.stacks, max = u.max } end
        end
        table.sort(list, function(a, b) if a.stacks ~= b.stacks then return a.stacks > b.stacks end return a.name < b.name end)
        if #list > 0 then out[#out + 1] = { C.SpellName(UNCHAINED), "", header = true } end
        for _, u in ipairs(list) do
            local r, g, b = C.PanelUtil.ClassColor(u.name)
            local col = u.stacks >= d.stackWarn and "|cffff4444" or (u.stacks > 0 and "|cffffcc33" or "|cff55ff55")
            out[#out + 1] = { u.name, col .. string.format(L.GPS_STACKS, u.stacks) .. "|r", r, g, b,
                              pct = u.stacks / 10, barColor = { 0.7, 0.4, 1 }, icon = C.SpellIcon(INSTABILITY) }
        end
    end
    if d.showResults then
        local shown = 0
        for _, res in ipairs(data.results) do
            if now - res.at < d.resultKeep then
                if shown == 0 then out[#out + 1] = { C.SpellName(69770), "", header = true } end
                shown = shown + 1
                local r, g, b = C.PanelUtil.ClassColor(res.name)
                out[#out + 1] = { res.name, string.format(L.GPS_RESULT, res.stacks, C.ShortNumber(res.damage)), r, g, b, icon = C.SpellIcon(69770) }
            end
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "sindragps")
local panelUpdate_sindragps = function(out, d) GPSLines(out, d, gps) end
C.BossPanel(mod, C.L.PANEL_sindragps, function(out) panelUpdate_sindragps(out, d_sindragps) end)

-- Cronometro: fase (tierra / aire / 3) y marcados
mod.phaseText = function(self)
    if self.p3 then return string.format(L.WARN_phase, "3") end
    return self.air and L.AIR_PHASE or L.GROUND_PHASE
end
mod:SetStopwatchInfo(function(self, out)
    local n, top = 0, 0
    for _, u in pairs(gps.unchained) do
        if u.active or u.stacks > 0 then n = n + 1; if u.stacks > top then top = u.stacks end end
    end
    if n > 0 then out[#out + 1] = string.format(L.GPS_SW_UNCHAINED, n, top) end
end)

-- Notas para el registro de fallos: cargas acumuladas y dano de cada marcado
function mod:OnFailReport(add)
    local list = {}
    for name, s in pairs(gps.stats) do list[#list + 1] = { name = name, s = s } end
    if #list == 0 then return end
    table.sort(list, function(a, b) if a.s.damage ~= b.s.damage then return a.s.damage > b.s.damage end return a.s.maxStacks > b.s.maxStacks end)
    local parts = {}
    for _, e in ipairs(list) do
        parts[#parts + 1] = string.format(L.GPS_NOTE_ENTRY, C.ColorName(e.name), e.s.marks, e.s.maxStacks, C.ShortNumber(e.s.damage), e.s.hits)
    end
    add("|cff66ccff" .. C.SpellName(UNCHAINED) .. ":|r " .. table.concat(parts, "; "))
end

-------------------------------------------------------------------------------
-- Encuentro
-------------------------------------------------------------------------------
local AirPhase
AirPhase = function(self, late)
    if not self:Throttle("air", 60) then return end
    late = type(late) == "number" and late or 0
    warnAir:Show()
    self.air = true
    self:Schedule(45 - late, function(s) s.air = false end)
    timerUnchained:Stop()
    timerGrip:Stop()
    timerBreath:Stop()
    timerTail:Stop()
    timerLanding:Start(45 - late)
    timerAir:Start(110 - late)
    -- (6.3) medido en el registro de UltimoWoW (17 combates)
    timerBreath:Start(51 - late)
    timerUnchained:Start(56 - late)
    timerTail:Start(63 - late)
    timerGrip:Start(79 - late)
end
-- Sin el grito en tu idioma: la primera tumba llega 6 s después de alzar el vuelo
mod:On("SPELL_CAST_START", 69712, function(self) if not self.p3 then AirPhase(self, 6) end end)

function mod:OnCombatStart(delay)
    self.p3, self.air = false, false
    C.HeadMarks:Clear("sindragps")
    gps.pending, gps.assigned, gps.wave, gps.p3count = {}, {}, 0, 0
    gps.unchained, gps.stats, gps.results, gps.blasts = {}, {}, {}, {}
    timerUnchained:Start(11 - delay)
    timerBreath:Start(9 - delay)
    timerTail:Start(20 - delay)
    timerGrip:Start(33 - delay)
    timerAir:Start(50 - delay)
end

mod:OnYell("air", AirPhase)

local function Phase3(self)
    if self.p3 then return end
    self.p3, self.air = true, false
    self.phase = 3
    warnPhase:Show(3)
    timerAir:Stop()
    timerLanding:Stop()
end

mod:OnYell("phase3", Phase3)

mod:On("SPELL_AURA_APPLIED", FROST_BEACON, function(self, args)
    warnBeacon:CombinedShow(0.4, args.destName)
    if self.p3 and self:Throttle("beaconp3", 5) then timerBeaconP3:Start() end
    if args:IsPlayer() then specBeacon:Show(); sayBeacon:Say() end
    -- Sin grito localizado: varias balizas a la vez en fase 1-2 = fase aerea
    if not self.p3 and not self:GetYell("air") then AirPhase(self) end
    -- GPS
    if self.p3 then
        AssignP3(self, args.destName)
    else
        gps.pending[#gps.pending + 1] = args.destName
        self:Unschedule(AssignWave)
        local max = self:IsDifficulty("h25") and 6 or (self:IsDifficulty("n25") and 5 or 2)
        if #gps.pending >= max then AssignWave(self) else self:Schedule(0.3, AssignWave) end
    end
end)

mod:On("SPELL_AURA_APPLIED", UNCHAINED, function(self, args)
    warnUnchained:CombinedShow(0.4, args.destName)
    if args:IsPlayer() then specUnchained:Show() end
    if self:Throttle("unchained", 5) then timerUnchained:Start() end
    local u = gps.unchained[args.destName]
    if not u then u = { stacks = 0, max = 0 }; gps.unchained[args.destName] = u end
    u.active = true
    local s = Stats(args.destName)
    s.marks = s.marks + 1
end)

mod:On("SPELL_AURA_REMOVED", UNCHAINED, function(self, args)
    local u = gps.unchained[args.destName]
    if u then u.active = false end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, INSTABILITY, function(self, args)
    local n = args.amount or 1
    local u = gps.unchained[args.destName]
    if not u then u = { stacks = 0, max = 0 }; gps.unchained[args.destName] = u end
    u.stacks = n
    if n > u.max then u.max = n end
    local s = Stats(args.destName)
    if n > s.maxStacks then s.maxStacks = n end
    if args:IsPlayer() then
        timerInstability:Start()
        if n >= 4 then specInstability:Show(n) end
    end
end)

-- Inestabilidad se acaba -> Contragolpe: dano = cargas acumuladas
mod:On("SPELL_AURA_REMOVED", INSTABILITY, function(self, args)
    local name = args.destName
    local u = gps.unchained[name]
    local stacks = u and u.stacks or 0
    if u then u.stacks, u.max = 0, 0 end
    if stacks <= 0 then return end
    gps.blasts[name] = gps.blasts[name] or { stacks = stacks, damage = 0, others = 0 }
    gps.lastBlast = name
    self:Schedule(1.5, FinishBlast, name)
end)

mod:On("SPELL_DAMAGE", BACKLASH, function(self, args)
    -- el Contragolpe lo lanza el propio marcado; si el registro lo atribuye a otro, se asigna a la ultima explosion
    local src = args.sourceName
    if not gps.blasts[src] then src = gps.lastBlast end
    local b = src and gps.blasts[src]
    if not b then return end
    b.damage = b.damage + (args.amount or 0)
    if args.destName ~= src then
        b.others = b.others + 1
        if self:GetOption("fail_backlash") then
            if C.Fails and C.Fails.Add then C.Fails:Add(self, src, "backlash", args.amount or 0, C.SpellName(69770), C.SpellIcon(69770), b.stacks) end
        end
    end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", CHILLED, function(self, args)
    if args:IsPlayer() and (args.amount or 0) >= 4 then specChilled:Show(args.amount) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", MYSTIC_BUFFET_IDS, function(self, args)
    if args:IsPlayer() and (args.amount or 0) >= 5 then specBuffet:Show(args.amount) end
end)

-- Primer Bufido mistico = fase 3 (independiente del idioma)
mod:On("SPELL_AURA_APPLIED", MYSTIC_BUFFET_IDS, Phase3)

mod:On("SPELL_CAST_SUCCESS", ICY_GRIP, function(self)
    warnGrip:Show()
    specBlistering:Show()
    timerBlistering:Start()
    timerGrip:Start()
end)

mod:On("SPELL_CAST_START", BLISTERING, function(self)
    timerBlistering:Start()
end)

mod:On("SPELL_AURA_APPLIED", ICE_TOMB, function(self, args)
    warnTomb:CombinedShow(0.4, args.destName)
    C.HeadMarks:Remove("sindragps", args.destName)
end)

mod:On("SPELL_AURA_REMOVED", FROST_BEACON, function(self, args)
    C.HeadMarks:Remove("sindragps", args.destName)
end)

function mod:OnCombatEnd() C.HeadMarks:Clear("sindragps") end

-------------------------------------------------------------------------------
-- (2.3) DBM: Aliento de escarcha (cada 22 s, tanque/sanadores) y Golpe con la cola (27 s)
-------------------------------------------------------------------------------
local BREATH = { 69649, 71056, 71057, 71058, 73061, 73062, 73063, 73064 }
local warnBreath  = mod:NewAnnounce("cast", 69649, { default = false })
mod:On("SPELL_CAST_START", BREATH, function(self) warnBreath:Show(); timerBreath:Start() end)
mod:On("SPELL_CAST_START", 71077, function(self) timerTail:Start() end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(70123, { default = false, kind = "cast", key = "cold", ids = { 70123, 71047, 71048, 71049 }, dur = 5, color = { 1, 0.75, 0.2 } })
mod:Circle(69649, { default = false, kind = "cast", key = "breath", ids = { 69649, 71056, 71057, 71058 }, dur = 1.5, color = { 1, 0.75, 0.2 } })
mod:Circle(69762, { default = true, kind = "aura", key = "magic", ids = { 69762 }, color = { 0.6, 0.4, 1 } })
mod:Circle(70127, { default = true, kind = "aura", key = "buffet", ids = { 70127, 72528, 72529, 72530 }, color = { 0.4, 0.75, 1 } })
mod:Circle(70106, { default = true, kind = "aura", key = "chilled", ids = { 70106 }, color = { 0.4, 0.75, 1 } })
end)

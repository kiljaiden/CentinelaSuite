--[[
    Centinela Damage Meter - motor de datos.

    Registro de combate de 3.3.5a (argumentos sueltos):
      timestamp, subevento, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, ...
    Todo se apunta a la vez en el segmento ACTUAL y en el TOTAL. Por evento no se crean tablas (solo la primera vez que
    aparece un jugador, hechizo u objetivo); el anillo de muertes y los escudos reutilizan sus tablas.

    Segmento = { name, boss, result, start, dur, date, zone, dmg, heal, abs, taken,
                 actors = { [guid] = actor }, en = { [enemigo] = daño }, deaths = { muerte, ... },
                 gr/grh/grm = gráfico (daño grupo / sanación grupo / tu daño por tramo), grStep = segundos por tramo }
    Actor    = { n = nombre, c = clase, spec = icono, dmg, heal, over, abs, taken, ff, pow, intr, disp, cd, death, act,
                 sp/hs/as/tk/ffs/pw/ints/dsp/cds = { [clave de hechizo] = registro }, tg/ht/at/tkf/fft = { [nombre] = n } }
    Registro = { t = total, h = golpes, c = críticos, ct = total crítico, mx = máximo, mn = mínimo, m = fallos,
                 o = sobresanación, pet = nombre de la mascota }
    Clave de hechizo: id (número); negativo si lo lanzó una mascota; 6603 = cuerpo a cuerpo; texto = daño del entorno.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local band = bit.band
local GetTime, UnitHealth, UnitHealthMax = GetTime, UnitHealth, UnitHealthMax
local pairs, ipairs, floor, tremove, tinsert = pairs, ipairs, math.floor, table.remove, table.insert

local AFF_MINE, AFF_GROUP = 0x00000001, 0x00000007
local REACT_FRIENDLY = 0x00000010
local TYPE_PLAYER, TYPE_PETS = 0x00000400, 0x00003000
local ACTIVE_GAP = 3.5
local MELEE = 6603
local GRAPH_MAX = 300

local current, total, data
local playerGUID, playerName
local petOwnerG, petOwnerN = {}, {}   -- guid de mascota/guardián -> guid / nombre del dueño
local specCache = {}                  -- guid -> icono de la rama
local recent = {}                     -- guid -> anillo con lo último que recibió (muertes)
local shields = {}                    -- guid -> lista de escudos activos
local shieldPool = {}
local idleTicks, graphAcc = 0, 0
local suiteBoss                       -- jefe en curso según la Suite (Boss Mods)

M.petOwnerG, M.specCache = petOwnerG, specCache

-------------------------------------------------------------------------------
-- Segmentos
-------------------------------------------------------------------------------
local function NewSegment(name)
    return { name = name, start = GetTime(), date = date("%H:%M"), zone = GetRealZoneText(),
             dmg = 0, heal = 0, abs = 0, taken = 0, actors = {}, en = {}, deaths = {},
             gr = {}, grh = {}, grm = {}, grStep = 1 }
end

function M:IsActive() return current ~= nil end
function M:Current() return current end

function M:Duration(seg)
    if not seg then return 0 end
    local now = GetTime()
    if seg == current then return now - seg.start end
    if seg == total then return (seg.dur or 0) + (current and (now - current.start) or 0) end
    return seg.dur or 0
end

-- key: "current" (en curso o, si no hay, el último), "total" o un número de la lista
function M:GetSegment(key)
    if not data then return nil end
    if key == "total" then return data.total end
    if key == "current" or key == nil then return current or data.history[1] end
    return data.history[tonumber(key) or 0]
end

function M:History() return data and data.history or {} end

-- Nombre de un segmento: el jefe o el enemigo que más daño recibió
function M:SegmentName(seg)
    if not seg then return "?" end
    if seg.boss then return seg.boss end
    if seg.name then return seg.name end
    local best, bv = nil, 0
    for name, v in pairs(seg.en) do if v > bv then best, bv = name, v end end
    return best or L["Combat"]
end

function M:SegmentLabel(key)
    if key == "total" then return L["Overall"] end
    if key == "current" or key == nil then
        if current then return L["Current"] end
        local seg = M:GetSegment("current")
        return seg and M:SegmentName(seg) or L["Current"]
    end
    local seg = M:GetSegment(key)
    return seg and M:SegmentName(seg) or "?"
end

-------------------------------------------------------------------------------
-- Jugadores, mascotas y registros
-------------------------------------------------------------------------------
local classCache = {}
local function ClassOf(guid, name)
    local c = classCache[guid]
    if c == nil then
        local _, cls = UnitClass(name)
        local kind = tonumber(string.sub(guid, 5, 5), 16)
        if not cls and GetPlayerInfoByGUID and kind and kind % 8 == 0 then
            local _, c2 = GetPlayerInfoByGUID(guid)
            cls = c2
        end
        c = cls or false
        classCache[guid] = c
    end
    return c or nil
end

local function Actor(seg, guid, name)
    local a = seg.actors[guid]
    if not a then
        a = { n = name, c = ClassOf(guid, name) }
        seg.actors[guid] = a
    end
    return a
end
M.Actor = Actor

local function Rec(tbl, key, amount, crit, pet)
    local s = tbl[key]
    if not s then
        s = { t = 0, h = 0 }
        if pet then s.pet = pet end
        tbl[key] = s
    end
    s.t = s.t + amount
    s.h = s.h + 1
    if crit then s.c = (s.c or 0) + 1; s.ct = (s.ct or 0) + amount end
    if not s.mx or amount > s.mx then s.mx = amount end
    if not s.mn or amount < s.mn then s.mn = amount end
    return s
end

local function Sub(a, field)
    local t = a[field]
    if not t then t = {}; a[field] = t end
    return t
end

local function Activity(a, now)
    local last = a._last
    if last then
        local gap = now - last
        if gap > 0 then a.act = (a.act or 0) + (gap < ACTIVE_GAP and gap or ACTIVE_GAP) end
    else
        a.act = a.act or 0
    end
    a._last = now
end

-- Jugador responsable: las mascotas y guardianes del grupo se suman a su dueño
local function Owner(guid, name, flags)
    if band(flags, TYPE_PLAYER) ~= 0 then return guid, name, nil end
    local og = petOwnerG[guid]
    if og then return og, petOwnerN[guid], name end
    if band(flags, AFF_MINE) ~= 0 and band(flags, TYPE_PETS) ~= 0 and playerGUID then return playerGUID, playerName, name end
    return guid, name, nil
end
M.Owner = Owner

function M:ScanPets()
    playerGUID, playerName = UnitGUID("player"), UnitName("player")
    local list = M:GroupUnits()
    for i = 1, #list do
        local u = list[i]
        local pu = M:PetUnit(u)
        local pg = pu and UnitGUID(pu)
        if pg then
            local og = UnitGUID(u)
            if og then petOwnerG[pg], petOwnerN[pg] = og, UnitName(u) end
        end
    end
    local mine = UnitGUID("pet")
    if mine and playerGUID then petOwnerG[mine], petOwnerN[mine] = playerGUID, playerName end
end

-------------------------------------------------------------------------------
-- Apuntes (se llaman una vez para el actual y otra para el total)
-------------------------------------------------------------------------------
local function AddDamage(seg, og, on, key, amount, crit, dstName, pet, now)
    local a = Actor(seg, og, on)
    a.dmg = (a.dmg or 0) + amount
    seg.dmg = seg.dmg + amount
    Rec(Sub(a, "sp"), key, amount, crit, pet)
    if dstName then
        local tg = Sub(a, "tg")
        tg[dstName] = (tg[dstName] or 0) + amount
        seg.en[dstName] = (seg.en[dstName] or 0) + amount
    end
    Activity(a, now)
end

local function AddMiss(seg, og, on, key, pet)
    local a = Actor(seg, og, on)
    local sp = Sub(a, "sp")
    local s = sp[key]
    if not s then s = { t = 0, h = 0 }; if pet then s.pet = pet end; sp[key] = s end
    s.m = (s.m or 0) + 1
end

local function AddTaken(seg, guid, name, key, amount, srcName)
    local a = Actor(seg, guid, name)
    a.taken = (a.taken or 0) + amount
    seg.taken = seg.taken + amount
    Rec(Sub(a, "tk"), key, amount)
    if srcName then
        local t = Sub(a, "tkf")
        t[srcName] = (t[srcName] or 0) + amount
    end
end

local function AddHeal(seg, og, on, key, eff, over, crit, dstName, pet, now)
    local a = Actor(seg, og, on)
    a.heal = (a.heal or 0) + eff
    seg.heal = seg.heal + eff
    if over > 0 then a.over = (a.over or 0) + over end
    local s = Rec(Sub(a, "hs"), key, eff, crit, pet)
    if over > 0 then s.o = (s.o or 0) + over end
    if dstName and eff > 0 then
        local t = Sub(a, "ht")
        t[dstName] = (t[dstName] or 0) + eff
    end
    Activity(a, now)
end

local function AddAbsorb(seg, og, on, key, amount, dstName, now)
    local a = Actor(seg, og, on)
    a.abs = (a.abs or 0) + amount
    seg.abs = seg.abs + amount
    Rec(Sub(a, "as"), key, amount)
    if dstName then
        local t = Sub(a, "at")
        t[dstName] = (t[dstName] or 0) + amount
    end
    Activity(a, now)
end

local function AddFF(seg, og, on, key, amount, dstName, pet)
    local a = Actor(seg, og, on)
    a.ff = (a.ff or 0) + amount
    Rec(Sub(a, "ffs"), key, amount, nil, pet)
    if dstName then
        local t = Sub(a, "fft")
        t[dstName] = (t[dstName] or 0) + amount
    end
end

local function AddCount(seg, guid, name, field, tbl, key)
    local a = Actor(seg, guid, name)
    a[field] = (a[field] or 0) + 1
    Rec(Sub(a, tbl), key, 1)
end

local function AddPower(seg, guid, name, key, amount, ptype)
    local a = Actor(seg, guid, name)
    if ptype == 0 then
        a.pow = (a.pow or 0) + amount
        Rec(Sub(a, "pw"), key, amount)
    else
        local t = Sub(a, "pwo")
        t[ptype] = (t[ptype] or 0) + amount
    end
end

-------------------------------------------------------------------------------
-- Absorciones de 3.3.5: el registro no dice de quién es el escudo que absorbió.
-- Se siguen los escudos puestos (SPELL_AURA_APPLIED/REFRESH/REMOVED) en cada jugador del grupo y lo absorbido
-- (campo «absorbed» del daño o *_MISSED con ABSORB) se apunta al escudo que el juego gasta primero
-- (orden por prioridad y luego el más antiguo), respetando las escuelas de custodias y antimagia.
-------------------------------------------------------------------------------
local function ShieldApplied(dG, id, data_, sG, sN, sF, now)
    local list = shields[dG]
    if not list then list = {}; shields[dG] = list end
    for i = 1, #list do
        local s = list[i]
        if s.d == data_ and s.sG == sG then s.removed = nil; s.at = now; return end
    end
    local s = tremove(shieldPool) or {}
    s.d, s.id, s.sG, s.sN, s.sF, s.at, s.removed = data_, id, sG, sN, sF, now, nil
    list[#list + 1] = s
end

local function ShieldRemoved(dG, data_, sG, now)
    local list = shields[dG]
    if not list then return end
    for i = 1, #list do
        local s = list[i]
        if s.d == data_ and s.sG == sG then s.removed = now; return end
    end
end

local function ClearShields(dG)
    local list = shields[dG]
    if not list then return end
    for i = #list, 1, -1 do shieldPool[#shieldPool + 1] = list[i]; list[i] = nil end
end

local function CleanShields(now)
    for _, list in pairs(shields) do
        for i = #list, 1, -1 do
            local s = list[i]
            if s.removed and now - s.removed > 1 then
                tremove(list, i)
                shieldPool[#shieldPool + 1] = s
            end
        end
    end
end

local function Absorbed(dG, dN, amount, school, now)
    local list = shields[dG]
    if not list or not current then return end
    local best
    for i = 1, #list do
        local s = list[i]
        if not s.removed or now - s.removed < 0.3 then
            local d = s.d
            local ok = true
            if d.school and band(school, d.school) ~= school then ok = false end
            if d.magic and school == 1 then ok = false end
            if ok and (not best or d.prio < best.d.prio or (d.prio == best.d.prio and s.at < best.at)) then best = s end
        end
    end
    if not best or best.d.ignore then return end
    local og, on = Owner(best.sG, best.sN, best.sF or 0)
    if not og or not on then return end
    AddAbsorb(current, og, on, best.id, amount, dN, now)
    AddAbsorb(total, og, on, best.id, amount, dN, now)
    M.dirty = true
end

-------------------------------------------------------------------------------
-- Registro de muertes: anillo con lo último que recibió cada jugador
-------------------------------------------------------------------------------
local function Remember(guid, name, amount, key, src, now)
    local max = M.db.deathEvents or 15
    local q = recent[guid]
    if not q then q = { n = 0 }; recent[guid] = q end
    local n = q.n % max + 1
    q.n = n
    local e = q[n]
    if not e then e = {}; q[n] = e end
    local hm = UnitHealthMax(name)
    e.t, e.a, e.k, e.s = now, amount, key, src
    e.hp = (hm and hm > 0) and floor(UnitHealth(name) / hm * 100 + 0.5) or nil
end

local function SaveDeath(guid, name, now)
    if not current then return end
    local max = M.db.deathEvents or 15
    local d = { n = name, c = ClassOf(guid, name), g = guid, at = now - current.start, time = date("%H:%M:%S"), log = {} }
    local q = recent[guid]
    if q then
        for i = 1, max do
            local e = q[(q.n + i - 1) % max + 1]
            if e and e.t and now - e.t < 30 then
                d.log[#d.log + 1] = { t = e.t - now, a = e.a, k = e.k, s = e.s, hp = e.hp }
                e.t = nil
            end
        end
    end
    local last = d.log[#d.log]
    if last and last.a < 0 then d.kb, d.kbs = last.k, last.s end
    for _, seg in ipairs({ current, total }) do
        local a = Actor(seg, guid, name)
        a.death = (a.death or 0) + 1
        local list = seg.deaths
        list[#list + 1] = d
        while #list > (seg == total and 60 or 40) do tremove(list, 1) end
    end
    M.dirty = true
end

-------------------------------------------------------------------------------
-- Inicio y fin de combate (por el grupo, no solo por ti)
-------------------------------------------------------------------------------
function M:StartSegment()
    if current or not M.db.enabled then return end
    current = NewSegment(nil)
    if not total then
        total = NewSegment(L["Overall"])
        total.dur = 0
        data.total = total
    end
    idleTicks, graphAcc = 0, 0
    M:ScanPets()
    if suiteBoss then current.boss = suiteBoss end
    M.dirty = true
    M:Fire("SEGMENT_START", current)
end

local function DropOldest(history, keep)
    while #history > keep do
        local drop = #history
        for i = #history, 1, -1 do if not history[i].boss then drop = i break end end
        tremove(history, drop)
    end
end

function M:EndSegment()
    if not current then return end
    local seg = current
    local now = GetTime()
    seg.dur = now - seg.start
    current = nil
    if total then total.dur = (total.dur or 0) + seg.dur end
    for _, a in pairs(seg.actors) do a._last = nil end
    if total then for _, a in pairs(total.actors) do a._last = nil end end
    if seg.boss and not seg.result then seg.result = "wipe" end
    seg.name = M:SegmentName(seg)
    local keep = (seg.dmg + seg.heal + seg.abs) > 0 and seg.dur >= 2 and (seg.boss or M.db.keepTrash)
    if keep then
        tinsert(data.history, 1, seg)
        DropOldest(data.history, math.max(1, M.db.maxSegments or 15))
    end
    -- el mapa de mascotas no crece sin fin
    local n = 0
    for _ in pairs(petOwnerG) do n = n + 1 end
    if n > 500 then
        for k in pairs(petOwnerG) do petOwnerG[k], petOwnerN[k] = nil, nil end
        M:ScanPets()
    end
    for k in pairs(recent) do recent[k] = nil end
    M.dirty = true
    M:Fire("SEGMENT_END", seg, keep)
end

-- Boss Mods de la Suite (opcional): su combate va en un segmento propio con el nombre del jefe
function M:EncounterStart(name)
    suiteBoss = name or L["Boss"]
    if current and not current.boss and (current.dmg + current.heal) > 0 then M:EndSegment() end
    if not current then M:StartSegment() end
    if current then current.boss = suiteBoss end
end

function M:EncounterEnd(name, victory)
    if current and current.boss and (current.boss == name or current.boss == suiteBoss) then
        current.result = victory and "kill" or "wipe"
    end
    suiteBoss = nil
end

function M:Reset()
    data.total = nil
    total = nil
    for i = #data.history, 1, -1 do data.history[i] = nil end
    for k in pairs(recent) do recent[k] = nil end
    local wasActive = current ~= nil
    current = nil
    if wasActive then M:StartSegment() end
    collectgarbage("collect")
    M.dirty = true
    M:Fire("RESET")
end

-- Borrar un segmento de la lista
function M:DeleteSegment(index)
    if data.history[index] then tremove(data.history, index) end
    M.dirty = true
    M:Fire("RESET")
end

-------------------------------------------------------------------------------
-- Detección de jefe sin la Suite: boss1..4 o un enemigo «worldboss» de los objetivos del grupo
-------------------------------------------------------------------------------
local function CheckBossUnit(u)
    if UnitExists(u) and UnitCanAttack("player", u) and not UnitIsDead(u) then
        if UnitClassification(u) == "worldboss" or string.sub(u, 1, 4) == "boss" then return UnitName(u) end
    end
    return nil
end

local function DetectBoss()
    for i = 1, 4 do
        local n = CheckBossUnit("boss" .. i)
        if n then return n end
    end
    local n = CheckBossUnit("target") or CheckBossUnit("focus")
    if n then return n end
    local list = M:GroupUnits()
    for i = 1, #list do
        n = CheckBossUnit(list[i] .. "target")
        if n then return n end
    end
    return nil
end

-------------------------------------------------------------------------------
-- Gráfico: tramos de daño del grupo, sanación del grupo y tu daño
-------------------------------------------------------------------------------
local function Squeeze(t)
    local n = #t
    local half = floor(n / 2)
    for i = 1, half do t[i] = t[2 * i - 1] + (t[2 * i] or 0) end
    for i = n, half + 1, -1 do t[i] = nil end
end

local function GraphSample(seg)
    local me = playerGUID and seg.actors[playerGUID]
    local d, h, m = seg.dmg, seg.heal + seg.abs, me and me.dmg or 0
    seg._ad = (seg._ad or 0) + d - (seg._pd or 0)
    seg._ah = (seg._ah or 0) + h - (seg._ph or 0)
    seg._am = (seg._am or 0) + m - (seg._pm or 0)
    seg._pd, seg._ph, seg._pm = d, h, m
    seg._an = (seg._an or 0) + 1
    if seg._an >= seg.grStep then
        local gr, grh, grm = seg.gr, seg.grh, seg.grm
        gr[#gr + 1], grh[#grh + 1], grm[#grm + 1] = seg._ad, seg._ah, seg._am
        seg._ad, seg._ah, seg._am, seg._an = 0, 0, 0, 0
        if #gr >= GRAPH_MAX then
            Squeeze(gr); Squeeze(grh); Squeeze(grm)
            seg.grStep = seg.grStep * 2
        end
    end
end

-------------------------------------------------------------------------------
-- Tic (0,5 s): fin de combate, jefe, gráfico y limpieza
-------------------------------------------------------------------------------
local bossTicks = 0
function M:Tick()
    local now = GetTime()
    if current then
        if M:GroupInCombat() then
            idleTicks = 0
        else
            idleTicks = idleTicks + 1
            if idleTicks >= 3 and not suiteBoss then M:EndSegment() end
        end
        if current then
            graphAcc = graphAcc + 1
            if graphAcc >= 2 then graphAcc = 0; GraphSample(current) end
            if not current.boss then
                bossTicks = bossTicks + 1
                if bossTicks >= 2 then
                    bossTicks = 0
                    local b = DetectBoss()
                    if b then current.boss = b; M.dirty = true end
                end
            end
        end
    end
    CleanShields(now)
end

-------------------------------------------------------------------------------
-- Registro de combate
-------------------------------------------------------------------------------
local DAMAGE = { SWING_DAMAGE = 1, RANGE_DAMAGE = 2, SPELL_DAMAGE = 2, SPELL_PERIODIC_DAMAGE = 2, DAMAGE_SHIELD = 2,
                 DAMAGE_SPLIT = 2, SPELL_BUILDING_DAMAGE = 2, ENVIRONMENTAL_DAMAGE = 3 }
local MISSED = { SWING_MISSED = 1, RANGE_MISSED = 2, SPELL_MISSED = 2, SPELL_PERIODIC_MISSED = 2, DAMAGE_SHIELD_MISSED = 2 }
local HEAL = { SPELL_HEAL = true, SPELL_PERIODIC_HEAL = true }
local ENERGIZE = { SPELL_ENERGIZE = true, SPELL_PERIODIC_ENERGIZE = true }

local specByName, shieldByName, cooldownNames

local function Spec(sG, sF, name)
    if name and not specCache[sG] and band(sF, TYPE_PLAYER) ~= 0 then
        local ic = specByName[name]
        if ic then specCache[sG] = ic end
    end
end

local function EnsureCombat()
    if current then return true end
    if not M:GroupInCombat() then return false end
    M:StartSegment()
    return current ~= nil
end

local function OnCombatLog(_, _, _, ev, sG, sN, sF, dG, dN, dF, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
    if not data or not M.db.enabled then return end
    sF, dF = sF or 0, dF or 0
    local srcG, dstG = band(sF, AFF_GROUP) ~= 0, band(dF, AFF_GROUP) ~= 0
    if not srcG and not dstG then return end

    local dk = DAMAGE[ev]
    if dk then
        local key, amount, crit, absorbed, school
        if dk == 1 then key, amount, school, absorbed, crit = MELEE, a1, 1, a6, a7
        elseif dk == 2 then key, amount, school, absorbed, crit = a1, a4, a3, a9, a10
        else key, amount, school, absorbed = a1, a2, a4, a7 end
        local now = GetTime()
        if dk == 2 then Spec(sG, sF, a2) end
        local friendlyDst = dstG and band(dF, REACT_FRIENDLY) ~= 0
        local playerDst = friendlyDst and band(dF, TYPE_PLAYER) ~= 0
        if friendlyDst then
            if not playerDst then return end
            if not EnsureCombat() then return end
            if absorbed and absorbed > 0 then Absorbed(dG, dN, absorbed, school or 1, now) end
            if not amount or amount <= 0 then return end
            if srcG and sG ~= dG and band(sF, TYPE_PLAYER + TYPE_PETS) ~= 0 then
                local og, on, pet = Owner(sG, sN, sF)
                if og and on and og ~= dG then
                    local k = pet and -key or key
                    if dk ~= 3 then
                        AddFF(current, og, on, k, amount, dN, pet)
                        AddFF(total, og, on, k, amount, dN, pet)
                    end
                end
            end
            if dN then
                AddTaken(current, dG, dN, key, amount, sN)
                AddTaken(total, dG, dN, key, amount, sN)
                Remember(dG, dN, -amount, key, sN, now)
            end
            M.dirty = true
        elseif srcG then
            if dk == 3 or not amount or amount <= 0 then return end
            if not EnsureCombat() then return end
            local og, on, pet = Owner(sG, sN, sF)
            if og and on then
                local k = pet and -key or key
                AddDamage(current, og, on, k, amount, crit, dN, pet, now)
                AddDamage(total, og, on, k, amount, crit, dN, pet, now)
                M.dirty = true
            end
        end
        return
    end

    local mk = MISSED[ev]
    if mk then
        local missType, amount, key
        if mk == 1 then key, missType, amount = MELEE, a1, a2 else key, missType, amount = a1, a4, a5 end
        local friendlyDst = dstG and band(dF, REACT_FRIENDLY) ~= 0
        if friendlyDst then
            if missType == "ABSORB" and amount and amount > 0 and band(dF, TYPE_PLAYER) ~= 0 and current then
                Absorbed(dG, dN, amount, (mk == 1) and 1 or (a3 or 1), GetTime())
            end
        elseif srcG and current then
            local og, on, pet = Owner(sG, sN, sF)
            if og and on then
                local k = pet and -key or key
                AddMiss(current, og, on, k, pet)
                AddMiss(total, og, on, k, pet)
            end
        end
        return
    end

    if HEAL[ev] then
        local amount, over, crit = a4 or 0, a5 or 0, a7
        local eff = amount - over
        if eff < 0 then eff = 0 end
        local friendlyDst = band(dF, REACT_FRIENDLY) ~= 0
        if srcG and friendlyDst and current then
            Spec(sG, sF, a2)
            local og, on, pet = Owner(sG, sN, sF)
            if og and on then
                local now = GetTime()
                local k = pet and -a1 or a1
                AddHeal(current, og, on, k, eff, over, crit, dN, pet, now)
                AddHeal(total, og, on, k, eff, over, crit, dN, pet, now)
                M.dirty = true
            end
        end
        if dstG and eff > 0 and dN and current and band(dF, TYPE_PLAYER) ~= 0 then
            Remember(dG, dN, eff, a1, sN, GetTime())
        end
        return
    end

    if ev == "SPELL_AURA_APPLIED" or ev == "SPELL_AURA_REFRESH" then
        local sh = shieldByName[a2]
        if sh and dstG then ShieldApplied(dG, a1, sh, sG, sN, sF, GetTime()) end
        if srcG then Spec(sG, sF, a2) end
        return
    elseif ev == "SPELL_AURA_REMOVED" then
        local sh = shieldByName[a2]
        if sh and dstG then ShieldRemoved(dG, sh, sG, GetTime()) end
        return
    elseif ev == "SPELL_SUMMON" then
        if srcG and dG then
            local og, on = Owner(sG, sN, sF)
            if og and on then petOwnerG[dG], petOwnerN[dG] = og, on end
        end
        return
    elseif ev == "UNIT_DIED" then
        if dstG and band(dF, TYPE_PLAYER) ~= 0 and dG and dN then
            if not (UnitIsFeignDeath and UnitIsFeignDeath(dN)) then SaveDeath(dG, dN, GetTime()) end
            ClearShields(dG)
        elseif current and current.boss and dN == current.boss then
            current.result = "kill"
        end
        return
    end

    if not current then return end
    if ENERGIZE[ev] then
        if dstG and band(dF, TYPE_PLAYER) ~= 0 and dN and (a4 or 0) > 0 then
            AddPower(current, dG, dN, a1, a4, a5)
            AddPower(total, dG, dN, a1, a4, a5)
        end
        return
    end
    if not srcG then return end

    if ev == "SPELL_CAST_SUCCESS" then
        Spec(sG, sF, a2)
        if band(sF, TYPE_PLAYER) ~= 0 and cooldownNames[a2] then
            AddCount(current, sG, sN, "cd", "cds", a1)
            AddCount(total, sG, sN, "cd", "cds", a1)
            M.dirty = true
        end
    elseif ev == "SPELL_INTERRUPT" then
        local og, on = Owner(sG, sN, sF)
        if og and on and a4 then
            AddCount(current, og, on, "intr", "ints", a4)
            AddCount(total, og, on, "intr", "ints", a4)
            M.dirty = true
        end
    elseif ev == "SPELL_DISPEL" or ev == "SPELL_STOLEN" then
        local og, on = Owner(sG, sN, sF)
        if og and on and a4 then
            AddCount(current, og, on, "disp", "dsp", a4)
            AddCount(total, og, on, "disp", "dsp", a4)
            M.dirty = true
        end
    end
end

-------------------------------------------------------------------------------
-- Eventos propios del medidor (para las ventanas)
-------------------------------------------------------------------------------
local callbacks = {}
function M:Listen(name, fn) callbacks[#callbacks + 1] = { name, fn } end
function M:Fire(name, ...)
    for i = 1, #callbacks do
        local c = callbacks[i]
        if c[1] == name then
            local ok, err = pcall(c[2], ...)
            if not ok then geterrorhandler()(err) end
        end
    end
end

-------------------------------------------------------------------------------
-- Guardado ligero: al salir se guardan solo los últimos N combates, sin campos de trabajo
-------------------------------------------------------------------------------
local RUNTIME = { "_ad", "_ah", "_am", "_pd", "_ph", "_pm", "_an" }
local DETAIL_MAPS = { "tg", "ht", "at", "tkf", "fft" }

local function CleanSegment(seg, light)
    for _, k in ipairs(RUNTIME) do seg[k] = nil end
    for _, a in pairs(seg.actors) do
        a._last = nil
        if light then for _, k in ipairs(DETAIL_MAPS) do a[k] = nil end end
    end
end

function M:CompactForSave()
    if not data then return end
    if current then M:EndSegment() end
    DropOldest(data.history, math.max(0, M.db.savedSegments or 5))
    for _, seg in ipairs(data.history) do CleanSegment(seg, false) end
    if data.total then
        if M.db.saveTotal then
            CleanSegment(data.total, true)
            local dl = data.total.deaths
            while #dl > 10 do tremove(dl, 1) end
        else
            data.total = nil
        end
    end
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local cleu = CreateFrame("Frame")

function M:InitData(store)
    data = store
    data.history = data.history or {}
    total = data.total
    if total then total.dur = total.dur or 0 end
    for _, seg in ipairs(data.history) do CleanSegment(seg, false) end
    specByName, shieldByName, cooldownNames = M.specByName, M.shieldByName, M.cooldownNames
    playerGUID, playerName = UnitGUID("player"), UnitName("player")
    cleu:SetScript("OnEvent", OnCombatLog)
    cleu:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    M:On("PLAYER_REGEN_DISABLED", function() if not current then M:StartSegment() end end)
    M:On("UNIT_PET", function() M:ScanPets() end)
    M:On("RAID_ROSTER_UPDATE", function() M:ScanPets() end)
    M:On("PARTY_MEMBERS_CHANGED", function() M:ScanPets() end)
    M:ScanPets()
end

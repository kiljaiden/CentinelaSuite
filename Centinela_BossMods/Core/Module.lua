--[[
    Centinela Boss Mods - API de modulos de jefe (la misma de la 5.0, mas los anadidos 6.0)

        C:DeclareMod("ICC_Marrowgar", "ICC", function()     -- se construye al entrar en la instancia
            local mod = C:NewMod("ICC_Marrowgar")
            mod:SetBerserk(600)
            local warnSpike  = mod:NewAnnounce("cast", 69057)
            local specFlame  = mod:NewSpecial("move", 69146)
            local timerSpike = mod:NewTimer("cd", 18, 69057)
            mod:Circle(69065, { kind = "aura" })
            mod:On("SPELL_CAST_START", { 69057, 70826 }, function(self, args) warnSpike:Show(); timerSpike:Start() end)
            function mod:OnCombatStart(delay) timerSpike:Start(15 - delay) end
        end)

    Ajustes por habilidad (idea de exBoss), guardados por jefe y por NOMBRE de hechizo (valen para todas las
    dificultades): db.mods[id].ab[nombre] = { off = true, name = "texto de barra", pre = seg, voice = false, circle = bool }
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L
local format = string.format

local Mod = {}
Mod.__index = Mod
C.ModPrototype = Mod
BM.Mod = Mod

C.mods = C.mods or {}         -- id -> mod
C.modList = C.modList or {}   -- orden de registro
C.activeMods = C.activeMods or {}
C.yellMods = {}               -- mods con gritos/emotes
C.passiveMods = {}            -- mods con mod.passive (morralla): reciben el registro de combate fuera de los encuentros

BM.declared = {}              -- [instancia] = { { id, fn }, ... }
BM.declaredById = {}
BM.built = {}                 -- [instancia] = true

-- Duracion de un temporizador de lanzamiento = tiempo de lanzamiento del hechizo (o "default")
C.CastTime = C.CastTime or function(spellId, default)
    return function()
        local t = select(7, GetSpellInfo(spellId))
        return (t and t > 0) and t / 1000 or (default or 3)
    end
end

-- Nombre de una habilidad (clave de sus ajustes): el del hechizo, o "#id"
local function SpellKey(id)
    if type(id) == "string" then return id end
    local n = id and GetSpellInfo(id)
    return n or ("#" .. tostring(id))
end
BM.SpellKey = SpellKey

-------------------------------------------------------------------------------
-- Creacion
-------------------------------------------------------------------------------
function C:NewMod(id, generic)
    local boss = C.DB.bosses[id]
    if not boss then error("Centinela: jefe desconocido '" .. tostring(id) .. "'", 2) end
    local old = C.mods[id]
    if old and not old.generic then
        if generic then return old end
        error("Centinela: modulo duplicado '" .. id .. "'", 2)
    end
    local inst = C.DB.instances[boss.instance]
    local mod = setmetatable({
        id = id, boss = boss, instance = boss.instance, instKey = boss.instance,
        generic = generic or false,
        options = {}, optionList = {},
        handlers = {}, yellHandlers = {}, emoteHandlers = {},
        healthTriggers = {},
        cidSet = C.ToSet(boss.mobs), killSet = C.ToSet(boss.killMobs or boss.mobs),
        killMode = boss.kill or "all", friendly = boss.friendly or false,
        detection = { combat = true, log = not boss.friendly, boss = true, health = false },
        health = {}, healthUnit = {}, dead = {}, counters = {},
        circles = {}, panels = {},
        L = C:NewLocaleTable({}),
        alt = inst and inst.alt,
    }, Mod)
    if old then
        for i, m in ipairs(C.modList) do if m == old then C.modList[i] = mod end end
        for i, m in ipairs(C.activeMods) do if m == old then C.activeMods[i] = mod end end
    else
        C.modList[#C.modList + 1] = mod
    end
    C.mods[id] = mod
    boss.mod = mod
    if not generic then C.lastModId = id end   -- fuentes de circulos y paneles registrados a continuacion son de este jefe
    if boss.trash then mod.detection = { combat = false, log = false, boss = false, health = false } end
    mod:AddOption("enabled", true, function() return L.OPT_MOD_ENABLED end, "general")
    return mod
end

-- Declaracion perezosa: el modulo se construye al entrar en su instancia (o al abrir su pagina)
function C:DeclareMod(id, instKey, build)
    if type(instKey) == "function" then build, instKey = instKey, nil end
    local boss = C.DB.bosses[id]
    instKey = instKey or (boss and boss.instance)
    if not instKey then error("Centinela: C:DeclareMod sin instancia para '" .. tostring(id) .. "'", 2) end
    BM.declared[instKey] = BM.declared[instKey] or {}
    table.insert(BM.declared[instKey], { id = id, fn = build })
    BM.declaredById[id] = instKey
    if BM.built[instKey] then BM:RunDeclared(instKey) end   -- instancia ya construida (archivo cargado tarde)
end

function BM:RunDeclared(instKey)
    local list = BM.declared[instKey]
    if not list then return end
    for _, d in ipairs(list) do
        if not d.done then
            d.done = true
            C.lastModId = d.id
            local ok, err = pcall(d.fn)
            if not ok then geterrorhandler()(err) end
            C.lastModId = nil
        end
    end
end

-- Construye los modulos de una instancia (los declarados y un generico para cada jefe sin modulo)
function BM:BuildInstance(instKey)
    if not instKey or BM.built[instKey] then return end
    BM.built[instKey] = true
    BM:RunDeclared(instKey)
    local inst = C.DB.instances[instKey]
    if inst then
        for _, boss in ipairs(inst.bosses) do
            if not C.mods[boss.id] then C:NewMod(boss.id, true) end
        end
    end
    C.lastModId = nil
end
function BM:BuildAll()
    for _, inst in ipairs(C.DB.instanceList) do BM:BuildInstance(inst.key) end
end
-- Compatibilidad con la 5.0
function C:LoadBossPack(inst) if inst then BM:BuildInstance(inst.key) else BM:BuildAll() end return true end
function C:CreateGenericMods() end

-- (3.6) Naxxramas y Onyxia existen dos veces: la actual y la de Classic (40)
function C:ClassicRaid()
    local mode = BM.db and BM.db.classicRaids or "auto"
    if mode ~= "auto" then return mode == "classic" end
    local _, kind, _, _, size = GetInstanceInfo()
    return kind == "raid" and size == 40
end

-- Modulo de una criatura (se construye su instancia si hace falta)
function C:ModByCID(cid)
    if not cid or cid == 0 then return nil end
    local id = C.DB.byCID[cid]
    local alt = C.DB.altByCID[cid]
    if alt and (not id or C:ClassicRaid()) then id = alt end
    if not id then return nil end
    local mod = C.mods[id]
    if not mod then
        BM:BuildInstance(C.DB.bosses[id].instance)
        mod = C.mods[id]
    end
    return mod
end
function C:WrongVersion(mod)
    local cid = mod.boss.mobs and mod.boss.mobs[1]
    if not cid or not C.DB.altByCID[cid] or not C.DB.byCID[cid] then return false end
    return (mod.alt ~= nil) ~= C:ClassicRaid()
end
function C:GetMod(id)
    if C.mods[id] then return C.mods[id] end
    local boss = C.DB.bosses[id]
    if boss then BM:BuildInstance(boss.instance) end
    return C.mods[id]
end

-- Instancia actual: clave de C.DB (por nombre del mapa, o por C.Secciones[clave].mapNames)
function BM:CurrentInstanceKey()
    local inside, kind = IsInInstance()
    if not inside or kind == "pvp" or kind == "arena" then return nil end
    local name, _, _, _, size = GetInstanceInfo()
    if not name then return nil end
    local classic = (kind == "raid" and size == 40) or (BM.db and BM.db.classicRaids == "classic")
    local found
    for _, i in ipairs(C.DB.instanceList) do
        local n = i.name
        local base1, base2 = n[1]:gsub(" %(Classic%)$", ""), n[2]:gsub(" %(Classic%)$", "")
        if base1 == name or base2 == name then
            if (i.alt ~= nil) == classic then return i.key end
            found = found or i.key
        end
    end
    if found then return found end
    for key, s in pairs(C.Secciones or {}) do
        for _, m in ipairs(s.mapNames or {}) do
            if m == name and C.DB.instances[key] then return key end
        end
    end
end

local function BuildHere()
    local key = BM:CurrentInstanceKey()
    if key then BM:BuildInstance(key) end
end
BM:On("PLAYER_ENTERING_WORLD", BuildHere)
BM:On("ZONE_CHANGED_NEW_AREA", BuildHere)

-------------------------------------------------------------------------------
-- Datos basicos
-------------------------------------------------------------------------------
function Mod:GetName() return C:Loc(self.boss.name) end
function Mod:IsEnabled() return BM.db and BM.db.enabled and self:GetOption("enabled") and true or false end
function Mod:SetLocale(data) self.L = C:NewLocaleTable(data) end
function Mod:SetDetection(tbl) for k, v in pairs(tbl) do self.detection[k] = v end end
function Mod:SetBerserk(sec)
    self.berserk = sec
    self.timerBerserk = self:NewTimer("berserk", 0, 26662)
end
-- Lineas propias del jefe (antes en el cronometro; ahora en su panel): func(self, out) anade textos a out
function Mod:SetStopwatchInfo(func) self.stopwatchInfo = func; self.wantsPanel = true end
-- Aplaza la deteccion de wipe (escenas en las que todo el grupo muere o sale de combate sin terminar el encuentro)
function Mod:HoldWipe(sec) self.holdWipeUntil = GetTime() + sec end
-- 6.0: instancia y seccion de la Ventana de banda/mazmorra
function Mod:SetInstance(instKey, sectionKey)
    if instKey then self.instKey = instKey end
    self.sectionKey = sectionKey
end
-- 6.0: panel de jefe pegado a sus barras, solo durante su combate. fn(out, ahora) rellena lineas:
--   out[#out+1] = { "izquierda", "derecha", r, g, b, icon =, pct = 0..1, header = bool, barColor = {r,g,b} }
--   (o una cadena suelta)
function Mod:NewPanel(title, fn)
    local p = { title = title, fn = fn, mod = self }
    self.panels[#self.panels + 1] = p
    self.wantsPanel = true
    return p
end

-- Fallo evitable para el registro de fallos (se compara por nombre de hechizo)
-- opts: kind "damage" (por defecto) | "aura" | "stack" | "swing"; min; cid; extraIds; text; default
function Mod:AddFail(key, spell, opts)
    opts = opts or {}
    self.failDefs = self.failDefs or {}
    local def = { key = key, spell = spell, kind = opts.kind or "damage", min = opts.min, cid = opts.cid,
                  extraIds = opts.extraIds, text = opts.text, optKey = "fail_" .. key }
    self.failDefs[#self.failDefs + 1] = def
    self:AddOption(def.optKey, opts.default, function()
        local name = def.text and (type(def.text) == "function" and def.text(self) or def.text) or C.SpellName(spell)
        if def.kind == "stack" then return format(L.OPT_FAIL_STACK, name, def.min or 1) end
        return format(L.OPT_FAIL, name)
    end, "fails", spell)
    return def
end

-- Objetivo real de un lanzamiento del jefe. callback(self, nombre, unidad)
function Mod:ScanBossTarget(cid, callback, interval, tries)
    interval, tries = interval or 0.03, tries or 15
    local n = 0
    local function Try()
        n = n + 1
        local boss = self:FindUnitByCID(cid)
        local tgt = boss and (boss .. "target")
        local name = tgt and UnitName(tgt)
        if name then
            local tanking = UnitDetailedThreatSituation and UnitDetailedThreatSituation(tgt, boss)
            if not tanking or n >= tries then callback(self, name, tgt) return end
        end
        if n < tries then self:Schedule(interval, Try) end
    end
    Try()
end

-- (6.6) Seguir la mirada del jefe durante "segundos". El registro no dice a quien lanza: el jefe se gira hacia su victima
-- y vuelve con el tanque. Vale como victima quien no lo esta tanqueando, o quien no era su objetivo antes de lanzar.
-- callback(self, nombre, unidad) se llama con cada victima nueva; "tanque" = true si al final solo se le vio mirar al tanque.
function Mod:WatchBossGaze(cid)          -- anota a quien mira cuando no esta lanzando nada
    local function Look(s)
        if not s.inCombat then return end
        local boss = s:FindUnitByCID(cid)
        if boss and not UnitCastingInfo(boss) then
            local name = UnitName(boss .. "target")
            if name then
                s.gaze = s.gaze or {}
                -- recien acabado un lanzamiento puede seguir mirando a la victima: solo vale quien lo tanquea
                if not s.gaze[cid] or UnitDetailedThreatSituation(boss .. "target", boss) then s.gaze[cid] = name end
            end
        end
        s:Schedule(0.3, Look)
    end
    self:Unschedule(Look); Look(self)
end
function Mod:ChaseBossTarget(cid, seconds, callback, tankToo)
    local before, limit, found, last = self.gaze and self.gaze[cid], GetTime() + seconds, nil, nil
    local function Try(s)
        local boss = s:FindUnitByCID(cid)
        local unit = boss and (boss .. "target")
        local name = unit and UnitName(unit)
        if name then
            local tanking = UnitDetailedThreatSituation and UnitDetailedThreatSituation(unit, boss)
            if (not tanking and (UnitIsPlayer(unit) or UnitInVehicle(unit))) or (before and name ~= before) then
                if name ~= found then found = name; callback(s, name, unit) end
            else last = name end
        end
        if GetTime() < limit then s:Schedule(0.02, Try)
        elseif not found and last and tankToo then callback(s, last, unit) end
    end
    Try(self)
end

-------------------------------------------------------------------------------
-- Opciones
-------------------------------------------------------------------------------
function Mod:AddOption(key, default, labelFunc, group, spellId)
    if self.options[key] then return self.options[key] end
    local o = { key = key, default = (default ~= false), label = labelFunc, group = group, spellId = spellId }
    if type(default) == "function" then o.default = default end
    self.options[key] = o
    self.optionList[#self.optionList + 1] = o
    return o
end

function Mod:DB(create)
    local all = BM.db and BM.db.mods
    if not all then return nil end
    local t = all[self.id]
    if not t and create then t = {}; all[self.id] = t end
    return t
end

function Mod:GetOption(key)
    local db = self:DB()
    if db and db[key] ~= nil then return db[key] end
    local o = self.options[key]
    if not o then return true end
    if type(o.default) == "function" then return o.default() and true or false end
    return o.default
end

function Mod:SetOption(key, value) self:DB(true)[key] = value end

-- Ajustes de una habilidad (o nil). create = crear la tabla
function Mod:Ability(spellId, create)
    if not spellId then return nil end
    local db = self:DB(create)
    if not db then return nil end
    if not db.ab and create then db.ab = {} end
    local ab = db.ab and db.ab[SpellKey(spellId)]
    if not ab and create then ab = {}; db.ab[SpellKey(spellId)] = ab end
    return ab
end
function Mod:AbilityOff(spellId)
    local ab = self:Ability(spellId)
    return ab and ab.off or false
end
function Mod:SetAbility(spellId, key, value)
    self:Ability(spellId, true)[key] = value
end

-------------------------------------------------------------------------------
-- Sonidos del jefe (como en la 5.0): db.mods[id].snd = { off, noVoice, noCount, normal, special, spells = {} }
-------------------------------------------------------------------------------
function Mod:GetSound(key)
    local db = self:DB()
    return db and db.snd and db.snd[key]
end
function Mod:SetSound(key, value)
    local db = self:DB(true)
    db.snd = db.snd or {}
    db.snd[key] = value
end
function Mod:ResetSounds() local db = self:DB(); if db then db.snd = nil end end
function Mod:GetSpellSound(spellId)
    local t = spellId and self:GetSound("spells")
    return t and t[SpellKey(spellId)]
end
function Mod:SetSpellSound(spellId, sound)
    if not spellId then return end
    local t = self:GetSound("spells") or {}
    t[SpellKey(spellId)] = sound
    self:SetSound("spells", t)
end
function Mod:PickSound(spellId, kind, voiced, own)
    if self:GetSound("off") then return "none" end
    return self:GetSpellSound(spellId) or (voiced and "none") or self:GetSound(kind) or own
end

-------------------------------------------------------------------------------
-- Dificultad
-------------------------------------------------------------------------------
function Mod:GetDifficulty() return self.difficulty or BM:GetDifficulty() end
function Mod:IsHeroic() return self:GetDifficulty().heroic end
function Mod:IsMythic() return false end
function Mod:IsNormal() return not self:GetDifficulty().heroic end
function Mod:Is25() return self:GetDifficulty().size == 25 end
function Mod:Is10() return self:GetDifficulty().size == 10 end
function Mod:IsDifficulty(key) return self:GetDifficulty().key == key end
function Mod:IsDiff(...)
    local k = self:GetDifficulty().key
    for i = 1, select("#", ...) do if select(i, ...) == k then return true end end
    return false
end
Mod.Is = Mod.IsDiff

-------------------------------------------------------------------------------
-- Programacion ligada al modulo (se cancela al terminar el combate)
-------------------------------------------------------------------------------
function Mod:Schedule(delay, func, ...) return BM:Schedule(delay, func, self, self, ...) end
function Mod:Unschedule(func) BM:UnscheduleOwner(self, func) end
function Mod:Throttle(key, sec)
    self.throttles = self.throttles or {}
    local now = GetTime()
    if self.throttles[key] and now - self.throttles[key] < sec then return false end
    self.throttles[key] = now
    return true
end
function Mod:Count(key, reset)
    if reset then self.counters[key] = 0 return 0 end
    self.counters[key] = (self.counters[key] or 0) + 1
    return self.counters[key]
end

local function UnitIsCID(u, cid) return UnitExists(u) and C.GetCID(UnitGUID(u)) == cid end
function Mod:FindUnitByCID(cid)
    local unit = cid and self.healthUnit[cid]
    if unit and UnitIsCID(unit, cid) then return unit end
    for _, u in ipairs(BM.SCAN_UNITS) do if UnitIsCID(u, cid) then self.healthUnit[cid] = u; return u end end
    for _, u in ipairs(BM.groupTargets) do if UnitIsCID(u, cid) then self.healthUnit[cid] = u; return u end end
    for _, u in ipairs(C.plateUnits or {}) do if UnitIsCID(u, cid) then self.healthUnit[cid] = u; return u end end
end
function Mod:GetBossTarget(cid)
    local u = self:FindUnitByCID(cid)
    return u and UnitName(u .. "target")
end

-------------------------------------------------------------------------------
-- Registro de eventos
-------------------------------------------------------------------------------
-- mod:On("SPELL_AURA_APPLIED", {ids} | id | nil, function(self, args) ... end); events puede ser una tabla
function Mod:On(events, ids, handler)
    if type(events) ~= "table" then events = { events } end
    local set = C.ToSet(ids)
    for _, ev in ipairs(events) do
        self.handlers[ev] = self.handlers[ev] or {}
        table.insert(self.handlers[ev], { ids = set, fn = handler })
    end
end

function Mod:SetYells(data)
    self.yells = data
    for _, m in ipairs(C.yellMods) do if m == self then return end end
    C.yellMods[#C.yellMods + 1] = self
end
function Mod:GetYell(key)
    if key:sub(1, 6) == "spell:" or key:lower():sub(1, 9) == "interface" then return key end
    if not self.yells then return nil end
    local loc = C.clientLocale
    local t = self.yells[loc] or ((loc == "esMX" or loc == "esES") and (self.yells.esES or self.yells.esMX)) or nil
    if t and t[key] then return t[key] end
    return self.yells.enUS and self.yells.enUS[key]      -- sin traducir: el original (nombres propios, servidores en ingles)
end
function Mod:OnYell(key, handler) self.yellHandlers[key] = handler end
function Mod:OnEmote(key, handler) self.emoteHandlers[key] = handler end
function Mod:SetPullYell(key) self.pullYell = key end
function Mod:SetKillYell(...) self.killYells = { ... } end
function Mod:OnHealth(cid, pct, handler) table.insert(self.healthTriggers, { cid = cid, pct = pct, fn = handler }) end
function Mod:GetHealth(cid) return self.health[cid] end

-------------------------------------------------------------------------------
-- Avisos normales
-------------------------------------------------------------------------------
local Warning = {}
Warning.__index = Warning
BM.Warning = Warning

C.WarnColors = {
    spell = { 1, 0.85, 0.25 }, cast = { 1, 0.6, 0.1 }, soon = { 0.4, 0.8, 1 },
    target = { 1, 0.4, 0.4 }, stack = { 1, 0.5, 0.2 }, count = { 1, 0.85, 0.25 },
    phase = { 0.3, 1, 0.4 }, phasesoon = { 0.4, 0.8, 1 }, adds = { 0.9, 0.5, 1 },
    ended = { 0.6, 0.9, 0.6 }, custom = { 1, 1, 1 },
}

-- kinds: spell, cast, soon, target, stack, count, phase, phasesoon, adds, ended, custom
-- opts: text (cadena|funcion), key, default (bool|funcion, p. ej. C.RoleFilter("tank")), sound, color, voice
function Mod:NewAnnounce(kind, spellId, opts)
    opts = opts or {}
    local w = setmetatable({ mod = self, kind = kind, spellId = spellId, opts = opts,
                             color = opts.color or C.WarnColors[kind] or C.WarnColors.custom, names = {} }, Warning)
    w.key = opts.key or ("warn_" .. kind .. "_" .. tostring(spellId or 0))
    w.option = self:AddOption(w.key, opts.default, function()
        return format(NS.LOpt("OPT_WARN_" .. kind) or "%s", w:GetSpellText())
    end, "announce", spellId)
    return w
end

function Warning:GetSpellText()
    local t = self.opts.text
    if type(t) == "function" then return t(self.mod) end
    if t then return t end
    return C.SpellName(self.spellId)
end

-- Convivencia con DBM: si DBM lleva un modulo en combate, Centinela calla avisos, especiales, barras y /decir
function C:DBMCovers()
    if not (BM.db and BM.db.external.dbmCoexist) then return false end
    local dbm = _G.DBM
    if not (dbm and dbm.Mods) then return false end
    for _, m in ipairs(dbm.Mods) do if m.inCombat then return true end end
    return false
end

function Warning:IsEnabled()
    local mod = self.mod
    return mod:IsEnabled() and mod:GetOption(self.key) and not mod:AbilityOff(self.spellId) and not C:DBMCovers()
end

function Warning:Format(...)
    local tpl = NS.LOpt("WARN_" .. self.kind) or "%s"
    if self.kind == "phase" or self.kind == "phasesoon" then
        return format(tpl, tostring((...) or ""))
    elseif self.kind == "target" then
        return format(tpl, self:GetSpellText(), C.ClassColorName((...)))
    elseif self.kind == "stack" then
        local name, amount = ...
        return format(tpl, self:GetSpellText(), C.ClassColorName(name), amount or 1)
    elseif self.kind == "count" then
        return format(tpl, self:GetSpellText(), (...) or 1)
    end
    return format(tpl, self:GetSpellText())
end

function Warning:Show(...)
    if not self:IsEnabled() then return end
    local text = self:Format(...)
    local voiced = BM.Voice and BM.Voice:ForAnnounce(self, (...))
    BM.Warnings:Show(text, C.SpellIcon(self.spellId), self.color, self.mod:PickSound(self.spellId, "normal", voiced, self.opts.sound))
    BM:Fire("CENTINELA_WARNING", self.kind, self.spellId, C.StripCodes(text), self.mod.id)
end

-- Agrupa objetivos durante "delay" s y los muestra juntos: "Espora en >A, B, C<"
function Warning:CombinedShow(delay, name)
    if not self:IsEnabled() then return end
    self.names[#self.names + 1] = C.ClassColorName(name)
    if self.pending then return end
    self.pending = self.mod:Schedule(delay or 0.3, function()
        local text = format(L.WARN_target, self:GetSpellText(), table.concat(self.names, ", "))
        wipe(self.names)
        self.pending = nil
        local voiced = BM.Voice and BM.Voice:ForAnnounce(self)
        BM.Warnings:Show(text, C.SpellIcon(self.spellId), self.color, self.mod:PickSound(self.spellId, "normal", voiced, self.opts.sound))
        BM:Fire("CENTINELA_WARNING", self.kind, self.spellId, C.StripCodes(text), self.mod.id)
    end)
end

function Warning:Schedule(delay, ...)
    self:Cancel()
    self.task = self.mod:Schedule(delay, function(_, ...) self.task = nil; self:Show(...) end, ...)
end
function Warning:Cancel()
    if self.task then BM:Unschedule(self.task); self.task = nil end
end

-------------------------------------------------------------------------------
-- Avisos especiales (grandes, con sonido, voz y destello)
-------------------------------------------------------------------------------
local Special = {}
Special.__index = Special
BM.Special = Special

-- kinds: you, near, move, run, interrupt, dispel, switch, taunt, spell, stack, spread, stop, soak, custom
function Mod:NewSpecial(kind, spellId, opts)
    opts = opts or {}
    local s = setmetatable({ mod = self, kind = kind, spellId = spellId, opts = opts }, Special)
    s.key = opts.key or ("spec_" .. kind .. "_" .. tostring(spellId or 0))
    s.option = self:AddOption(s.key, opts.default, function()
        return format(NS.LOpt("OPT_SPEC_" .. kind) or "%s", s:GetSpellText())
    end, "special", spellId)
    return s
end
Special.GetSpellText = Warning.GetSpellText
function Special:IsEnabled()
    return Warning.IsEnabled(self) and BM.db.warn.specials
end

function Special:Show(...)
    if not self:IsEnabled() then return end
    local tpl = NS.LOpt("SPEC_" .. self.kind) or "%s"
    local text
    if self.kind == "interrupt" or self.kind == "dispel" or self.kind == "taunt" then
        text = format(tpl, self:GetSpellText(), C.ClassColorName((...)))
    elseif self.kind == "stack" then
        text = format(tpl, self:GetSpellText(), (...) or 1)
    else
        text = format(tpl, self:GetSpellText())
    end
    if not self.mod:Throttle(self.key, self.opts.throttle or 1.5) then return end
    local voiced = BM.Voice and BM.Voice:ForSpecial(self)
    BM.Warnings:ShowSpecial(text, C.SpellIcon(self.spellId), self.mod:PickSound(self.spellId, "special", voiced, self.opts.sound))
    BM:Fire("CENTINELA_SPECIAL", self.kind, self.spellId, C.StripCodes(text), self.mod.id)
end
function Special:Schedule(delay, ...)
    self.mod:Schedule(delay, function(_, ...) self:Show(...) end, ...)
end

-------------------------------------------------------------------------------
-- Temporizadores (barras)
-------------------------------------------------------------------------------
local Timer = {}
Timer.__index = Timer
BM.Timer = Timer

-- kinds: cd, next, cast, active, target, phase, adds, berserk, custom. duration: numero o function(mod)
-- opts: key, default, text, icon, color, countdown (cuenta atras hablada)
function Mod:NewTimer(kind, duration, spellId, opts)
    opts = opts or {}
    local t = setmetatable({ mod = self, kind = kind, duration = duration, spellId = spellId, opts = opts }, Timer)
    t.key = opts.key or ("timer_" .. kind .. "_" .. tostring(spellId or 0))
    t.option = self:AddOption(t.key, opts.default, function()
        return format(NS.LOpt("OPT_TIMER_" .. kind) or "%s", t:GetSpellText())
    end, "timer", spellId)
    return t
end
Timer.GetSpellText = Warning.GetSpellText
Timer.IsEnabled = Warning.IsEnabled

function Timer:GetBarId(extra) return self.mod.id .. ":" .. self.key .. ":" .. tostring(extra or "") end
function Timer:GetDuration()
    local d = self.duration
    if type(d) == "function" then d = d(self.mod) end
    return d or 0
end

-- timer:Start([duracion], [extra])  extra = nombre de objetivo o numero de contador
function Timer:Start(duration, extra)
    if not self:IsEnabled() then return end
    duration = duration or self:GetDuration()
    if not duration or duration <= 0 then return end
    local ab = self.mod:Ability(self.spellId)
    local spellText = (ab and ab.name and ab.name ~= "") and ab.name or self:GetSpellText()
    local tpl = NS.LOpt("TIMER_" .. self.kind) or "%s"
    local text
    if ab and ab.name and ab.name ~= "" then
        text = ab.name
        if extra then text = text .. " (" .. tostring(extra) .. ")" end
    elseif self.kind == "target" then
        text = format(tpl, spellText, extra or "")
    else
        text = format(tpl, spellText)
        if extra and self.kind ~= "berserk" and self.kind ~= "phase" then text = text .. " (" .. tostring(extra) .. ")" end
    end
    local id = self:GetBarId(extra)
    local bar = BM.Bars:Start(id, text, duration, C.SpellIcon(self.spellId) or self.opts.icon, self.opts.color or self.kind, self.mod)
    if bar then
        bar.spellId, bar.kind, bar.countdown, bar.lastCount = self.spellId, self.kind, self.opts.countdown, nil
        bar.pre, bar.preDone = ab and tonumber(ab.pre) or nil, nil
        bar.preText = spellText
    end
    BM:Fire("CENTINELA_TIMER_START", id, C.StripCodes(text), duration, self.spellId, self.kind, self.mod.id)
end

function Timer:Stop(extra)
    BM:Fire("CENTINELA_TIMER_STOP", extra == nil and (self.mod.id .. ":" .. self.key .. ":") or self:GetBarId(extra), self.spellId)
    if extra == nil then BM.Bars:StopPrefix(self.mod.id .. ":" .. self.key .. ":")
    else BM.Bars:Stop(self:GetBarId(extra)) end
end
function Timer:GetRemaining(extra) return BM.Bars:GetRemaining(self:GetBarId(extra)) end
function Timer:IsStarted(extra) return self:GetRemaining(extra) > 0 end
function Timer:AddTime(sec, extra) BM.Bars:AddTime(self:GetBarId(extra), sec) end

-------------------------------------------------------------------------------
-- /decir y /gritar "X sobre mi!"
-------------------------------------------------------------------------------
local SayYell = {}
SayYell.__index = SayYell

function Mod:NewSay(spellId, opts)
    opts = opts or {}
    local y = setmetatable({ mod = self, spellId = spellId, opts = opts, channel = opts.channel or "SAY" }, SayYell)
    y.key = opts.key or ("say_" .. tostring(spellId))
    self:AddOption(y.key, opts.default, function() return format(L.OPT_SAY, y:GetSpellText()) end, "say", spellId)
    return y
end
function Mod:NewYell(spellId, opts)
    opts = opts or {}
    opts.channel = "YELL"
    opts.key = opts.key or ("yell_" .. tostring(spellId))
    return self:NewSay(spellId, opts)
end
SayYell.GetSpellText = Warning.GetSpellText
SayYell.IsEnabled = Warning.IsEnabled

function C:FormatSay(spellName)
    local tpl = (BM.db and BM.db.sayTemplate ~= "" and BM.db.sayTemplate) or L.SAY_ON_ME
    if not tpl:find("%s", 1, true) then tpl = tpl .. " (%s)" end
    tpl = tpl:gsub("%%n", (UnitName("player") or ""))
    local ok, text = pcall(format, tpl, spellName or "")
    return ok and text or format(L.SAY_ON_ME, spellName or "")
end

function SayYell:Say()
    if not self:IsEnabled() or not BM.db.sayYells then return end
    if not IsInInstance() then return end
    if not self.mod:Throttle(self.key, 3) then return end
    SendChatMessage(C:FormatSay(C.SpellName(self.spellId)), self.channel)
end
SayYell.Yell = SayYell.Say
SayYell.Show = SayYell.Say

-------------------------------------------------------------------------------
-- 6.0: circulos automaticos de una habilidad. El interruptor «Circulo» vive en la ficha de la habilidad.
--   kind "aura"  : mientras el jugador tenga el perjuicio (aplicado / quitado)
--   kind "cast"  : al lanzarlo el jefe, sobre su objetivo (destino del lanzamiento o el objetivo del jefe)
--   kind "after" : cuando el efecto le alcanza (dano, invocacion o lanzamiento terminado), durante opts.duration
--   kind "manual": sin marcas automaticas; el modulo marca por su cuenta (C.CircleSource) y solo usa el interruptor
-- opts: default (true), duration, color, label, cid (jefe que lanza, para "cast" sin destino)
-------------------------------------------------------------------------------
function Mod:Circle(spellId, opts)
    opts = opts or {}
    local first = type(spellId) == "table" and spellId[1] or spellId
    local key = "mod:" .. self.id .. ":" .. tostring(first)
    local c = { spellId = first, ids = type(spellId) == "table" and spellId or nil, kind = opts.kind or "aura",
                default = opts.default ~= false, duration = opts.duration, color = opts.color, label = opts.label,
                cid = opts.cid, source = key, mod = self }
    self.circles[#self.circles + 1] = c
    BM.HeadMarks:RegisterSource(key, { label = function() return C.SpellName(first) end, icon = first, boss = self.id,
                                       auto = true, circle = c })
    local mod = self
    local name
    local function Match(args)
        if c.ids then for _, id in ipairs(c.ids) do if args.spellId == id then return true end end end
        if args.spellId == first then return true end
        name = name or GetSpellInfo(first)
        return name ~= nil and args.spellName == name
    end
    local function Mark(who, duration, expires)
        if not who or not mod:CircleOn(first) then return end
        BM.HeadMarks:Set(key, who, { icon = first, color = c.color or { 1, 0.35, 0.3 },
                                     label = c.label or C.SpellName(first), duration = duration, expires = expires,
                                     keep = duration and nil or 30, auto = true })
    end
    if c.kind == "manual" then
        -- el modulo pone sus marcas con C.HeadMarks:Set (C.CircleSource): aqui solo el interruptor
        return c
    elseif c.kind == "aura" then
        mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE", "SPELL_AURA_REFRESH" }, nil, function(_, args)
            if not Match(args) or not args:IsDestTypePlayer() then return end
            local expires, duration
            local unit = C.GroupUnitByName(args.destName)
            if unit then
                for i = 1, 40 do
                    local n, _, _, _, _, dur, exp = UnitDebuff(unit, i)
                    if not n then break end
                    if n == args.spellName then duration, expires = dur, exp; break end
                end
            end
            if duration and duration > 0 then Mark(args.destName, duration, expires) else Mark(args.destName, c.duration) end
        end)
        mod:On("SPELL_AURA_REMOVED", nil, function(_, args)
            if Match(args) and args.destName then BM.HeadMarks:Remove(key, args.destName) end
        end)
    elseif c.kind == "cast" then
        mod:On({ "SPELL_CAST_START", "SPELL_CAST_SUCCESS" }, nil, function(_, args)
            if not Match(args) then return end
            if args.destName and args:IsDestTypePlayer() then Mark(args.destName, c.duration or 4)
            else
                local cid = c.cid or C.GetCID(args.sourceGUID)
                mod:ScanBossTarget(cid, function(_, who) Mark(who, c.duration or 4) end)
            end
        end)
    else
        mod:On({ "SPELL_DAMAGE", "SPELL_MISSED", "SPELL_SUMMON", "SPELL_CAST_SUCCESS" }, nil, function(_, args)
            if not Match(args) then return end
            local who = args.destName
            if args.event == "SPELL_SUMMON" then who = args.sourceName end
            if who and (args.event == "SPELL_SUMMON" or args:IsDestTypePlayer()) then Mark(who, c.duration or 6) end
        end)
    end
    return c
end

-- ¿Circulo encendido para esa habilidad? (ajuste de la habilidad; si no, el valor por defecto)
function Mod:CircleOn(spellId)
    local ab = self:Ability(spellId)
    if ab and ab.circle ~= nil then return ab.circle end
    for _, c in ipairs(self.circles) do
        if SpellKey(c.spellId) == SpellKey(spellId) then return c.default end
    end
    return true
end

-------------------------------------------------------------------------------
-- Ciclo de combate (lo llama Core\Combat.lua)
-------------------------------------------------------------------------------
function Mod:_Start(delay)
    self.inCombat = true
    self.combatStart = GetTime() - delay
    self.difficulty = BM:GetDifficulty()
    self.phase = 1
    self.holdWipeUntil = nil
    wipe(self.health); wipe(self.healthUnit); wipe(self.dead); wipe(self.counters)
    self.throttles = nil
    self.deathCount = 0
    for _, t in ipairs(self.healthTriggers) do t.fired = false end
    if self.berserk and self.timerBerserk then
        local b = self.berserk
        if type(b) == "function" then b = b(self) end
        if b and b > 0 then self.timerBerserk:Start(b - delay) end
    end
    if self.OnCombatStart then
        local ok, err = pcall(self.OnCombatStart, self, delay)
        if not ok then geterrorhandler()(err) end
    end
    if BM.Panels then BM.Panels:OnStart(self) end
end

function Mod:_End(isWipe)
    self.inCombat = false
    BM.Bars:StopOwner(self)
    BM:UnscheduleOwner(self)
    for _, c in ipairs(self.circles) do BM.HeadMarks:Clear(c.source) end
    if self.OnCombatEnd then
        local ok, err = pcall(self.OnCombatEnd, self, isWipe)
        if not ok then geterrorhandler()(err) end
    end
    if BM.Panels then BM.Panels:OnEnd(self) end
end

function Mod:GetCombatTime()
    if not self.combatStart then return 0 end
    return GetTime() - self.combatStart
end

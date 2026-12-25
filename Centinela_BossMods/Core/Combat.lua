--[[
    Centinela Boss Mods - deteccion de combate (motor propio; ideas de DBM, BigWigs y DXE)

    Inicio del encuentro (cualquiera de estas fuentes):
      1. Unidades boss1-boss4 (INSTANCE_ENCOUNTER_ENGAGE_UNIT + escaneo periodico)
      2. Escaneo de objetivo/foco/objetivos del grupo al entrar en combate
      3. Registro de combate: el jefe golpea o es golpeado por alguien del grupo
      4. Gritos / emotes de jefe (mod:SetPullYell)
      5. Salud: el jefe baja de 100% (mod:SetDetection{ health = true })
      6. Sincronizacion: otro miembro con Centinela (o DBM) detecto el combate
    Fin:
      * Victoria: UNIT_DIED de los jefes necesarios, grito de victoria, o (encuentros "event") el grupo sale de
        combate con la mayoria viva.
      * Wipe: nadie del grupo en combate durante 3 s (con margen si el jefe sigue peleando).
    Eventos propios: CENTINELA_ENCOUNTER_START(modId, nombre), CENTINELA_ENCOUNTER_END(modId, nombre, victoria, seg),
    CENTINELA_WIPE(modId).
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L
local band = bit.band

local Combat = {}
C.Combat = Combat
BM.Combat = Combat
local active = C.activeMods

local AFFILIATION_GROUP = 0x00000007
local REACTION_HOSTILE  = 0x00000040
local TYPE_PLAYER       = 0x00000400

local DETECT_EVENTS = {
    SWING_DAMAGE = true, SWING_MISSED = true, RANGE_DAMAGE = true, RANGE_MISSED = true,
    SPELL_DAMAGE = true, SPELL_MISSED = true, SPELL_CAST_START = true,
    SPELL_CAST_SUCCESS = true, SPELL_AURA_APPLIED = true, SPELL_PERIODIC_DAMAGE = true,
}

-------------------------------------------------------------------------------
-- Registro de combate: un solo enganche al despachador de la Suite (o propio, si no esta)
-------------------------------------------------------------------------------
local logAll, logBySub = {}, {}
function BM:OnLog(subs, fn)
    if subs == "*" then logAll[#logAll + 1] = fn return end
    if type(subs) == "string" then subs = { subs } end
    for _, s in ipairs(subs) do
        logBySub[s] = logBySub[s] or {}
        table.insert(logBySub[s], fn)
    end
end
-- cada oyente va aparte: si uno falla, los demas (circulos, barras, fallos) siguen recibiendo el evento
local function Call(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
end
local function SafeLog(ts, sub, ...)
    for i = 1, #logAll do Call(logAll[i], ts, sub, ...) end
    local list = logBySub[sub]
    if list then for i = 1, #list do Call(list[i], ts, sub, ...) end end
end
function BM:HookCombatLog()
    if BM.logHooked then return end
    BM.logHooked = true
    if C.OnCombatLog then
        local ok = pcall(C.OnCombatLog, C, "*", SafeLog)
        if ok then return end
    end
    BM:On("COMBAT_LOG_EVENT_UNFILTERED", function(_, ...) SafeLog(...) end)
end

-- Muertes del grupo (sin Fingir muerte): fn(nombre, guid)
local deathFns = {}
function BM:OnGroupDeath(fn) deathFns[#deathFns + 1] = fn end
BM:OnLog("UNIT_DIED", function(_, _, _, _, _, dstGUID, dstName, dstFlags)
    if not dstName or band(dstFlags or 0, AFFILIATION_GROUP) == 0 or band(dstFlags or 0, TYPE_PLAYER) == 0 then return end
    BM:Schedule(0.3, function()
        local unit = C.GroupUnitByName(dstName)
        if unit and UnitIsFeignDeath and UnitIsFeignDeath(unit) then return end
        for _, fn in ipairs(deathFns) do
            local ok, err = pcall(fn, dstName, dstGUID)
            if not ok then geterrorhandler()(err) end
        end
    end, Combat)
end)

-------------------------------------------------------------------------------
-- Inicio / fin
-------------------------------------------------------------------------------
function Combat:IsActive(mod) return mod.inCombat end

function Combat:Start(mod, delay, source, synced)
    if mod.inCombat or not mod:IsEnabled() then return end
    if mod.lastKill and GetTime() - mod.lastKill < 30 then return end
    if source ~= "encounter" and mod.lastEnd and GetTime() - mod.lastEnd < 8 then return end
    delay = math.max(0, delay or 0)
    active[#active + 1] = mod
    mod.outOfCombatTicks = 0
    if BM.Fails then BM.Fails:Begin(mod) end
    mod:_Start(delay)
    BM:Debug("Inicio", mod.id, "fuente:", source, "retraso:", delay)
    if BM.Roleplay then BM.Roleplay:Stop(mod.id) end
    if BM.Ventana then BM.Ventana:OnEncounterStart(mod) end
    BM:Fire("CENTINELA_ENCOUNTER_START", mod.id, mod:GetName())
    if BM.db.combatMessages then BM:Print(string.format(L.MSG_COMBAT_START, mod:GetName())) end
    if not synced and BM.Sync then BM.Sync:Send("C", mod.id, math.floor(delay)) end
end

local function RecordStats(mod, isWipe, duration)
    local diff = mod.difficulty and mod.difficulty.key or "n5"
    local all = BM.global.stats
    all[mod.id] = all[mod.id] or {}
    local s = all[mod.id][diff]
    if not s then s = { kills = 0, wipes = 0, deaths = 0 }; all[mod.id][diff] = s end
    local prevBest = s.best
    if isWipe then s.wipes = s.wipes + 1
    else
        s.kills = s.kills + 1
        if not s.best or duration < s.best then s.best = duration end
    end
    s.deaths = (s.deaths or 0) + (mod.deathCount or 0)
    s.last = time()
    return s, prevBest
end

local function LowestBossHealth(mod)
    local low
    for _, hp in pairs(mod.health) do if not low or hp < low then low = hp end end
    return low
end

-- silent = no registrar (p. ej. /cen stop)
function Combat:End(mod, isWipe, synced, silent)
    if not mod.inCombat then return end
    for i = #active, 1, -1 do if active[i] == mod then table.remove(active, i) end end
    local duration = mod:GetCombatTime()
    local hp = LowestBossHealth(mod)
    mod.lastEnd = GetTime()
    mod:_End(isWipe)

    if silent or (isWipe and duration < 8) then
        if BM.Fails then BM.Fails:Discard(mod) end
        if BM.Ventana then BM.Ventana:OnEncounterCancel(mod) end
        return
    end
    local _, prevBest = RecordStats(mod, isWipe, duration)
    if not isWipe then mod.lastKill = GetTime() end

    if BM.db.combatMessages then
        if isWipe then
            if hp then BM:Print(string.format(L.MSG_WIPE_HP, mod:GetName(), C.FormatTime(duration), hp))
            else BM:Print(string.format(L.MSG_WIPE, mod:GetName(), C.FormatTime(duration))) end
        else
            local msg = string.format(L.MSG_KILL, mod:GetName(), C.FormatTime(duration))
            if prevBest and duration < prevBest then msg = msg .. " " .. L.MSG_NEW_RECORD
            elseif prevBest then msg = msg .. " " .. string.format(L.MSG_RECORD, C.FormatTime(prevBest)) end
            BM:Print(msg)
        end
    end
    if not mod:GetSound("off") then BM:PlaySound(isWipe and BM.db.bossSounds.wipe or BM.db.bossSounds.kill) end
    if not isWipe and not synced and BM.Sync then BM.Sync:Send("K", mod.id) end
    if BM.Fails then BM.Fails:Finish(mod, isWipe, duration, hp) end
    if BM.Ventana then BM.Ventana:OnEncounterEnd(mod, isWipe, duration) end
    BM:Fire("CENTINELA_ENCOUNTER_END", mod.id, mod:GetName(), not isWipe, duration)
    if isWipe then BM:Fire("CENTINELA_WIPE", mod.id) end
end

function Combat:EndAll(isWipe)
    for i = #active, 1, -1 do Combat:End(active[i], isWipe) end
end

-------------------------------------------------------------------------------
-- Deteccion por unidades
-------------------------------------------------------------------------------
function Combat:CheckUnit(unit, source)
    if not UnitExists(unit) or UnitIsDead(unit) then return end
    local cid = C.GetCID(UnitGUID(unit))
    if cid == 0 then return end
    local mod = C:ModByCID(cid)
    if not mod or mod.inCombat then return end
    local det = mod.detection
    local isBossUnit = unit:sub(1, 4) == "boss"
    if not (det.combat or (det.boss and isBossUnit)) then return end
    if not UnitAffectingCombat(unit) then return end
    if not C:IsGroupInCombat() then return end
    if det.health and UnitHealth(unit) >= UnitHealthMax(unit) then return end
    Combat:Start(mod, 0, source .. ":" .. unit)
end

function Combat:ScanForBosses(source, full)
    if not BM.db.enabled then return end
    for _, u in ipairs(BM.SCAN_UNITS) do Combat:CheckUnit(u, source) end
    if full then for _, u in ipairs(BM.groupTargets) do Combat:CheckUnit(u, source) end end
end

-------------------------------------------------------------------------------
-- Salud de los jefes durante el combate
-------------------------------------------------------------------------------
local function ReadUnitHealth(mod, unit)
    if not UnitExists(unit) then return end
    local cid = C.GetCID(UnitGUID(unit))
    if not mod.cidSet or not mod.cidSet[cid] then return end
    local max = UnitHealthMax(unit)
    if max and max > 0 then
        mod.health[cid] = UnitHealth(unit) / max * 100
        mod.healthUnit[cid] = unit
    end
end

function Combat:ScanHealth()
    for m = 1, #active do
        local mod = active[m]
        for _, u in ipairs(BM.SCAN_UNITS) do ReadUnitHealth(mod, u) end
        for _, u in ipairs(BM.groupTargets) do ReadUnitHealth(mod, u) end
        for _, u in ipairs(C.plateUnits or {}) do ReadUnitHealth(mod, u) end
        for _, trig in ipairs(mod.healthTriggers) do
            if not trig.fired then
                local hp = mod.health[trig.cid]
                if hp and hp > 0 and hp <= trig.pct then
                    trig.fired = true
                    local ok, err = pcall(trig.fn, mod, hp)
                    if not ok then geterrorhandler()(err) end
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Wipe / victoria por salida de combate
-------------------------------------------------------------------------------
local function BossStillFighting(mod)
    for _, u in ipairs(BM.BOSS_UNITS) do
        if UnitExists(u) and not UnitIsDead(u) and UnitAffectingCombat(u) and mod.cidSet and mod.cidSet[C.GetCID(UnitGUID(u))] then
            return true
        end
    end
    for cid, u in pairs(mod.healthUnit) do
        if UnitExists(u) and C.GetCID(UnitGUID(u)) == cid and not UnitIsDead(u) and UnitAffectingCombat(u) then return true end
    end
    return false
end

function Combat:CheckWipe()
    local now = GetTime()
    for i = #active, 1, -1 do
        local mod = active[i]
        if C:IsGroupInCombat() or (mod.holdWipeUntil and now < mod.holdWipeUntil) then
            mod.outOfCombatTicks = 0
        elseif BossStillFighting(mod) and C:GetAliveFraction() > 0 and (mod.outOfCombatTicks or 0) < 30 then
            mod.outOfCombatTicks = (mod.outOfCombatTicks or 0) + 0.25
        else
            mod.outOfCombatTicks = math.floor(mod.outOfCombatTicks or 0) + 1
            if mod.outOfCombatTicks >= 3 then
                if mod.killMode == "event" and C:GetAliveFraction() >= 0.5 and mod:GetCombatTime() > 20 then
                    Combat:End(mod, false)
                else
                    Combat:End(mod, true)
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Muertes de jefes
-------------------------------------------------------------------------------
local function CheckKill(mod)
    if mod.killMode == "event" then return end
    if mod.killMode == "any" then Combat:End(mod, false) return end
    for cid in pairs(mod.killSet) do if not mod.dead[cid] then return end end
    Combat:End(mod, false)
end

local function OnUnitDied(cid)
    for i = #active, 1, -1 do
        local mod = active[i]
        if mod.wipeOnDeath and mod.wipeOnDeath[cid] then
            Combat:End(mod, true)
        elseif mod.killSet and mod.killSet[cid] then
            mod.dead[cid] = true
            mod.health[cid] = 0
            CheckKill(mod)
        end
    end
end

-------------------------------------------------------------------------------
-- Argumentos que reciben los manejadores (args)
-------------------------------------------------------------------------------
local args = {}
local playerGUID
local Args = {}
Args.__index = Args
setmetatable(args, Args)
BM.args = args

function Args:IsPlayer() return self.destGUID ~= nil and self.destGUID == playerGUID end
function Args:IsPlayerSource() return self.sourceGUID ~= nil and self.sourceGUID == playerGUID end
function Args:IsDestTypePlayer() return self.destFlags ~= nil and band(self.destFlags, TYPE_PLAYER) ~= 0 end
function Args:IsSrcTypePlayer() return self.sourceFlags ~= nil and band(self.sourceFlags, TYPE_PLAYER) ~= 0 end
function Args:IsSrcTypeHostile() return not self.sourceFlags or band(self.sourceFlags, REACTION_HOSTILE) ~= 0 end
function Args:IsDestTypeHostile() return not self.destFlags or band(self.destFlags, REACTION_HOSTILE) ~= 0 end
function Args:GetSrcCID() return C.GetCID(self.sourceGUID) end
function Args:GetDestCID() return C.GetCID(self.destGUID) end
function Args:IsSpell(...)
    for i = 1, select("#", ...) do if self.spellId == select(i, ...) then return true end end
    return false
end

local function Dispatch(mod, subevent)
    local list = mod.handlers[subevent]
    if not list then return end
    for i = 1, #list do
        local h = list[i]
        if not h.ids or h.ids[args.spellId] then
            local ok, err = pcall(h.fn, mod, args)
            if not ok then geterrorhandler()(err) end
        end
    end
end

local function OnCombatLog(timestamp, subevent, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, spellId, spellName, spellSchool, ex1, ex2)
    if not BM.db or not BM.db.enabled then return end

    -- 1) deteccion de inicio
    if DETECT_EVENTS[subevent] then
        local srcCID, dstCID = C.GetCID(srcGUID), C.GetCID(dstGUID)
        local mod, otherFlags, bossFlags = nil, nil, nil
        if srcCID ~= 0 and (C.DB.byCID[srcCID] or C.DB.altByCID[srcCID]) then
            mod = C:ModByCID(srcCID); otherFlags, bossFlags = dstFlags, srcFlags
        end
        if not mod and dstCID ~= 0 and (C.DB.byCID[dstCID] or C.DB.altByCID[dstCID]) then
            mod = C:ModByCID(dstCID); otherFlags, bossFlags = srcFlags, dstFlags
        end
        if mod and not mod.inCombat and mod.detection.log
            and band(otherFlags or 0, AFFILIATION_GROUP) ~= 0
            and band(bossFlags or 0, REACTION_HOSTILE) ~= 0
            and C:IsGroupInCombat() then
            Combat:Start(mod, 0, "log")
        end
    end

    if #active == 0 then
        local wanted = false
        for i = 1, #C.passiveMods do
            local mod = C.passiveMods[i]
            if mod.handlers[subevent] and mod.passive and mod.passive(mod) then wanted = true break end
        end
        if not wanted then return end
    end

    -- 2) muertes de jefes
    if subevent == "UNIT_DIED" or subevent == "UNIT_DESTROYED" then
        local cid = C.GetCID(dstGUID)
        if cid ~= 0 then OnUnitDied(cid) end
    end

    -- 3) despacho a los modulos activos
    args.event, args.timestamp = subevent, timestamp
    args.sourceGUID, args.sourceName, args.sourceFlags = srcGUID, srcName, srcFlags
    args.destGUID, args.destName, args.destFlags = dstGUID, dstName, dstFlags
    args.spellId, args.spellName, args.spellSchool = spellId, spellName, spellSchool
    args.auraType, args.amount, args.extraSpellId, args.extraSpellName = nil, nil, nil, nil
    if subevent == "SWING_DAMAGE" or subevent == "SWING_MISSED" then
        args.spellId, args.spellName, args.spellSchool = nil, nil, nil
        args.amount = (subevent == "SWING_DAMAGE") and spellId or nil
    elseif subevent == "SPELL_AURA_APPLIED_DOSE" or subevent == "SPELL_AURA_REMOVED_DOSE" then
        args.auraType, args.amount = ex1, ex2
    elseif subevent == "SPELL_AURA_APPLIED" or subevent == "SPELL_AURA_REMOVED" or subevent == "SPELL_AURA_REFRESH" then
        args.auraType, args.amount = ex1, 1
    elseif subevent == "SPELL_INTERRUPT" or subevent == "SPELL_DISPEL" or subevent == "SPELL_STOLEN" then
        args.extraSpellId, args.extraSpellName = ex1, ex2
    else
        args.amount = ex1
    end

    for i = #active, 1, -1 do
        local mod = active[i]
        if mod then Dispatch(mod, subevent) end
    end
    for i = 1, #C.passiveMods do
        local mod = C.passiveMods[i]
        if not mod.inCombat and mod:IsEnabled() and mod.passive and mod.passive(mod) then Dispatch(mod, subevent) end
    end
end

-------------------------------------------------------------------------------
-- Gritos y emotes
-------------------------------------------------------------------------------
local function Capture(event, msg, sender)
    if not BM.db.captureYells or not msg then return end
    local zone = GetRealZoneText() or "?"
    local key = zone .. "|" .. tostring(sender) .. "|" .. msg
    local cap = BM.global.captured
    if cap[key] then return end
    local n = 0
    for _ in pairs(cap) do n = n + 1 end
    if n >= 300 then return end
    cap[key] = { zone = zone, sender = sender, event = event, text = msg, locale = C.clientLocale }
    BM:Print("|cffaaaaaa[" .. event:gsub("CHAT_MSG_", "") .. "] " .. tostring(sender) .. ":|r " .. msg)
end

local function Matches(text, pattern) return pattern and text and text:find(pattern, 1, true) ~= nil end

local function OnChatMessage(event, msg, sender)
    if not BM.db or not BM.db.enabled or not msg then return end
    Capture(event, msg, sender)
    if BM.Roleplay then BM.Roleplay:OnYell(msg) end
    local isEmote = event ~= "CHAT_MSG_MONSTER_YELL" and event ~= "CHAT_MSG_MONSTER_SAY"
    for _, mod in ipairs(C.yellMods) do
        if mod:IsEnabled() and (mod.inCombat or not C:WrongVersion(mod)) then
            if not mod.inCombat and mod.pullYell and Matches(msg, mod:GetYell(mod.pullYell)) then
                Combat:Start(mod, 0, "yell")
            end
            if mod.inCombat and mod.killYells then
                for _, k in ipairs(mod.killYells) do
                    if Matches(msg, mod:GetYell(k)) then Combat:End(mod, false) break end
                end
            end
            if mod.inCombat then
                local list = isEmote and mod.emoteHandlers or mod.yellHandlers
                for key, fn in pairs(list) do
                    if Matches(msg, mod:GetYell(key)) then
                        local ok, err = pcall(fn, mod, msg, sender)
                        if not ok then geterrorhandler()(err) end
                    end
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- Bucle periodico (0.5 s)
-------------------------------------------------------------------------------
local ticker = CreateFrame("Frame")
local acc, wipeAcc, scanAcc = 0, 0, 0
ticker:SetScript("OnUpdate", function(_, elapsed)
    acc = acc + elapsed
    if acc < 0.5 then return end
    wipeAcc, scanAcc = wipeAcc + acc, scanAcc + acc
    acc = 0
    if not BM.db or not BM.db.enabled then return end
    if #active > 0 then
        Combat:ScanHealth()
        if wipeAcc >= 1 then wipeAcc = 0; Combat:CheckWipe() end
    elseif UnitAffectingCombat("player") then
        Combat:ScanForBosses("tick", scanAcc >= 2)
        if scanAcc >= 2 then scanAcc = 0 end
    end
end)

-------------------------------------------------------------------------------
-- Rol antes del combate (C.ROLEPLAY, de Data\Jefes_WotLK.lua): barra «Empieza en» tras el grito
-------------------------------------------------------------------------------
local RP = {}
BM.Roleplay = RP
function RP:Start(e)
    if not BM.db.rpTimers then return end
    local mod = C:GetMod(e.boss)
    if not mod then return end
    local label = e.label and NS.LOpt(e.label) or L.RP_LABEL or "%s"
    local ok, text = pcall(string.format, label, mod:GetName())
    BM.Bars:Start("rp:" .. e.boss, ok and text or mod:GetName(), e.dur, "Interface\\Icons\\Spell_Holy_BorrowedTime", "phase", "rp")
end
function RP:Stop(bossId) BM.Bars:Stop("rp:" .. bossId) end
function RP:OnYell(msg)
    for _, e in ipairs(C.ROLEPLAY or {}) do
        if e.yell then
            for _, y in ipairs(e.yell) do
                if msg:find(y, 1, true) then RP:Start(e) return end
            end
        end
    end
end
BM:OnLog({ "SPELL_CAST_START", "SPELL_CAST_SUCCESS", "UNIT_DIED" }, function(_, sub, _, _, _, dstGUID, _, _, spellId)
    if not C.ROLEPLAY or not BM.db or not BM.db.rpTimers then return end
    for _, e in ipairs(C.ROLEPLAY) do
        if sub == "UNIT_DIED" and e.deaths then
            local cid = C.GetCID(dstGUID)
            for _, d in ipairs(e.deaths) do if d == cid then RP:Start(e) end end
        elseif sub ~= "UNIT_DIED" and e.spell and e.spell == spellId then
            RP:Start(e)
        end
    end
end)

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
function Combat:Init()
    playerGUID = UnitGUID("player")
    BM:HookCombatLog()
    BM:OnLog("*", OnCombatLog)
    for _, ev in ipairs({ "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE", "CHAT_MSG_MONSTER_SAY",
                          "CHAT_MSG_RAID_BOSS_EMOTE", "CHAT_MSG_RAID_BOSS_WHISPER" }) do
        BM:On(ev, OnChatMessage)
    end
    BM:On("PLAYER_ENTERING_WORLD", function()
        playerGUID = UnitGUID("player")
        Combat:EndAll(true)
    end)
    BM:On("PLAYER_REGEN_DISABLED", function()
        Combat:ScanForBosses("regen", true)
        for _, d in ipairs({ 0.5, 1.5, 3, 5 }) do
            BM:Schedule(d, function() if #active == 0 then Combat:ScanForBosses("regen", true) end end, Combat)
        end
    end)
    BM:On("INSTANCE_ENCOUNTER_ENGAGE_UNIT", function()
        for _, u in ipairs(BM.BOSS_UNITS) do Combat:CheckUnit(u, "engage") end
    end)
    BM:On("PLAYER_TARGET_CHANGED", function()
        if UnitAffectingCombat("player") then Combat:CheckUnit("target", "target") end
    end)
    BM:OnGroupDeath(function()
        for m = 1, #active do active[m].deathCount = (active[m].deathCount or 0) + 1 end
    end)
    BM:On("UNIT_HEALTH", function(_, unit)
        for m = 1, #active do ReadUnitHealth(active[m], unit) end
    end)
end

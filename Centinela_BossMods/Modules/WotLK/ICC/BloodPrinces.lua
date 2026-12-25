-- Centinela 6: ICC_BloodPrinces (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_BloodPrinces", "ICC", function()
local mod = C:NewMod("ICC_BloodPrinces")
mod:SetInstance("ICC", "carmesi")
local d_kineticbombs = C.PanelSettings(mod, { hitWindow = 3, showChasers = true, showTags = false, showMarks = true, width = 260, maxLines = 8, point = { "RIGHT", "RIGHT", -260, -60 } },
    { showChasers = function() return C.L.BPC_OPT_showChasers end, showTags = function() return C.L.BPC_OPT_showTags end, showMarks = function() return C.L.BPC_OPT_showMarks end })

mod:SetBerserk(600)

local VALANAR, _KELESETH, TALDARAM = 37970, 37972, 37973
local INVOCATION   = { 70952, 70981, 70982 }
local SHOCK_VORTEX = 72037
local EMP_VORTEX   = { 72039, 73037, 73038, 73039 }
local KINETIC_BOMB = 72080
local CONJ_FLAME   = 71718
local EMP_FLAME    = 72040

local warnInvocation = mod:NewAnnounce("target", 70952)
local warnVortex     = mod:NewAnnounce("target", SHOCK_VORTEX)
local warnEmpVortex  = mod:NewAnnounce("cast", 72039)
local warnBomb       = mod:NewAnnounce("adds", KINETIC_BOMB)
local warnFlame      = mod:NewAnnounce("spell", CONJ_FLAME)
local warnEmpFlame   = mod:NewAnnounce("target", EMP_FLAME)
local specVortex     = mod:NewSpecial("move", SHOCK_VORTEX)
local specEmpVortex  = mod:NewSpecial("spread", 72039)
local specEmpFlame   = mod:NewSpecial("run", EMP_FLAME)
local timerInvocation = mod:NewTimer("next", 46.5, 70952)
local timerVortex    = mod:NewTimer("cd", 18, SHOCK_VORTEX)
local timerBomb      = mod:NewTimer("cd", 18, KINETIC_BOMB)
local timerFlame     = mod:NewTimer("cd", 20, CONJ_FLAME)
local sayEmpFlame    = mod:NewSay(EMP_FLAME)

function mod:OnCombatStart(delay)
    timerInvocation:Start(45 - delay)
    timerBomb:Start(24 - delay)
    timerVortex:Start(15 - delay)
    timerFlame:Start(18 - delay)
end

mod:On("SPELL_AURA_APPLIED", INVOCATION, function(self, args)
    warnInvocation:Show(args.destName)
    timerInvocation:Start()
end)

mod:On("SPELL_CAST_START", SHOCK_VORTEX, function(self)
    self:Schedule(0.1, function()
        local target = self:GetBossTarget(VALANAR)
        if target then
            warnVortex:Show(target)
            if target == UnitName("player") then specVortex:Show() end
        end
    end)
    timerVortex:Start()
end)

mod:On("SPELL_CAST_START", EMP_VORTEX, function(self)
    warnEmpVortex:Show()
    specEmpVortex:Show()
    timerVortex:Start()
end)

mod:On({ "SPELL_SUMMON", "SPELL_CAST_SUCCESS" }, { KINETIC_BOMB, 72053 }, function(self)
    if self:Throttle("bomb", 5) then
        warnBomb:Show()
        timerBomb:Start()
    end
end)

mod:On("SPELL_CAST_START", CONJ_FLAME, function(self)
    warnFlame:Show()
    timerFlame:Start()
end)

-- La Llama potenciada persigue a un jugador: el emote/objetivo lo anuncia el jefe
mod:On("SPELL_CAST_START", EMP_FLAME, function(self)
    timerFlame:Start()
    self:Schedule(0.2, function()
        local target = self:GetBossTarget(TALDARAM)
        if target then
            warnEmpFlame:Show(target)
            if target == UnitName("player") then specEmpFlame:Show(); sayEmpFlame:Say() end
        end
    end)
end)

-- Registro de fallos
mod:AddFail("vortex", 72037)
mod:AddFail("empvortex", 72039)
mod:AddFail("kinetic", 72052)

-------------------------------------------------------------------------------
-- (2.3) DBM: Prision de las Sombras (heroico, cargas sobre ti), Chispas brillantes, Nucleo oscuro
-------------------------------------------------------------------------------
local specPrison  = mod:NewSpecial("stack", 72999, { voice = "stackhigh" })
local timerPrison = mod:NewTimer("active", 10, 72999, { key = "timer_prison_self" })
local warnSparks  = mod:NewAnnounce("target", 71807, { default = false })
local warnNucleus = mod:NewAnnounce("adds", 71943, { default = false })
local timerNucleus = mod:NewTimer("cd", 11, 71943, { default = false })

mod:On({ "SPELL_AURA_APPLIED", "SPELL_AURA_APPLIED_DOSE" }, 72999, function(self, args)
    if not args:IsPlayer() then return end
    timerPrison:Start()
    if (args.amount or 1) >= 10 then specPrison:Show(args.amount) end
end)
mod:On("SPELL_AURA_APPLIED", { 71807, 72796, 72797, 72798 }, function(self, args)
    if args:IsDestTypePlayer() then warnSparks:CombinedShow(1, args.destName) end
end)
mod:On({ "SPELL_SUMMON", "SPELL_CAST_SUCCESS" }, 71943, function(self)
    if self:Throttle("nucleus", 3) then warnNucleus:Show(); timerNucleus:Start() end
end)

-------------------------------------------------------------------------------
-- (2.3) Rastreador de Bombas cineticas (idea del WA "BPC Anti-Bomber"): cada bomba activa, quien la golpea
-- (jugador o mascota, con su dueno), quien la tiene de objetivo y va de camino, si exploto, y marcas de banda.
-------------------------------------------------------------------------------
local BOMB_CID      = 38454
local BOMB_EXPLODE  = C.ToSet({ 72052, 72800, 72801, 72802 })
local L = C.L
local bombs, bombOrder, bombN = {}, {}, 0
local band = bit.band
local PET_FLAGS = 0x1000 + 0x2000   -- COMBATLOG_OBJECT_TYPE_PET / GUARDIAN
local BOMB_MARKS = { 5, 6, 7 }
mod:AddOption("icon_bombs", false, function() return L.BPC_OPT_ICON_BOMBS end, "misc", KINETIC_BOMB)

-- dueno de una mascota del grupo por su GUID
local function PetOwner(guid)
    for _, u in ipairs(C:GetGroupUnits()) do
        local pet = C.PetUnit(u)
        if UnitGUID(pet) == guid then return UnitName(u) end
    end
end

local function GetBomb(guid)
    local b = bombs[guid]
    if not b then
        bombN = bombN + 1
        b = { guid = guid, n = bombN, at = GetTime(), hitters = {}, list = {} }
        bombs[guid] = b
        bombOrder[#bombOrder + 1] = guid
    end
    return b
end

local function AddHit(b, guid, name, flags)
    if not guid or not name then return end
    local h = b.hitters[guid]
    if not h then
        local isPet = flags and band(flags, PET_FLAGS) ~= 0
        h = { guid = guid, name = name, pet = isPet, owner = isPet and PetOwner(guid) or nil, hits = 0 }
        b.hitters[guid] = h
        b.list[#b.list + 1] = h
    end
    h.hits, h.last = h.hits + 1, GetTime()
end

local HIT_EVENTS = { "SWING_DAMAGE", "SWING_MISSED", "SPELL_DAMAGE", "SPELL_MISSED", "RANGE_DAMAGE", "RANGE_MISSED",
                     "SPELL_PERIODIC_DAMAGE" }
mod:On(HIT_EVENTS, nil, function(self, args)
    if C.GetCID(args.destGUID) == BOMB_CID then
        AddHit(GetBomb(args.destGUID), args.sourceGUID, args.sourceName, args.sourceFlags)
    elseif C.GetCID(args.sourceGUID) == BOMB_CID and args.spellId and BOMB_EXPLODE[args.spellId] then
        local b = GetBomb(args.sourceGUID)
        if not b.exploded then b.exploded, b.endAt = GetTime(), GetTime() end
    end
end)

mod:On("SPELL_SUMMON", nil, function(self, args)
    if C.GetCID(args.destGUID) == BOMB_CID then GetBomb(args.destGUID) end
end)

mod:On({ "UNIT_DIED", "UNIT_DESTROYED" }, nil, function(self, args)
    local b = bombs[args.destGUID or ""]
    if b and not b.endAt then b.endAt = GetTime() end
end)

-- Quien la tiene de objetivo (jugadores y mascotas) y marcas de banda
local function ScanBombs()
    local now = GetTime()
    for _, b in pairs(bombs) do b.chasers = nil end
    for _, u in ipairs(C:GetGroupUnits()) do
        for _, who in ipairs({ u, C.PetUnit(u) }) do
            if UnitExists(who) and not UnitIsDeadOrGhost(who) then
                local tg = UnitGUID(who .. "target")
                local b = tg and bombs[tg]
                if b and not b.endAt then
                    local h = b.hitters[UnitGUID(who) or ""]
                    if not h or not h.last or now - h.last > 2 then
                        b.chasers = b.chasers or {}
                        local isPet = who ~= u
                        b.chasers[#b.chasers + 1] = { name = UnitName(who), pet = isPet, owner = isPet and UnitName(u) or nil }
                    end
                end
            end
        end
    end
    if mod:GetOption("icon_bombs") and C:IsLeaderOrAssist() then
        for _, guid in ipairs(bombOrder) do
            local b = bombs[guid]
            if b and not b.endAt and not b.marked then
                local unit = C.FindUnitByGUID(guid)
                if unit then
                    SetRaidTarget(unit, BOMB_MARKS[(b.n - 1) % #BOMB_MARKS + 1])
                    b.marked = true
                end
            end
        end
    end
end

local MARK_ICON = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t "
local function Tag(d, isPet)
    if not d.showTags then return "" end
    return isPet and ("|cffffcc33" .. L.BPC_TAG_PET .. "|r ") or ("|cff66ccff" .. L.BPC_TAG_PLAYER .. "|r ")
end

local BOMB_ICON = "|TInterface\\Icons\\Spell_Holy_HolyNova:0|t "
local function Who(d, h, color)
    local r, g, bl = C.PanelUtil.ClassColor(h.pet and h.owner or h.name)
    local name = h.pet and string.format(L.BPC_PET_OF, h.name, h.owner or "?") or h.name
    if color then return color .. Tag(d, h.pet) .. name .. "|r" end
    return string.format("|cff%02x%02x%02x%s%s|r", r * 255, g * 255, bl * 255, Tag(d, h.pet), name)
end

-- (2.9) Una linea por bomba ACTIVA: a la izquierda su marca y quien la esta golpeando (y quien va de camino),
-- a la derecha cuantos la golpean, o "¡nadie!" en rojo. No se numeran ni se guardan las que ya cayeron.
local function BombLines(out, d, list, now)
    for _, b in ipairs(list) do
        local icon = BOMB_ICON
        if d.showMarks and b.marked then icon = string.format(MARK_ICON, BOMB_MARKS[(b.n - 1) % #BOMB_MARKS + 1]) end
        local parts, n = {}, 0
        for _, h in ipairs(b.list) do
            if h.last and now - h.last <= (d.hitWindow or 3) then
                n = n + 1
                parts[#parts + 1] = Who(d, h)
            end
        end
        if d.showChasers and b.chasers then
            for _, c in ipairs(b.chasers) do parts[#parts + 1] = Who(d, c, "|cffffcc33> ") end
        end
        local right = n > 0 and ("|cff55ff55" .. n .. "|r") or ("|cffff4444" .. L.BPC_NOBODY_SHORT .. "|r")
        out[#out + 1] = { icon .. (#parts > 0 and table.concat(parts, ", ") or ("|cff888888" .. L.BPC_NOBODY .. "|r")), right,
                          1, 1, 1, barColor = n == 0 and { 1, 0.2, 0.2 } or nil }
    end
end

-- (6.0) panel del jefe (antes: panel suelto "kineticbombs")
local panelUpdate_kineticbombs = function(out, d)
        ScanBombs()
        local now = GetTime()
        local list = {}
        for _, guid in ipairs(bombOrder) do
            local b = bombs[guid]
            if b and not b.endAt then list[#list + 1] = b end
        end
        if #list > 0 then BombLines(out, d, list, now) end
    end
C.BossPanel(mod, C.L.PANEL_kineticbombs, function(out) panelUpdate_kineticbombs(out, d_kineticbombs) end)

local prevStartBPC = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(bombs); wipe(bombOrder); bombN = 0
    prevStartBPC(self, delay)
end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(72039, { default = false, kind = "cast", key = "vortex", ids = { 72039, 73037, 73038, 73039 }, dur = 4.5, color = { 1, 0.75, 0.2 } })
mod:Circle(72040, { default = false, kind = "cast", key = "flames", ids = { 72040 }, dur = 1, color = { 1, 0.75, 0.2 } })
mod:Circle(72998, { default = true, kind = "aura", key = "prison", ids = { 72998, 72999, 73001 }, color = { 0.6, 0.4, 1 } })
mod:Circle(71822, { default = true, kind = "aura", key = "resonance", ids = { 71822 }, color = { 0.4, 0.75, 1 } })
end)

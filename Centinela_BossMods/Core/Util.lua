--[[
    Centinela Boss Mods - utilidades
    Lo que los modulos de jefe de la 5.0 esperaban del nucleo (C.SpellName, C.GetCID, C:Schedule, C.API...).
    Solo se definen si el nucleo 6.0 no las trae: nunca se pisa lo suyo.
]]
local ADDON, NS = ...
local C = Centinela
local L = NS.L

local BM = C.BM or {}
C.BM = BM
NS.BM = BM
BM.ADDON = ADDON
BM.PATH = "Interface\\AddOns\\" .. ADDON .. "\\"
BM.MEDIA = BM.PATH .. "Media\\Formas\\"

local function Def(key, value) if C[key] == nil then C[key] = value end end

-------------------------------------------------------------------------------
-- API del cliente (3.3.5a). Los modulos usan C.API.UnitDebuff, C.API.GetNumRaidMembers...
-------------------------------------------------------------------------------
C.API = C.API or {}
local API = C.API
local function DefAPI(key, value) if API[key] == nil then API[key] = value end end
DefAPI("CreateFrame", CreateFrame)
DefAPI("GetSpellInfo", GetSpellInfo)
DefAPI("UnitDebuff", UnitDebuff)
DefAPI("UnitBuff", UnitBuff)
DefAPI("UnitAura", UnitAura)
DefAPI("GetNumRaidMembers", GetNumRaidMembers)
DefAPI("GetNumPartyMembers", GetNumPartyMembers)
DefAPI("IsRaidLeader", IsRaidLeader)
DefAPI("IsRaidOfficer", IsRaidOfficer)
DefAPI("IsPartyLeader", IsPartyLeader)
DefAPI("UnitMana", UnitMana or UnitPower)
DefAPI("UnitManaMax", UnitManaMax or UnitPowerMax)
DefAPI("IsAddOnLoaded", IsAddOnLoaded)
DefAPI("LoadAddOn", LoadAddOn)
DefAPI("GetAddOnInfo", GetAddOnInfo)
DefAPI("GetNumAddOns", GetNumAddOns)
DefAPI("GetAddOnMetadata", GetAddOnMetadata)
DefAPI("engine", 30300)
-- UNIT_SPELLCAST_SUCCEEDED en 3.3.5: unit, nombre, rango (sin id)
DefAPI("CastEventSpell", function(name) return name, nil end)
-- id de criatura de un GUID de 3.3.5 ("0xF130008F14000ABC": caracteres 9-12 en hexadecimal)
DefAPI("NpcId", function(guid)
    if type(guid) ~= "string" then return 0 end
    local kind = tonumber(guid:sub(5, 5), 16)
    if not kind then return 0 end
    kind = kind % 8
    if kind ~= 3 and kind ~= 5 then return 0 end       -- 3 = criatura, 5 = vehiculo
    return tonumber(guid:sub(9, 12), 16) or 0
end)
DefAPI("IsIconFile", function(x) return type(x) == "string" end)

Def("GetCID", API.NpcId)
Def("clientLocale", GetLocale())

-------------------------------------------------------------------------------
-- Textos de hechizos, nombres y tiempos
-------------------------------------------------------------------------------
Def("SpellName", function(id)
    if not id then return "" end
    if type(id) == "string" then return id end
    return GetSpellInfo(id) or ("#" .. tostring(id))
end)
Def("SpellIcon", function(id)
    if not id then return nil end
    if type(id) == "string" then
        if id:find("\\") then return id end
        return "Interface\\Icons\\" .. id
    end
    local _, _, icon = GetSpellInfo(id)
    return icon
end)
Def("FormatTime", function(sec)
    sec = math.max(0, sec or 0)
    if sec < 60 then return string.format("%d s", sec) end
    return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
end)
Def("FormatRemaining", function(rem)
    if rem < 10 then return string.format("%.1f", rem) end
    if rem < 60 then return string.format("%d", rem) end
    return string.format("%d:%02d", math.floor(rem / 60), math.floor(rem % 60))
end)
Def("ShortNumber", function(n)
    n = n or 0
    if n >= 1000000 then return string.format("%.2fM", n / 1000000) end
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    return tostring(math.floor(n + 0.5))
end)
local function ClassHex(name)
    local _, class = UnitClass(name)
    local color = class and RAID_CLASS_COLORS[class]
    if color then return string.format("|cff%02x%02x%02x", color.r * 255, color.g * 255, color.b * 255) end
end
Def("ColorName", function(name)
    if not name then return "?" end
    local hex = ClassHex(name)
    return hex and (hex .. name .. "|r") or name
end)
Def("ClassColorName", function(name)
    if not name then return "?" end
    if name == UnitName("player") then return "|cffff3333" .. L.YOU .. "|r" end
    return C.ColorName(name)
end)
Def("StripCodes", function(text)
    text = tostring(text or "")
    text = text:gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return text
end)
Def("ToSet", function(ids)
    if ids == nil then return nil end
    local set = {}
    if type(ids) == "table" then for _, id in ipairs(ids) do set[id] = true end else set[ids] = true end
    return set
end)
Def("Loc", function(_, t)
    if type(t) ~= "table" then return t end
    if NS.locale == "esES" and t[2] then return t[2] end
    return t[1]
end)
Def("NewLocaleTable", function(_, data)
    return setmetatable({}, { __index = function(_, key)
        local loc = data[NS.locale] or (NS.locale == "esES" and data.esMX) or nil
        local v = loc and loc[key]
        if v == nil and data.enUS then v = data.enUS[key] end
        if v == nil then v = key end
        return v
    end })
end)

-- Copia los valores que falten (tablas en profundidad). Devuelve dst
function BM.Fill(dst, src)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            BM.Fill(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end
Def("CopyDefaults", function(src, dst) return BM.Fill(dst or {}, src) end)

-------------------------------------------------------------------------------
-- Programador ligado a un dueno (mod:Schedule y la cancelacion al terminar el combate)
-------------------------------------------------------------------------------
local tasks = {}
local sched = CreateFrame("Frame")
sched:Hide()
function BM:Schedule(delay, func, owner, ...)
    local t = { ... }
    t.n = select("#", ...)
    t.at = GetTime() + (delay or 0)
    t.func, t.owner = func, owner
    tasks[#tasks + 1] = t
    sched:Show()
    return t
end
function BM:Unschedule(task)
    if not task then return end
    for i = #tasks, 1, -1 do if tasks[i] == task then table.remove(tasks, i) end end
end
function BM:UnscheduleOwner(owner, func)
    for i = #tasks, 1, -1 do
        local t = tasks[i]
        if t.owner == owner and (not func or t.func == func) then table.remove(tasks, i) end
    end
end
local schedAcc = 0
sched:SetScript("OnUpdate", function(self, el)
    schedAcc = schedAcc + el
    if schedAcc < 0.02 then return end
    schedAcc = 0
    local now = GetTime()
    local i = 1
    while i <= #tasks do
        local t = tasks[i]
        if t.at <= now then
            table.remove(tasks, i)
            local ok, err = pcall(t.func, unpack(t, 1, t.n))
            if not ok then geterrorhandler()(err) end
        else
            i = i + 1
        end
    end
    if #tasks == 0 then self:Hide() end
end)
Def("Schedule", function(_, delay, func, owner, ...) return BM:Schedule(delay, func, owner, ...) end)
Def("Unschedule", function(_, task) BM:Unschedule(task) end)
Def("UnscheduleOwner", function(_, owner, func) BM:UnscheduleOwner(owner, func) end)

-------------------------------------------------------------------------------
-- Eventos del juego propios (por si el nucleo no reparte alguno) y eventos propios
-------------------------------------------------------------------------------
local evFrame = CreateFrame("Frame")
local evHandlers = {}
evFrame:SetScript("OnEvent", function(_, event, ...)
    local list = evHandlers[event]
    if not list then return end
    for i = 1, #list do
        local ok, err = pcall(list[i], event, ...)
        if not ok then geterrorhandler()(err) end
    end
end)
-- fn(evento, ...)
function BM:On(event, fn)
    local list = evHandlers[event]
    if not list then list = {}; evHandlers[event] = list; evFrame:RegisterEvent(event) end
    list[#list + 1] = fn
end
-- C:RegisterEvent de la 5.0: fn(evento, ...)
Def("RegisterEvent", function(_, event, fn) BM:On(event, fn) end)

-- Evento propio para el resto de la Suite (y para WeakAuras via la Suite, si lo reparte)
function BM:Fire(event, ...)
    if C.Fire then
        local ok, err = pcall(C.Fire, C, event, ...)
        if not ok then geterrorhandler()(err) end
    end
end
Def("FireWA", function(_, event, ...) BM:Fire(event, ...) end)

function BM:Print(msg)
    if C.Print then C:Print(msg) else DEFAULT_CHAT_FRAME:AddMessage("|cffc8a45aCentinela|r: " .. tostring(msg)) end
end
function BM:Debug(...)
    if not (BM.db and BM.db.debug) then return end
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    DEFAULT_CHAT_FRAME:AddMessage("|cff888888[Centinela BM]|r " .. table.concat(parts, " "))
end
Def("Debug", function(_, ...) BM:Debug(...) end)

-------------------------------------------------------------------------------
-- Grupo
-------------------------------------------------------------------------------
local groupUnits, groupTargets = {}, {}
local function RebuildGroup()
    wipe(groupUnits); wipe(groupTargets)
    local raid = GetNumRaidMembers()
    if raid > 0 then
        for i = 1, raid do
            groupUnits[#groupUnits + 1] = "raid" .. i
            groupTargets[#groupTargets + 1] = "raid" .. i .. "target"
        end
    else
        groupUnits[1] = "player"; groupTargets[1] = "target"
        for i = 1, GetNumPartyMembers() do
            groupUnits[#groupUnits + 1] = "party" .. i
            groupTargets[#groupTargets + 1] = "party" .. i .. "target"
        end
    end
end
RebuildGroup()
BM:On("RAID_ROSTER_UPDATE", RebuildGroup)
BM:On("PARTY_MEMBERS_CHANGED", RebuildGroup)
BM:On("PLAYER_ENTERING_WORLD", RebuildGroup)
BM.groupUnits, BM.groupTargets = groupUnits, groupTargets

BM.BOSS_UNITS = { "boss1", "boss2", "boss3", "boss4" }
BM.SCAN_UNITS = { "boss1", "boss2", "boss3", "boss4", "target", "focus", "mouseover" }
Def("BOSS_UNITS", BM.BOSS_UNITS)
Def("SCAN_UNITS", BM.SCAN_UNITS)
Def("plateUnits", {})
if type(C_NamePlate) == "table" and C.plateUnits then
    local set = {}
    local function Rebuild() wipe(C.plateUnits); for u in pairs(set) do C.plateUnits[#C.plateUnits + 1] = u end end
    BM:On("NAME_PLATE_UNIT_ADDED", function(_, unit) if unit then set[unit] = true; Rebuild() end end)
    BM:On("NAME_PLATE_UNIT_REMOVED", function(_, unit) if unit then set[unit] = nil; Rebuild() end end)
end

Def("GetGroupUnits", function() return groupUnits end)
Def("GetGroupTargets", function() return groupTargets end)
Def("PetUnit", function(unit)
    if unit == "player" then return "pet" end
    return (unit:gsub("^(%a+)(%d+)$", "%1pet%2"))
end)
Def("GroupUnitByName", function(name)
    for i = 1, #groupUnits do if UnitName(groupUnits[i]) == name then return groupUnits[i] end end
end)
Def("FindUnitByGUID", function(guid)
    if not guid then return nil end
    for _, u in ipairs(BM.SCAN_UNITS) do if UnitGUID(u) == guid then return u end end
    for i = 1, #groupTargets do if UnitGUID(groupTargets[i]) == guid then return groupTargets[i] end end
    for i = 1, #groupUnits do local p = C.PetUnit(groupUnits[i]); if UnitGUID(p) == guid then return p end end
    for _, u in ipairs(C.plateUnits) do if UnitGUID(u) == guid then return u end end
end)
-- C.IsInGroup / C.IsInRaid los da el nucleo de la Suite (dependencia obligatoria)
Def("GetGroupChannel", function()
    if GetNumRaidMembers() > 0 then return "RAID" end
    if GetNumPartyMembers() > 0 then return "PARTY" end
end)
Def("IsLeaderOrAssist", function()
    if GetNumRaidMembers() > 0 then return IsRaidLeader() or IsRaidOfficer() end
    return true
end)
Def("GetRank", function(_, name)
    if GetNumRaidMembers() == 0 then return 1 end
    for i = 1, GetNumRaidMembers() do
        local n, rank = GetRaidRosterInfo(i)
        if n == name then return rank end
    end
    return 0
end)
Def("IsGroupInCombat", function()
    if UnitAffectingCombat("player") then return true end
    for i = 1, #groupUnits do if UnitAffectingCombat(groupUnits[i]) then return true end end
    return false
end)
Def("GetAliveFraction", function()
    local alive, total = 0, 0
    for i = 1, #groupUnits do
        local u = groupUnits[i]
        if UnitExists(u) and UnitIsConnected(u) then
            total = total + 1
            if not UnitIsDeadOrGhost(u) then alive = alive + 1 end
        end
    end
    if total == 0 then return UnitIsDeadOrGhost("player") and 0 or 1 end
    return alive / total
end)

-------------------------------------------------------------------------------
-- Rol del jugador (filtro por rol, idea de exBoss): "tank" | "healer" | "dps"
-------------------------------------------------------------------------------
local function TopTree()
    local best, bestPts = nil, -1
    for i = 1, (GetNumTalentTabs and GetNumTalentTabs() or 3) do
        local _, _, pts = GetTalentTabInfo(i)
        if pts and pts > bestPts then best, bestPts = i, pts end
    end
    return best, bestPts
end
function BM:DetectRole()
    if GetPartyAssignment and GetPartyAssignment("MAINTANK", "player") then return "tank" end
    local _, class = UnitClass("player")
    local tree, pts = TopTree()
    if not tree or pts <= 0 then return nil end
    if class == "WARRIOR" then return tree == 3 and "tank" or "dps"
    elseif class == "PALADIN" then return tree == 1 and "healer" or (tree == 2 and "tank" or "dps")
    elseif class == "PRIEST" then return tree == 3 and "dps" or "healer"
    elseif class == "SHAMAN" then return tree == 3 and "healer" or "dps"
    elseif class == "DRUID" then
        if tree == 3 then return "healer" end
        if tree == 2 then return (UnitPowerType("player") == 1) and "tank" or "dps" end
        return "dps"
    elseif class == "DEATHKNIGHT" then
        return (GetShapeshiftForm and GetShapeshiftForm() == 2) and "tank" or "dps"   -- presencia de Escarcha
    end
    return "dps"
end
-- Rol que manda: el elegido en las opciones o el detectado. nil = desconocido
function BM:PlayerRole()
    local r = BM.db and BM.db.role and BM.db.role.mine or "auto"
    if r == "auto" then return BM:DetectRole() end
    return r
end
API.PlayerRole = API.PlayerRole or function() return BM:PlayerRole() end
Def("IsTank", function(unit)
    unit = unit or "player"
    if unit == "player" then return BM:PlayerRole() == "tank" end
    if GetPartyAssignment and GetPartyAssignment("MAINTANK", unit) then return true end
    return false
end)

-- Valor por defecto de un aviso segun tu rol: C.RoleFilter("tank", "healer"). Filtro apagado o rol desconocido = si
Def("RoleFilter", function(...)
    local want = {}
    for i = 1, select("#", ...) do want[select(i, ...)] = true end
    local f = function()
        if BM.db and BM.db.role and not BM.db.role.filter then return true end
        local role = BM:PlayerRole()
        return role == nil or want[role] == true
    end
    BM.roleOf = BM.roleOf or setmetatable({}, { __mode = "k" })
    BM.roleOf[f] = want
    return f
end)

-------------------------------------------------------------------------------
-- Dificultad: { key = "n10"|"h25"|"n5"|"h5"|"n40"..., heroic, size }
-------------------------------------------------------------------------------
function BM:GetDifficulty()
    local _, kind, diff, _, maxPlayers, dynDiff, isDyn = GetInstanceInfo()
    local size, heroic = maxPlayers or 5, false
    if kind == "raid" then
        heroic = (isDyn and dynDiff == 1) or diff == 3 or diff == 4
        size = (maxPlayers and maxPlayers > 0) and maxPlayers or ((diff == 2 or diff == 4) and 25 or 10)
    elseif kind == "party" then
        size, heroic = 5, diff == 2
    else
        size = (GetNumRaidMembers() > 0) and 25 or 5
    end
    return { key = (heroic and "h" or "n") .. size, heroic = heroic, size = size, mythic = false }
end
Def("GetDifficulty", function() return BM:GetDifficulty() end)
Def("DifficultyLabel", function(_, d)
    d = d or BM:GetDifficulty()
    local key = d.key or "n5"
    local v = NS.LOpt("DIFF_" .. key)
    if v then return v end
    return (d.heroic and L.DIFF_HEROIC or L.DIFF_NORMAL) .. " " .. (d.size or "")
end)

-- C:InstanceInfo() del contrato, por si el nucleo aun no la tiene
Def("InstanceInfo", function()
    local name, kind, difficulty, _, size = GetInstanceInfo()
    return { name = name, type = kind, difficulty = difficulty, size = size, mapID = nil }
end)

-- ID del bloqueo de la instancia actual (nil si aun no hay)
function BM:LockoutId()
    local name, kind, _, _, maxPlayers = GetInstanceInfo()
    if kind ~= "raid" and kind ~= "party" then return nil end
    local diff = BM:GetDifficulty()
    for i = 1, (GetNumSavedInstances and GetNumSavedInstances() or 0) do
        local sName, sId, _, sDiff, locked, _, _, _, sMax = GetSavedInstanceInfo(i)
        if sName == name and locked and (not sMax or sMax == maxPlayers or sMax == diff.size) then
            return tostring(sId), sDiff
        end
    end
end

-------------------------------------------------------------------------------
-- Sonidos
-------------------------------------------------------------------------------
BM.SOUNDS = {
    { key = "none", file = nil },
    { key = "raidwarning", file = "Sound\\Interface\\RaidWarning.wav" },
    { key = "readycheck", file = "Sound\\Interface\\ReadyCheck.wav" },
    { key = "alarm1", file = "Sound\\Interface\\AlarmClockWarning1.wav" },
    { key = "alarm2", file = "Sound\\Interface\\AlarmClockWarning2.wav" },
    { key = "alarm3", file = "Sound\\Interface\\AlarmClockWarning3.wav" },
    { key = "bell", file = "Sound\\Doodad\\BellTollAlliance.wav" },
    { key = "horn", file = "Sound\\Events\\gruntling_horn_bb.wav" },
    { key = "levelup", file = "Sound\\Interface\\LevelUp.wav" },
    { key = "pvpflag", file = "Sound\\Spells\\PVPFlagTaken.wav" },
    { key = "quest", file = "Sound\\Interface\\iQuestComplete.wav" },
    { key = "gong", file = "Sound\\Doodad\\G_GongTroll01.wav" },
}
local soundByKey = {}
for _, s in ipairs(BM.SOUNDS) do soundByKey[s.key] = s.file end
function BM:PlaySound(key)
    if not key or key == "none" or (BM.db and BM.db.sound == false) then return end
    local file = soundByKey[key] or key
    if type(file) == "string" and file ~= "" then
        PlaySoundFile(file, BM.db and BM.db.soundChannel or "Master")
    end
end
Def("PlaySound", function(_, key) BM:PlaySound(key) end)

-------------------------------------------------------------------------------
-- Aspecto comun (Kit Forever del nucleo, con respaldo propio)
-------------------------------------------------------------------------------
BM.COLORS = {
    bronze = { 0.78, 0.64, 0.35 }, red = { 0.55, 0.08, 0.06 }, bg = { 0.06, 0.05, 0.04, 0.95 }, text = { 0.95, 0.9, 0.8 },
    ok = { 0.35, 0.9, 0.4 }, bad = { 1, 0.35, 0.3 }, dim = { 0.6, 0.57, 0.5 },
}
function BM:Font() return (C.Kit and C.Kit.FONT) or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF" end
function BM:BarTexture() return (C.Kit and C.Kit.BAR) or (BM.MEDIA .. "bar") end
function BM:SetFont(fs, size, flags) fs:SetFont(BM:Font(), size or 12, flags or "OUTLINE") end
function BM:Holder(key)
    if C.Holder then
        local ok, f = pcall(C.Holder, C, key)
        if ok and f then return f end
    end
    return UIParent
end
-- Fondo Forever: oscuro con borde de bronce de 1 px
function BM:Backdrop(f, alpha, border)
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
                    insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    local bg, b = BM.COLORS.bg, border or BM.COLORS.bronze
    f:SetBackdropColor(bg[1], bg[2], bg[3], alpha or bg[4])
    f:SetBackdropBorderColor(b[1], b[2], b[3], 0.9)
end

-- Marco movible: modo edicion de la Suite si esta; si no, Mayus+arrastrar y la posicion en db
function BM:Movable(f, label, key, point)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    local db = BM.db and BM.db.points
    local saved = db and db[key]
    local p = saved or point
    if p then f:ClearAllPoints(); f:SetPoint(p[1], UIParent, p[2], p[3], p[4]) end
    if C.EditMode and C.EditMode.Register then
        local ok = pcall(C.EditMode.Register, C.EditMode, f, label, "bossmods." .. key)
        if ok then f.cenEdit = true; return end
    end
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) if IsShiftKeyDown() or BM.unlocked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local a, _, b, x, y = self:GetPoint(1)
        if BM.db then BM.db.points[key] = { a, b, x, y } end
    end)
end

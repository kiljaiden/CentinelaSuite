--[[
    Centinela Damage Meter - núcleo propio (no necesita la Suite).
    Creado por Don Arequipa - Líder de la Comunidad Wargames.

    Global propio: CentinelaMeter (M). Variables guardadas: CentinelaMeterDB.
    Si la Suite (Centinela) está cargada, se registran sus páginas y se usa su aspecto; si no, todo es propio.
]]
local _, NS = ...
local L = NS.L

local M = { VERSION = "6.0.0", AUTHOR = "Creado por Don Arequipa - Líder de la Comunidad Wargames", L = L }
CentinelaMeter = M
NS.M = M

local floor, format, abs = math.floor, string.format, math.abs

-------------------------------------------------------------------------------
-- Ajustes por defecto
-------------------------------------------------------------------------------
M.defaults = {
    enabled = true,
    hidden = false,            -- ventanas ocultas a mano (los datos se siguen recogiendo)
    hideOOC = false,           -- autoocultar fuera de combate
    hideSolo = false,          -- ocultar si no estás en grupo
    locked = false,
    snap = true,               -- encajar con otras ventanas
    scale = 1,
    alpha = 1,
    bgAlpha = 0.85,
    updateInterval = 0.5,      -- refresco de las ventanas (s)
    -- barras
    barHeight = 16,
    barSpacing = 1,
    texture = "Centinela",
    font = "Centinela",
    fontSize = 11,
    fontOutline = "",
    titleHeight = 18,
    classColors = true,
    showIcons = true,
    showRank = true,
    showNumber = true,
    showPercent = true,
    showRate = true,
    showSelf = true,           -- tu barra siempre a la vista
    tooltips = true,
    -- datos
    maxSegments = 15,          -- combates en la lista de la sesión
    savedSegments = 5,         -- combates que se guardan al salir
    saveTotal = true,
    keepTrash = true,          -- guardar combates contra morralla
    activeTime = false,        -- DPS/HPS por tiempo activo (si no, por duración del combate)
    healAbsorbs = true,        -- la sanación incluye las absorciones
    resetOnInstance = "ask",   -- "ask" | "yes" | "no"
    deathEvents = 15,          -- golpes/curas guardados antes de cada muerte
    reportLines = 10,
    reportChannel = "PARTY",
    windows = {
        { mode = "damage", segment = "current", w = 230, h = 170, x = nil, y = nil },
    },
}

-------------------------------------------------------------------------------
-- Utilidades
-------------------------------------------------------------------------------
function M:Print(...)
    local msg = "|cffc8a45aCentinela|r Damage Meter: "
    for i = 1, select("#", ...) do msg = msg .. tostring((select(i, ...))) .. " " end
    DEFAULT_CHAT_FRAME:AddMessage(msg)
end

function M.Short(n)
    n = n or 0
    local a = abs(n)
    if a >= 1e9 then return format("%.2fB", n / 1e9) end
    if a >= 1e6 then return format("%.2fM", n / 1e6) end
    if a >= 1e4 then return format("%.1fK", n / 1e3) end
    return tostring(floor(n + 0.5))
end

function M.Time(s)
    s = floor((s or 0) + 0.5)
    if s >= 3600 then return format("%d:%02d:%02d", floor(s / 3600), floor(s / 60) % 60, s % 60) end
    return format("%d:%02d", floor(s / 60), s % 60)
end

function M.Strip(s)
    s = string.gsub(s or "", "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(s, "|T.-|t", "")
    return s
end

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            if k ~= "windows" or dst[k] == nil then dst[k] = CopyDefaults(v, dst[k]) end
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end
M.CopyDefaults = CopyDefaults

-- Color de clase (usa CUSTOM_CLASS_COLORS si otro addon lo da)
function M.ClassColor(class)
    if not class then return nil end
    local t = (CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[class]) or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[class])
    return t
end

-------------------------------------------------------------------------------
-- Temporizadores propios (un solo OnUpdate; sin C_Timer)
-------------------------------------------------------------------------------
local timers = {}
local clock = CreateFrame("Frame")
local function ClockUpdate(_, el)
    local n = #timers
    if n == 0 then clock:Hide() return end
    local now = GetTime()
    for i = n, 1, -1 do
        local t = timers[i]
        if t.cancelled then
            table.remove(timers, i)
        elseif now >= t.at then
            if t.every then t.at = now + t.every else table.remove(timers, i) end
            local ok, err = pcall(t.fn)
            if not ok then geterrorhandler()(err) end
        end
    end
end
clock:SetScript("OnUpdate", ClockUpdate)
clock:Hide()

local function Cancel(self) self.cancelled = true end
function M:After(sec, fn)
    local t = { at = GetTime() + sec, fn = fn, Cancel = Cancel }
    timers[#timers + 1] = t
    clock:Show()
    return t
end
function M:Ticker(sec, fn)
    local t = { at = GetTime() + sec, every = sec, fn = fn, Cancel = Cancel }
    timers[#timers + 1] = t
    clock:Show()
    return t
end

-------------------------------------------------------------------------------
-- Eventos propios (un marco; varios oyentes por evento)
-------------------------------------------------------------------------------
local listeners = {}
local events = CreateFrame("Frame")
M.eventFrame = events
events:SetScript("OnEvent", function(_, ev, ...)
    local list = listeners[ev]
    if not list then return end
    for i = 1, #list do list[i](ev, ...) end
end)
function M:On(ev, fn)
    local list = listeners[ev]
    if not list then list = {}; listeners[ev] = list; events:RegisterEvent(ev) end
    list[#list + 1] = fn
end

-------------------------------------------------------------------------------
-- Grupo
-------------------------------------------------------------------------------
local units = {}
-- Lista de unidades del grupo (tabla reutilizada: no guardarla)
function M:GroupUnits()
    for i = #units, 1, -1 do units[i] = nil end
    local nr = GetNumRaidMembers()
    if nr > 0 then
        for i = 1, nr do units[#units + 1] = "raid" .. i end
    else
        units[1] = "player"
        for i = 1, GetNumPartyMembers() do units[#units + 1] = "party" .. i end
    end
    return units
end

function M:InGroup() return GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0 end

function M:PetUnit(u)
    if u == "player" then return "pet" end
    local n = string.match(u, "^raid(%d+)$")
    if n then return "raidpet" .. n end
    n = string.match(u, "^party(%d+)$")
    if n then return "partypet" .. n end
    return nil
end

-- ¿Alguien del grupo está en combate?
function M:GroupInCombat()
    if UnitAffectingCombat("player") then return true end
    local list = M:GroupUnits()
    for i = 1, #list do
        local u = list[i]
        if UnitAffectingCombat(u) then return true end
        local p = M:PetUnit(u)
        if p and UnitAffectingCombat(p) then return true end
    end
    return false
end

-------------------------------------------------------------------------------
-- La Suite (opcional)
-------------------------------------------------------------------------------
function M:Suite()
    local C = _G.Centinela
    if type(C) == "table" and type(C.RegisterAddon) == "function" then return C end
    return nil
end

function M:Kit()
    local C = M:Suite()
    return C and type(C.Kit) == "table" and C.Kit or nil
end

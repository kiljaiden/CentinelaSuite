--[[
    Centinela Suite 6 - Eventos, temporizadores y registro de combate
      C:Listen(evento, fn, dueño?) / C:Unlisten(evento, dueñoOfn) / C:Fire(evento, ...)
      C:After(seg, fn, ...) / C:Ticker(seg, fn, veces?)   (un solo marco OnUpdate)
      C:OnCombatLog(subevento | {subeventos} | "*", fn)     (una sola escucha del registro de combate)
]]
local C = Centinela

-------------------------------------------------------------------------------
-- Eventos del juego y propios
-------------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame", "CentinelaEventFrame")
local listeners = {}      -- evento -> { {fn, owner}, ... }
local registered = {}     -- eventos del juego ya apuntados en el marco
local firing = {}         -- evento -> profundidad (para quitar con seguridad mientras se reparte)

local function IsCustom(event)
    return event:sub(1, 10) == "CENTINELA_"
end

local function Compact(list)
    for i = #list, 1, -1 do
        if list[i].dead then table.remove(list, i) end
    end
end

local function Dispatch(event, ...)
    local list = listeners[event]
    if not list then return 0 end
    firing[event] = (firing[event] or 0) + 1
    local n = #list
    for i = 1, n do
        local h = list[i]
        if h and not h.dead then
            local ok, err = pcall(h.fn, ...)
            if not ok then geterrorhandler()(err) end
        end
    end
    firing[event] = firing[event] - 1
    if firing[event] == 0 then Compact(list) end
    return n
end

eventFrame:SetScript("OnEvent", function(_, event, ...) Dispatch(event, ...) end)

function C:Listen(event, fn, owner)
    if type(event) ~= "string" or type(fn) ~= "function" then return end
    local list = listeners[event]
    if not list then list = {}; listeners[event] = list end
    for i = 1, #list do
        if list[i].fn == fn and not list[i].dead then return end
    end
    list[#list + 1] = { fn = fn, owner = owner }
    if not IsCustom(event) and not registered[event] then
        registered[event] = true
        pcall(eventFrame.RegisterEvent, eventFrame, event)
    end
end

function C:Unlisten(event, who)
    local list = listeners[event]
    if not list then return end
    for i = 1, #list do
        local h = list[i]
        if h.owner == who or h.fn == who then h.dead = true end
    end
    if (firing[event] or 0) == 0 then Compact(list) end
    if #list == 0 and registered[event] then
        registered[event] = nil
        eventFrame:UnregisterEvent(event)
    end
end

function C:Fire(event, ...)
    return Dispatch(event, ...)
end

-------------------------------------------------------------------------------
-- Temporizadores (no hay C_Timer en 3.3.5)
-------------------------------------------------------------------------------
local timers = {}
local timerFrame = CreateFrame("Frame")
timerFrame:Hide()

local Handle = {}
Handle.__index = Handle
function Handle:Cancel() self.cancelled = true end
function Handle:IsCancelled() return self.cancelled and true or false end

local function Add(h)
    timers[#timers + 1] = h
    timerFrame:Show()
    return h
end

function C:After(delay, fn, ...)
    local h = setmetatable({ at = GetTime() + (tonumber(delay) or 0), fn = fn, n = select("#", ...), args = { ... } }, Handle)
    return Add(h)
end

function C:Ticker(interval, fn, iterations)
    interval = math.max(0.01, tonumber(interval) or 1)
    local h = setmetatable({ at = GetTime() + interval, fn = fn, every = interval, left = iterations }, Handle)
    return Add(h)
end

timerFrame:SetScript("OnUpdate", function(self)
    local now = GetTime()
    local i = 1
    while i <= #timers do
        local h = timers[i]
        if h.cancelled then
            table.remove(timers, i)
        elseif h.at <= now then
            local ok, err
            if h.every then
                ok, err = pcall(h.fn, h)
                if h.left then h.left = h.left - 1; if h.left <= 0 then h.cancelled = true end end
                h.at = now + h.every
                i = i + 1
            else
                table.remove(timers, i)
                h.cancelled = true
                ok, err = pcall(h.fn, unpack(h.args, 1, h.n))
            end
            if not ok then geterrorhandler()(err) end
        else
            i = i + 1
        end
    end
    if #timers == 0 then self:Hide() end
end)

-------------------------------------------------------------------------------
-- Registro de combate: una sola escucha que reparte por subevento.
-- fn(timestamp, subevento, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, ...)   (argumentos de 3.3.5)
-------------------------------------------------------------------------------
local bySub, all = {}, {}
local clogFrame = CreateFrame("Frame")
local clogOn = false

local function Run(list, ...)
    local n = #list
    for i = 1, n do
        local h = list[i]
        if h and not h.cancelled then
            local ok, err = pcall(h.fn, ...)
            if not ok then geterrorhandler()(err) end
        end
    end
end

local function Clean(list)
    for i = #list, 1, -1 do if list[i].cancelled then table.remove(list, i) end end
end

clogFrame:SetScript("OnEvent", function(_, _, timestamp, sub, ...)
    local list = bySub[sub]
    if list then Run(list, timestamp, sub, ...) end
    if all[1] then Run(all, timestamp, sub, ...) end
end)

local ClogHandle = {}
ClogHandle.__index = ClogHandle
function ClogHandle:Cancel()
    self.cancelled = true
    for _, l in ipairs(self.lists) do Clean(l) end
end

function C:OnCombatLog(subs, fn)
    if type(fn) ~= "function" then return end
    if not clogOn then
        clogOn = true
        clogFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
    local h = setmetatable({ fn = fn, lists = {} }, ClogHandle)
    if subs == "*" or subs == nil then
        all[#all + 1] = h
        h.lists[1] = all
        return h
    end
    if type(subs) == "string" then subs = { subs } end
    for _, sub in ipairs(subs) do
        local list = bySub[sub]
        if not list then list = {}; bySub[sub] = list end
        list[#list + 1] = h
        h.lists[#h.lists + 1] = list
    end
    return h
end

-- Quitar por función (además de handle:Cancel())
function C:OffCombatLog(subs, fn)
    local function Off(list)
        if not list then return end
        for _, h in ipairs(list) do if h.fn == fn then h.cancelled = true end end
        Clean(list)
    end
    if subs == "*" or subs == nil then Off(all) return end
    if type(subs) == "string" then subs = { subs } end
    for _, sub in ipairs(subs) do Off(bySub[sub]) end
end

-------------------------------------------------------------------------------
-- Grupo e instancia
-------------------------------------------------------------------------------
function C.IsInGroup()
    return (GetNumRaidMembers() or 0) > 0 or (GetNumPartyMembers() or 0) > 0
end

function C.IsInRaid()
    return (GetNumRaidMembers() or 0) > 0
end

-- { name, type, difficulty, difficultyName, size, mapID, heroic, dynamic }
function C:InstanceInfo()
    local name, itype, diff, diffName, maxPlayers, dynDiff, isDynamic = GetInstanceInfo()
    itype = itype or "none"
    diff = diff or 1
    local heroic
    if itype == "raid" then
        heroic = diff >= 3 or (isDynamic and dynDiff == 1) or false
    elseif itype == "party" then
        heroic = diff >= 2
    else
        heroic = false
    end
    local size = maxPlayers
    if not size or size == 0 then
        if itype == "raid" then size = (diff == 2 or diff == 4) and 25 or 10
        elseif itype == "party" then size = 5
        else size = 0 end
    end
    local mapID
    if GetCurrentMapAreaID then
        if not (WorldMapFrame and WorldMapFrame:IsShown()) and SetMapToCurrentZone then SetMapToCurrentZone() end
        mapID = GetCurrentMapAreaID()
    end
    return {
        name = name, type = itype, difficulty = diff, difficultyName = diffName, size = size,
        mapID = mapID, heroic = heroic and true or false, dynamic = isDynamic and true or false,
    }
end

--[[
    Centinela Suite 6 - Quién tiene en objetivo a quién
      C.Objetivos:List(guid)  -> { { name, class, me }, ... } ordenada (tú primero), vacía si nadie
      C.Objetivos:Count(guid) -> número
      C.Objetivos.Text(n)     -> número con color (blanco, ámbar desde 5, rojo desde 10)
      C.Objetivos:Tooltip(marco, guid, título)
    Una sola pasada por la banda cada 0,2 s como mucho, la pida quien la pida (marcos de unidad y adds del encuentro).
]]
local C = Centinela
local L = C.L

C:AddLocale("esES", { TCOUNT_TITLE = "Lo tienen en objetivo", TCOUNT_NONE = "Nadie del grupo" })
C:AddLocale("enUS", { TCOUNT_TITLE = "Targeted by", TCOUNT_NONE = "Nobody in the group" })

local T = { by = {} }
C.Objetivos = T

local EMPTY = {}
local RAID, PARTY = {}, { { "player", "target" } }
for i = 1, 40 do RAID[i] = { "raid" .. i, "raid" .. i .. "target" } end
for i = 1, 4 do PARTY[i + 1] = { "party" .. i, "party" .. i .. "target" } end

local function ByName(a, b)
    if a.me ~= b.me then return a.me end
    return a.name < b.name
end

local last = -1
local function Scan()
    local now = GetTime()
    if now - last < 0.2 then return end
    last = now
    wipe(T.by)
    local raid = GetNumRaidMembers() or 0
    local tokens, n = PARTY, 1 + (GetNumPartyMembers() or 0)
    if raid > 0 then tokens, n = RAID, raid end
    for i = 1, n do
        local unit, target = tokens[i][1], tokens[i][2]
        local guid = UnitGUID(target)
        local name = guid and UnitName(unit)
        if name then
            local e = T.by[guid]
            if not e then e = {}; T.by[guid] = e end
            local _, class = UnitClass(unit)
            e[#e + 1] = { name = name, class = class, me = UnitIsUnit(unit, "player") and true or false }
        end
    end
end

function T:List(guid)
    if not guid then return EMPTY end
    Scan()
    local e = T.by[guid]
    if not e then return EMPTY end
    if not e.sorted then e.sorted = true; table.sort(e, ByName) end
    return e
end
function T:Count(guid) return #T:List(guid) end

function T.Text(n)
    local col = (n >= 10 and "|cffff5544") or (n >= 5 and "|cffffbb33") or "|cffffffff"
    return col .. n .. "|r"
end
function T.ColoredName(e)
    local c = RAID_CLASS_COLORS[e.class or ""]
    if not c then return e.name end
    return string.format("|cff%02x%02x%02x%s|r", c.r * 255, c.g * 255, c.b * 255, e.name)
end
-- guid: uno o una lista de varios (una fila que junta a muchos adds iguales)
function T:Tooltip(owner, guid, title)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    if title then GameTooltip:AddLine(title, 1, 1, 1) end
    GameTooltip:AddLine(L.TCOUNT_TITLE, 1, 0.82, 0)
    local list = type(guid) ~= "table" and T:List(guid) or {}
    if type(guid) == "table" then
        for _, g in ipairs(guid) do for _, e in ipairs(T:List(g)) do list[#list + 1] = e end end
    end
    if #list == 0 then GameTooltip:AddLine(L.TCOUNT_NONE, 0.7, 0.7, 0.7) end
    for _, e in ipairs(list) do GameTooltip:AddLine(T.ColoredName(e)) end
    GameTooltip:Show()
end

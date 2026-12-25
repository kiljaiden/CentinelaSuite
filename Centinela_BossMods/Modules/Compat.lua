--[[
    Centinela 6 - ayudas que usan los jefes trasladados de la 5.0 (Modules\WotLK\ICC, RS, mazmorras...).
    Se carga antes que los modulos (Modules\Modulos.xml). Solo pone lo que el nucleo o el motor NO tengan ya:
    si Centinela / Centinela_BossMods lo definen, manda lo suyo. Todo es de 3.3.5a.
    Fuente: tools/jefes_a_mano/Compat.lua (tools/gen_jefes6.js lo copia aqui).
]]
local C = Centinela
if not C then return end

local function def(name, value) if rawget(C, name) == nil then C[name] = value end end

-- Hechizos
def("SpellName", function(id)
    if not id then return "" end
    local name = GetSpellInfo(id)
    return name or ("#" .. tostring(id))
end)
def("SpellIcon", function(id)
    if not id then return nil end
    if type(id) == "string" then return id end
    local _, _, icon = GetSpellInfo(id)
    return icon
end)

-- Nombres y colores
local function classRGB(nameOrUnit)
    local _, class = UnitClass(nameOrUnit or "")
    local c = class and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end
def("ColorName", function(name)
    if not name then return "?" end
    local _, class = UnitClass(name)
    local c = class and RAID_CLASS_COLORS[class]
    if c then return string.format("|cff%02x%02x%02x%s|r", c.r * 255, c.g * 255, c.b * 255, name) end
    return name
end)
def("ClassColorName", function(name)
    if not name then return "?" end
    if name == UnitName("player") then return "|cffff3333" .. ((C.L and C.L.YOU) or "YOU") .. "|r" end
    return C.ColorName(name)
end)
def("ShortNumber", function(n)
    n = n or 0
    if n >= 1000000 then return string.format("%.2fM", n / 1000000) end
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    return tostring(math.floor(n + 0.5))
end)
def("StripCodes", function(text)
    return (text or ""):gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end)
def("ToSet", function(list)
    local s = {}
    for _, v in ipairs(list or {}) do s[v] = true end
    return s
end)

-- Grupo
local function groupUnits()
    local out, raid = {}, GetNumRaidMembers()
    if raid > 0 then for i = 1, raid do out[#out + 1] = "raid" .. i end
    else
        out[1] = "player"
        for i = 1, GetNumPartyMembers() do out[#out + 1] = "party" .. i end
    end
    return out
end
if rawget(C, "GetGroupUnits") == nil then function C:GetGroupUnits() return groupUnits() end end
if rawget(C, "GetGroupTargets") == nil then
    function C:GetGroupTargets()
        local out = {}
        for _, u in ipairs(groupUnits()) do out[#out + 1] = (u == "player" and "" or u) .. "target" end
        return out
    end
end
def("PetUnit", function(unit)
    if unit == "player" then return "pet" end
    return (unit:gsub("^(%a+)(%d+)$", "%1pet%2"))
end)
def("GroupUnitByName", function(name)
    for _, u in ipairs(C:GetGroupUnits()) do if UnitName(u) == name then return u end end
    return nil
end)
def("FindUnitByGUID", function(guid)
    if not guid then return nil end
    for _, u in ipairs({ "boss1", "boss2", "boss3", "boss4", "target", "focus", "mouseover" }) do
        if UnitGUID(u) == guid then return u end
    end
    for _, u in ipairs(C:GetGroupTargets()) do if UnitGUID(u) == guid then return u end end
    for _, u in ipairs(C:GetGroupUnits()) do local p = C.PetUnit(u); if UnitGUID(p) == guid then return p end end
    return nil
end)
-- id de criatura de un GUID de 3.3.5 ("0xF130XXXX........")
def("GetCID", function(guid)
    if type(guid) ~= "string" or #guid < 12 then return 0 end
    local high = tonumber(guid:sub(3, 5), 16)
    if not high then return 0 end
    local t = high % 16
    if t == 3 or t == 5 then return tonumber(guid:sub(9, 12), 16) or 0 end
    return 0
end)
if rawget(C, "GetGroupChannel") == nil then
    function C:GetGroupChannel()
        if GetNumRaidMembers() > 0 then return "RAID" end
        if GetNumPartyMembers() > 0 then return "PARTY" end
        return nil
    end
end
if rawget(C, "IsLeaderOrAssist") == nil then
    function C:IsLeaderOrAssist()
        if GetNumRaidMembers() > 0 then return IsRaidLeader() or IsRaidOfficer() end
        return true
    end
end
def("IsTank", function(unit)
    unit = unit or "player"
    if GetPartyAssignment and GetPartyAssignment("MAINTANK", unit) then return true end
    return false
end)

-- Eventos del juego con la firma de la 5.0: fn(evento, ...)
if rawget(C, "RegisterEvent") == nil then
    function C:RegisterEvent(event, fn)
        if C.Listen then C:Listen(event, function(...) fn(event, ...) end, "Centinela_BossMods_Jefes") end
    end
end

-- C.API de la 5.0: en 3.3.5 son las funciones del propio juego
C.API = C.API or {}
for _, n in ipairs({ "UnitDebuff", "UnitBuff", "UnitAura", "GetSpellInfo", "GetNumRaidMembers", "GetNumPartyMembers",
    "UnitMana", "UnitManaMax", "IsRaidOfficer", "IsRaidLeader", "IsPartyLeader" }) do
    if C.API[n] == nil then C.API[n] = _G[n] end
end
if C.API.CastEventSpell == nil then C.API.CastEventSpell = function(name, _, _, _, spellId) return name, spellId end end
if C.API.NpcId == nil then C.API.NpcId = C.GetCID end

-- Listas que la 5.0 tenia en el nucleo (encuentros en curso, modulos pasivos)
def("activeMods", {})
def("passiveMods", {})

-------------------------------------------------------------------------------
-- Paneles de jefe (mod:NewPanel): ayudas y ajustes
-------------------------------------------------------------------------------
-- Colores y tiempos que usaban los paneles de la 5.0 (C.Panels.ClassColor...)
def("PanelUtil", {
    ClassColor = classRGB,
    ClassColorOf = function(class)
        local c = class and RAID_CLASS_COLORS[class]
        if c then return c.r, c.g, c.b end
        return 1, 1, 1
    end,
    PctColor = function(p, low, mid)
        if p < (low or 30) then return "|cffff4444" elseif p < (mid or 60) then return "|cffffcc33" end
        return "|cff55ff55"
    end,
    Time = function(sec)
        sec = math.max(0, sec or 0)
        if sec >= 60 then return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60)) end
        return string.format("%d s", math.floor(sec + 0.5))
    end,
})

-- Ajustes del panel de un jefe: los de la 5.0 (C.db.panels.<clave>) pasan a opciones del propio jefe.
-- C.PanelSettings(mod, valores, { clave = funcionTexto, ... }) -> d   (d.clave lee la opcion "panel_clave" o el valor)
-- Solo las claves con texto salen como opcion en la pagina del jefe; las demas son fijas.
def("PanelSettings", function(mod, defaults, labels)
    for key, label in pairs(labels or {}) do
        if type(defaults[key]) == "boolean" then mod:AddOption("panel_" .. key, defaults[key], label, "misc") end
    end
    return setmetatable({}, { __index = function(_, k)
        if labels and labels[k] and type(defaults[k]) == "boolean" then
            local v = mod:GetOption("panel_" .. k)
            if v ~= nil then return v end
        end
        return defaults[k]
    end })
end)

-- Aviso especial con texto libre (lo que hacian C.Warnings:ShowSpecial / :Show en la 5.0)
def("ShowSpecialText", function(mod, text, icon, sound)
    if C.Warnings and C.Warnings.ShowSpecial then
        C.Warnings:ShowSpecial(text, icon, sound)
    elseif RaidNotice_AddMessage and RaidWarningFrame then
        RaidNotice_AddMessage(RaidWarningFrame, text, ChatTypeInfo["RAID_WARNING"])
    end
end)
def("ShowWarningText", function(mod, text, icon, color, sound)
    if C.Warnings and C.Warnings.Show then
        C.Warnings:Show(text, icon, color or { 1, 1, 1 }, sound, false, true)
    elseif RaidNotice_AddMessage and RaidBossEmoteFrame then
        RaidNotice_AddMessage(RaidBossEmoteFrame, text, ChatTypeInfo["RAID_BOSS_EMOTE"])
    end
end)

-- Circulo sobre la cabeza de una habilidad del jefe. Con el motor 6.0: interruptor «Circulo» del jefe (mod:Circle);
-- la marca la sigue poniendo el modulo con C.HeadMarks:Set(clave, ...). Si el motor aun usa fuentes (5.0), se registra.
def("CircleSource", function(mod, key, spellId, opts)
    opts = opts or {}
    -- "manual": el modulo pone sus marcas con C.HeadMarks:Set(clave, ...); el interruptor «Circulo» de la
    -- habilidad (pagina del jefe) manda tambien sobre esa clave
    local circle
    if mod.Circle then circle = mod:Circle(spellId, { default = opts.default ~= false, kind = opts.kind or "manual", label = opts.label }) end
    if C.HeadMarks and C.HeadMarks.RegisterSource then
        C.HeadMarks:RegisterSource(key, { label = opts.label, icon = spellId, default = opts.default, boss = mod.id, circle = circle })
    end
end)
if not C.HeadMarks then
    local noop = function() end
    C.HeadMarks = { Set = noop, Remove = noop, Clear = noop }
end

-- Un solo panel por jefe (mod:NewPanel, pegado a sus barras y solo en su combate). Si el modulo tenia varios
-- paneles o barras de encuentro en la 5.0, aqui se juntan en orden: las barras arriba, luego cada panel con su titulo.
-- Linea: { izquierda, derecha, r, g, b, icon =, pct = 0..1 (barra de fondo), barColor = {r,g,b}, header = true }
def("BossPanel", function(mod, title, fn, first)
    local list = mod._c6panel
    if not list then
        list = {}
        mod._c6panel = list
        local function lines(out, now)
            now = now or GetTime()
            local shown = 0
            for _, p in ipairs(list) do
                local n = #out
                local ok, err = pcall(p.fn, out, now)
                if not ok then geterrorhandler()(err) end
                if #out > n then
                    shown = shown + 1
                    if shown > 1 and p.title and not p.bar then table.insert(out, n + 1, { p.title, "", header = true }) end
                end
            end
        end
        if mod.NewPanel then mod:NewPanel(title, lines) end
    end
    local entry = { title = title, fn = fn, bar = first }
    if first then table.insert(list, 1, entry) else list[#list + 1] = entry end
end)

-- Barra de encuentro de la 5.0 (C.EncounterBars:Register: Libramorte, Valithria, Lady, Halion) -> linea con barra del panel
local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
def("EncounterBarPanel", function(mod, def)
    local defaults = def.defaults or {}
    local central = C.BM and C.BM.Central
    if central then central:Register(mod, def) end          -- arriba, en el centro; apagada, vuelve al panel del jefe
    C.BossPanel(mod, def.title and def.title() or def.key, function(out, now)
        if central and central:Enabled() then return end
        if def.active and not def.active() then return end
        local s = {}
        if def.update(s, defaults, now) == false or not s.value or not s.max or s.max <= 0 then return end
        local pct = math.max(0, math.min(1, s.value / s.max))
        local color = s.color
        if not color and defaults.colorLow and defaults.colorHigh then
            local mid = defaults.colorMid or defaults.colorHigh
            color = pct < 0.5 and mix(defaults.colorLow, mid, pct * 2) or mix(mid, defaults.colorHigh, (pct - 0.5) * 2)
        end
        local icon = s.leftIcon
        if type(icon) == "number" then icon = C.SpellIcon(icon) end
        local left = s.center or (def.title and def.title()) or ""
        if s.leftText and s.leftText ~= "" then left = left .. "  |cffff5555" .. s.leftText .. "|r" end
        if s.rightText and s.rightText ~= "" then left = left .. "  |cffff5555" .. s.rightText .. "|r" end
        out[#out + 1] = { left, s.valueText or string.format("%.0f%%", pct * 100), icon = icon, pct = pct,
                          barColor = color or { 0.78, 0.64, 0.35 } }
        if s.sub then
            out[#out + 1] = { "", string.format("%.0f s", (defaults.period or 15) * s.sub), pct = s.sub,
                              barColor = s.subWarn and { 1, 0.3, 0.2 } or { 0.6, 0.6, 0.6 } }
        end
    end, true)
end)

--[[
    Centinela Suite 6 - Inicio del global
    Crea `Centinela` (C), los textos (C.L) y las utilidades más básicas.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local ADDON = ...

local C = {}
_G.Centinela = C

C.ADDON = ADDON or "Centinela"
C.VERSION = "6.9.0"
C.VERSION_NUM = 60000
C.AUTHOR = "Creado por Don Arequipa - Líder de la Comunidad Wargames"
C.TITLE = "|cffc8a45aCentinela|r Suite"
C.MEDIA = "Interface\\AddOns\\Centinela\\Media\\"
C.LOGO = C.MEDIA .. "logo_round"
C.LOGO_BANNER = C.MEDIA .. "logo_banner"
C.WHITE = "Interface\\Buttons\\WHITE8X8"

-------------------------------------------------------------------------------
-- Textos: C.L["CLAVE"]. La clave que falta devuelve la propia clave.
-- C.Locales.esES y C.Locales.esMX son la misma tabla (español); C.Locales.enUS el inglés.
-------------------------------------------------------------------------------
local es, en = {}, {}
C.Locales = { esES = es, esMX = es, es = es, enUS = en }
local LOCALE = GetLocale and GetLocale() or "esES"
C.LOCALE = LOCALE
local isSpanish = (LOCALE == "esES" or LOCALE == "esMX")
-- El usuario juega en español: cualquier cliente que no sea inglés usa también el español
--- Texto según el idioma del cliente, para lo que no está en las tablas
function C.Tr(e, i) if i and (LOCALE == "enUS" or LOCALE == "enGB") then return i end return e end
local primary = (LOCALE == "enUS" or LOCALE == "enGB") and en or es
local secondary = primary == es and en or es

C.L = setmetatable({}, {
    __index = function(_, k)
        local v = primary[k]
        if v == nil then v = secondary[k] end
        if v == nil then return k end
        return v
    end,
    __newindex = function(_, k, v) primary[k] = v end,
})
C.IS_SPANISH = isSpanish

-- Añadir textos desde otro addon: C:AddLocale("esES", { CLAVE = "texto" })
function C:AddLocale(lang, tbl)
    local dst = C.Locales[lang]
    if not dst or type(tbl) ~= "table" then return end
    for k, v in pairs(tbl) do dst[k] = v end
end

-------------------------------------------------------------------------------
-- Utilidades
-------------------------------------------------------------------------------
function C:Print(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    DEFAULT_CHAT_FRAME:AddMessage("|cffc8a45aCentinela|r: " .. table.concat(parts, " "))
end

function C.CopyTable(t)
    if type(t) ~= "table" then return t end
    local r = {}
    for k, v in pairs(t) do r[k] = C.CopyTable(v) end
    return r
end

-- Ruta de icono: nombre de Interface\Icons o ruta completa
function C.IconPath(icon)
    if not icon then return C.LOGO end
    if type(icon) ~= "string" then return icon end
    if icon:find("\\", 1, true) then return icon end
    return "Interface\\Icons\\" .. icon
end

function C.Shown(obj, on)
    if not obj then return end
    if on then obj:Show() else obj:Hide() end
end

function C.FormatTime(sec)
    sec = math.max(0, sec or 0)
    if sec < 60 then return string.format("%d s", sec) end
    if sec < 3600 then return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60)) end
    return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, math.floor(sec % 60))
end

local playerName = UnitName and UnitName("player") or "?"
local realm = GetRealmName and GetRealmName() or "?"
C.CHARKEY = tostring(playerName) .. " - " .. tostring(realm)

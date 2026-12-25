--[[
    Centinela Boss Mods - eleccion de idioma
    NS.L: idioma activo -> ingles -> texto del nucleo (C.L) -> la propia clave.
    Ademas, cada clave nuestra se copia en C.L (rawset) si el nucleo no la tiene: los modulos de jefe
    trasladados de la 5.0 hacen "local L = C.L" y leen alli sus textos (MARROW_*, REAPER_*...).
]]
local _, NS = ...
local C = Centinela

local loc = GetLocale()
local active = (loc == "esES" or loc == "esMX") and "esES" or "enUS"
NS.locale = active
local A, EN = NS.Lraw[active], NS.Lraw.enUS

NS.L = setmetatable({}, {
    __index = function(_, key)
        local v = A[key]
        if v == nil then v = EN[key] end
        if v == nil and C.L then
            local cv = C.L[key]
            if cv ~= nil then v = cv end
        end
        if v == nil then v = key end
        return v
    end,
})

-- Texto opcional (nil si no existe)
function NS.LOpt(key)
    local v = A[key]
    if v == nil then v = EN[key] end
    return v
end

if type(C.L) == "table" then
    local function Copy(t)
        for k, v in pairs(t) do
            if rawget(C.L, k) == nil then
                local cur = C.L[k]
                if cur == nil or cur == k then rawset(C.L, k, v) end
            end
        end
    end
    Copy(A)
    if A ~= EN then Copy(EN) end
end
-- se libera el idioma que no se usa
if active ~= "enUS" then
    for k in pairs(A) do EN[k] = nil end
end

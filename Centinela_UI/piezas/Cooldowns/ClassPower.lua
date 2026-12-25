--[[
    Centinela - Recursos de clase posteriores a 3.3.5 (3.4): poder sagrado, chi, orbes, fragmentos, ascuas, furia demoniaca y eclipse
    Los usan la barra de recursos (Centinela_Cooldowns) y el marco del jugador (Centinela_UI).
      local kind, n = C.ClassPower.Kind()                      -- nil si tu clase o especializacion no tiene ninguno
      local valor, r, g, b, texto = C.ClassPower.Segment(kind, i)   -- valor de 0 a 1
    En 3.3.5 Kind() siempre devuelve nil: runas, combo y totems siguen en sus archivos.
    (3.6) P.Combo() = puntos de combo y maximo; P.Rune(i, orden, colores) = runa y color (desde 7.0 no tienen tipo)
]]
local C = Centinela_UI.Piezas
local P = {}
C.ClassPower = P

-- indice de UnitPower, color; div = el juego lo da en decimas; one = una sola barra
local KINDS = {
    holy   = { power = 9,  color = { 1.0, 0.85, 0.35 } },
    chi    = { power = 12, color = { 0.3, 1.0, 0.75 } },
    orbs   = { power = 13, color = { 0.7, 0.35, 1.0 } },
    shards = { power = 7,  color = { 0.65, 0.4, 0.95 } },
    embers = { power = 14, color = { 1.0, 0.45, 0.1 }, div = 10 },
    fury   = { power = 15, color = { 0.6, 0.2, 0.85 }, one = true },
    eclipse = { power = 8, one = true },
    arcane = { power = 16, color = { 0.45, 0.6, 1.0 } },                     -- cargas arcanas (7.0)
    frag   = { power = 7,  color = { 1.0, 0.45, 0.1 }, div = 10 },           -- fragmentos del brujo de destruccion, por decimas (7.0)
    stagger = { one = true },                                                -- aplazar del monje maestro cervecero (7.0)
}
local MAX = 6

-- WoD conserva los de Pandaria; en Legion cambian casi todos (y BFA los mantiene)
local enabled = C.API.toc >= 40000
local legion = C.API.toc >= 70000
local cata = enabled and C.API.toc < 50000

-- Puntos de combo: en el objetivo hasta 5.x; desde 6.0 son un recurso del jugador (hasta 6 con talentos)
function P.Combo()
    if C.API.toc < 60000 then return GetComboPoints("player", "target") or 0, 5 end
    local max = UnitPowerMax("player", 4) or 0
    return UnitPower("player", 4) or 0, max > 0 and math.min(MAX, max) or 5
end

-- Runa de la casilla i y su color
local SPEC_RUNE = { 1, 3, 2 }     -- sangre, escarcha, profano
function P.Rune(i, order, colors)
    if legion then return i, colors[SPEC_RUNE[C.API.PlayerSpec() or 1] or 1] or colors[1] end
    local rune = order[i]
    return rune, colors[(GetRuneType and GetRuneType(rune)) or 1] or colors[1]
end

-- Druida en forma y, desde 7.0, chaman y sacerdote de sombras: su recurso no es el mana, pero lo siguen usando
function P.HasAltMana()
    local _, class = UnitClass("player")
    if UnitPowerType("player") == 0 then return false end
    return class == "DRUID" or (legion and (class == "SHAMAN" or class == "PRIEST"))
end

local function Which()
    local _, class = UnitClass("player")
    if legion then
        local spec = C.API.PlayerSpec()
        if class == "PALADIN" then return spec == 3 and "holy" or nil end
        if class == "MONK" then return (spec == 3 and "chi") or (spec == 1 and UnitStagger and "stagger") or nil end
        if class == "WARLOCK" then return spec == 3 and "frag" or "shards" end
        if class == "MAGE" then return spec == 1 and "arcane" or nil end
        return nil
    end
    if class == "PALADIN" then return "holy" end
    if cata then                              -- 4.x: fragmentos para todo brujo; eclipse si conoces Oleada de estrellas (equilibrio)
        if class == "WARLOCK" then return "shards" end
        if class == "DRUID" and UnitPowerType("player") == 0 then
            local starsurge = C.API.GetSpellInfo(78674)
            return starsurge and C.API.GetSpellInfo(starsurge) and "eclipse" or nil
        end
        return nil
    end
    if class == "MONK" then return "chi" end
    local spec = C.API.PlayerSpec()
    if class == "PRIEST" then return spec == 3 and "orbs" or nil end
    if class == "WARLOCK" then return (spec == 1 and "shards") or (spec == 2 and "fury") or (spec == 3 and "embers") or nil end
    if class == "DRUID" then
        local form = UnitPowerType("player")
        return spec == 1 and form == 0 and "eclipse" or nil
    end
end

function P.Kind()
    if not enabled then return nil, 0 end
    local kind = Which()
    local k = KINDS[kind or ""]
    if not k then return nil, 0 end
    if k.one then return kind, 1 end
    local max = UnitPowerMax("player", k.power) or 0
    if max <= 0 then return nil, 0 end          -- todavia no la has aprendido
    return kind, math.min(MAX, max)
end

function P.Segment(kind, i, sample)
    local k = KINDS[kind]
    if kind == "eclipse" then
        local cur, max = UnitPower("player", 8) or 0, UnitPowerMax("player", 8) or 0
        if max <= 0 then max = 100 end
        if sample and cur == 0 then cur = max * 0.4 end
        local text = cur == 0 and "" or tostring(math.abs(cur))
        if cur >= 0 then return cur / max, 1, 0.8, 0.25, text end       -- hacia el sol
        return -cur / max, 0.4, 0.6, 1, text                            -- hacia la luna
    end
    if kind == "stagger" then
        local cur, max = UnitStagger("player") or 0, UnitHealthMax("player") or 0
        local v = max > 0 and math.min(1, cur / max) or 0
        if sample and v == 0 then v = 0.35 end
        if v >= 0.6 then return v, 1, 0.42, 0.42, math.floor(v * 100 + 0.5) .. "%" end
        if v >= 0.3 then return v, 1, 0.98, 0.72, math.floor(v * 100 + 0.5) .. "%" end
        return v, 0.52, 1, 0.52, v > 0 and math.floor(v * 100 + 0.5) .. "%" or ""
    end
    local c = k.color
    if k.one then
        local cur, max = UnitPower("player", k.power) or 0, UnitPowerMax("player", k.power) or 0
        if sample and cur == 0 then cur, max = 400, 1000 end
        return max > 0 and cur / max or 0, c[1], c[2], c[3], tostring(cur)
    end
    local cur
    if k.div then cur = (UnitPower("player", k.power, true) or 0) / k.div else cur = UnitPower("player", k.power) or 0 end
    if sample and cur == 0 then cur = 2 end
    local v = math.max(0, math.min(1, cur - (i - 1)))
    local dim = v < 1 and 0.6 or 1                                      -- un ascua a medias no se puede gastar
    return v, c[1] * dim, c[2] * dim, c[3] * dim, ""
end

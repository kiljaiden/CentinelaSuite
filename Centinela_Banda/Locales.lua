--[[
    Centinela Marcos de Banda - textos (español; inglés para los nombres principales)
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local _, NS = ...
local es = {
    TITULO = "Marcos de Banda",
    DESC = "Marcos de banda y grupo al estilo Grid: indicadores, estados con prioridades y debuffs de banda.",

    -- estados
    MUERTO = "Muerto", FANTASMA = "Fantasma", DESCONECTADO = "Desc.", AFK = "AFK", FINGIENDO = "Fingiendo",
    VEHICULO = "Vehículo", CONTROLADO = "Controlado",

    -- tamaños
    T_solo = "Solo", T_grupo = "Grupo (5)", T_b10 = "Banda de 10", T_b25 = "Banda de 25", T_b40 = "Banda de 40 / CB",

    -- disposiciones
    D_grupo = "Por grupo", D_clase = "Por clase", D_rol = "Por rol (tanques, sanadores, daño)", D_nombre = "Por nombre",
    D_unico = "Todos juntos (orden de banda)",

    -- páginas
    P_GENERAL = "Marcos de Banda", P_DISP = "Disposición", P_ASPECTO = "Aspecto", P_IND = "Indicadores",
    P_EST = "Estados", P_DEBUFFS = "Debuffs de banda", P_CLICS = "Clics para lanzar", P_PERS = "Estados propios",
}

local en = {
    TITULO = "Raid Frames",
    DESC = "Grid style raid and party frames: indicators, statuses with priorities and raid debuffs.",
    MUERTO = "Dead", FANTASMA = "Ghost", DESCONECTADO = "Offline", AFK = "AFK", FINGIENDO = "Feigning",
    VEHICULO = "Vehicle", CONTROLADO = "Charmed",
    T_solo = "Solo", T_grupo = "Party (5)", T_b10 = "Raid 10", T_b25 = "Raid 25", T_b40 = "Raid 40 / BG",
    D_grupo = "By group", D_clase = "By class", D_rol = "By role (tanks, healers, damage)", D_nombre = "By name",
    D_unico = "All together (raid order)",
    P_GENERAL = "Raid Frames", P_DISP = "Layout", P_ASPECTO = "Look", P_IND = "Indicators",
    P_EST = "Statuses", P_DEBUFFS = "Raid debuffs", P_CLICS = "Click casting", P_PERS = "Custom statuses",
}

local loc = GetLocale and GetLocale() or "esES"
local primary = (loc == "enUS" or loc == "enGB") and en or es
NS.L = setmetatable({}, { __index = function(_, k) return primary[k] or es[k] or k end })

--[[
    Centinela Marcos de Banda - datos de auras
    Los hechizos se dan por ID y se comparan por NOMBRE (GetSpellInfo), así valen todos los rangos.
      NS.AURAS_CLASE : estados de aura listos para cada clase (HoTs, escudos, señales...)
      NS.FALTA_BUFF  : el bufo de banda que pone cada clase (estado «Falta tu bufo»)
      NS.DEFENSIVOS  : reducciones de daño grandes que se ven en el icono de defensivos
      NS.COLOR_TIPO  : color por tipo de perjuicio (magia, maldición, enfermedad, veneno)
]]
local _, NS = ...

-- key = estado; clase = solo se ofrece a esa clase; mio = solo si lo lanzas tú; tipo = "buff" | "debuff"
NS.AURAS_CLASE = {
    -- Sacerdote
    { key = "a_renovar",    clase = "PRIEST",  nombre = "Renovar",                 ids = { 139 },   mio = true,  color = { 0.2, 1, 0.2 } },
    { key = "a_alivio",     clase = "PRIEST",  nombre = "Rezo de alivio",          ids = { 33076, 41635 }, mio = true, color = { 1, 0.9, 0.3 }, pilas = true },
    { key = "a_escudo",     clase = "PRIEST",  nombre = "Palabra de poder: escudo", ids = { 17 },   mio = false, color = { 1, 1, 1 } },
    { key = "a_almadebil",  clase = "PRIEST",  nombre = "Alma debilitada",         ids = { 6788 },  mio = false, color = { 0.9, 0.2, 0.2 }, tipo = "debuff" },
    { key = "a_egida",      clase = "PRIEST",  nombre = "Égida divina",            ids = { 47753 }, mio = false, color = { 0.6, 0.8, 1 } },
    { key = "a_gracia",     clase = "PRIEST",  nombre = "Gracia",                  ids = { 47930 }, mio = true,  color = { 1, 0.6, 0.9 }, pilas = true },
    -- Druida
    { key = "a_rejuv",      clase = "DRUID",   nombre = "Rejuvenecimiento",        ids = { 774 },   mio = true,  color = { 0.9, 0.3, 1 } },
    { key = "a_recrec",     clase = "DRUID",   nombre = "Recrecimiento",           ids = { 8936 },  mio = true,  color = { 0.2, 1, 0.2 } },
    { key = "a_flor",       clase = "DRUID",   nombre = "Flor de vida",            ids = { 33763 }, mio = true,  color = { 0.4, 1, 0.6 }, pilas = true },
    { key = "a_crecim",     clase = "DRUID",   nombre = "Crecimiento salvaje",     ids = { 48438 }, mio = true,  color = { 0.8, 1, 0.4 } },
    -- Chamán
    { key = "a_mareas",     clase = "SHAMAN",  nombre = "Mareas vivas",            ids = { 61295 }, mio = true,  color = { 0.3, 0.7, 1 } },
    { key = "a_esctierra",  clase = "SHAMAN",  nombre = "Escudo de tierra",        ids = { 974 },   mio = true,  color = { 0.8, 0.6, 0.2 }, pilas = true },
    { key = "a_vigor",      clase = "SHAMAN",  nombre = "Vigor ancestral",         ids = { 16177 }, mio = false, color = { 0.7, 0.9, 0.4 } },
    -- Paladín
    { key = "a_senal",      clase = "PALADIN", nombre = "Señal de la Luz",         ids = { 53563 }, mio = true,  color = { 1, 0.9, 0.2 } },
    { key = "a_escsagr",    clase = "PALADIN", nombre = "Escudo sagrado",          ids = { 53601 }, mio = true,  color = { 1, 1, 0.7 } },
    { key = "a_abnega",     clase = "PALADIN", nombre = "Abnegación",              ids = { 1038, 6940 }, mio = true, color = { 0.6, 0.8, 1 } },
}

-- Bufos de banda de cada clase: cualquiera de la lista vale (el individual o el de grupo)
NS.FALTA_BUFF = {
    PRIEST  = { 1243, 21562, 48161 },                      -- Palabra de poder: entereza / Rezo de entereza
    MAGE    = { 1459, 23028, 61316, 61024 },               -- Intelecto Arcano / Luminosidad / Dalaran
    DRUID   = { 1126, 21849 },                             -- Marca / Don de lo Salvaje
    WARRIOR = { 6673, 469 },                               -- Grito de batalla / Grito de orden
    DEATHKNIGHT = { 57330 },                               -- Cuerno de invierno
    PALADIN = { 19740, 20217, 19742, 20911, 25782, 25898, 25894, 25899 }, -- Bendiciones (normales y superiores)
}

-- Defensivos grandes (de cualquiera)
NS.DEFENSIVOS = {
    33206,  -- Supresión de dolor
    47788,  -- Espíritu guardián
    6940,   -- Mano de sacrificio
    1022,   -- Mano de protección
    642,    -- Escudo divino
    498,    -- Protección divina
    64205,  -- Sacrificio divino
    31821,  -- Dominio de auras
    871,    -- Muro de escudo
    12975,  -- Último recurso
    48792,  -- Entereza ligada al hielo
    48707,  -- Caparazón antimagia
    55233,  -- Sangre vampírica
    61336,  -- Instintos de supervivencia
    22812,  -- Piel de corteza
    5277,   -- Evasión
    31224,  -- Capa de las Sombras
    45438,  -- Bloque de hielo
    19263,  -- Disuasión
    47585,  -- Dispersión
    50461,  -- Zona antimagia
    53480,  -- Rugido de sacrificio
    70940,  -- Guardia divina
    3411,   -- Intervenir
}

NS.COLOR_TIPO = {
    Magic   = { 0.2, 0.6, 1 },
    Curse   = { 0.6, 0, 1 },
    Disease = { 0.6, 0.4, 0 },
    Poison  = { 0, 0.6, 0 },
    none    = { 0.8, 0, 0 },
}

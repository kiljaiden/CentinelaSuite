--[[
    Centinela Boss Mods - ajustes (CentinelaBossModsDB)
    BM.db     = perfil activo (lo comparte la Suite con C:NewDB; rutas "bossmods.<...>" en las paginas)
    BM.global = datos de la cuenta: estadisticas, registro de fallos, records y pasadas de la ventana
]]
local _, NS = ...
local C = Centinela
local BM = C.BM

BM.DEFAULTS = {
    enabled = true, combatMessages = true, debug = false, captureYells = false,
    sound = true, soundChannel = "Master",
    sayYells = true, sayTemplate = "",
    bossSounds = { kill = "readycheck", wipe = "none", pull = "raidwarning", breakOver = "readycheck", pre = "alarm2", record = "levelup" },
    -- Filtro por rol (idea de exBoss): con el filtro, los avisos marcados para otro rol nacen apagados
    role = { filter = true, mine = "auto" },
    -- Barras: estilo "normal" o "bun" (capsula de exBoss); las que vencen pronto pasan al grupo grande
    bars = {
        style = "vivo", vivoHeight = 26, animate = true, now = true, width = 230, height = 20, scale = 1, bigScale = 1.3, enlarge = true, enlargeTime = 8,
        growUp = false, maxBars = 12, icon = true, spark = true, fill = false, fontSize = 11, showTime = true,
        flashEnd = true, bgAlpha = 0.6, spacing = 3, clickable = false, typeColors = true, border = true,
        bunHeight = 24, bunIconGap = 4,
    },
    warn = {
        enabled = true, specials = true, size = 20, specialSize = 34, duration = 4, specialHold = 2.2,
        icons = true, flash = true, bounce = true, countdown = true, countSize = 64, maxLines = 4,
    },
    voz = {
        enabled = true, pack = "auto", channel = "Master", specials = true, announces = true, replaceSound = true,
        countdown = true, countVoice = "pack", countFrom = 5,
        countKinds = { cast = false, phase = false, berserk = false },
        countOn = {}, countOff = {}, overrides = {},
        dbmFallback = true,
    },
    headmarks = {
        enabled = true, size = 44, scale = 1.0, alpha = 1.0, yOffset = 6, bgAlpha = 0.8, spacing = 6,
        showIcon = true, roundIcon = true, ring = true, glow = true, swirl = true, showTimer = true, showLabel = true,
        timerSize = 16, labelSize = 12, outline = "THICKOUTLINE", font = "default",
        pulse = true, pulseTime = 3, maxPerPlayer = 2, useMarkColors = true, color = { 1, 0.3, 0.3 }, skin = "forever",
        autoPlates = true, fallback = true, maxFallback = 8, onlyMe = false, sources = {},
    },
    -- Panel de jefe (pegado a las barras durante su combate)
    panel = { enabled = true, width = 220, fontSize = 11, lineHeight = 15, maxLines = 12, side = "RIGHT", bgAlpha = 0.85 },
    -- NPC importantes del encuentro, bajo el marco del jefe (Data\Adds.lua)
    adds = { enabled = true, size = 0.85, auto = true, attach = true, counter = true, width = 170, height = 22, fontSize = 10, scale = 1, max = 8 },
    -- Barra central del encuentro (UI\Central.lua)
    central = { enabled = true, scale = 1 },
    -- Cabecera del encuentro y avisos de inicio, fase, victoria y wipe (UI\Central.lua)
    encounter = { enabled = true, banners = true, scale = 1 },
    external = { dbmPull = true, bigwigsPull = true, dbmCombat = true, customTimers = true, dbmCoexist = false, sendDBM = true },
    classicRaids = "auto",
    fails = { enabled = true, window = true, windowWipe = true, printKill = true, printWipe = false, announce = "none", maxPrint = 10, maxHistory = 15, deaths = true, notes = true },
    -- Ventana de banda / mazmorra
    ventana = {
        enabled = true, raid = true, party = true, compact = false, pinned = false, announce = false, recordSound = true,
        width = 250, scale = 1, alpha = 0.92, showMobs = true, showDeaths = true, showWipes = true, autoExpand = true,
    },
    rpTimers = true,
    mods = {},       -- [modId] = { [opcion] = bool, ab = { [habilidad] = { off, name, pre, voice, circle } }, snd = {} }
    panels = {}, timers = {}, encbars = {},
    points = {},
}

BM.GLOBAL_DEFAULTS = {
    stats = {},      -- [modId][dificultad] = { kills, wipes, best, deaths, last }
    fails = {},      -- ultimos informes del registro de fallos
    captured = {},
    ventana = { runs = {}, records = {}, history = {} },
    encounter = {},  -- [modId|dificultad] = { n = intentos seguidos, best = % mas bajo, last = hora }
}

local function Bind()
    if BM.dbo and BM.dbo.profile then BM.db = BM.dbo.profile end
    -- (6.6) el estilo plano era el de serie: quien lo tuviera pasa una sola vez al nuevo
    if BM.db and BM.db.bars and not BM.db.bars.v66 then
        BM.db.bars.v66 = true
        if BM.db.bars.style == "normal" then BM.db.bars.style = "vivo" end
    end
    BM.db = BM.Fill(BM.db, BM.DEFAULTS)
    BM.global = BM.Fill(BM.global, BM.GLOBAL_DEFAULTS)
    -- ajustes de paneles, rastreadores y barras de encuentro que se registraron antes de leer la db
    for kind, list in pairs(BM.pendingDefaults or {}) do
        for key, def in pairs(list) do BM.db[kind][key] = BM.Fill(BM.db[kind][key], def) end
    end
end

-- Ajustes propios de un panel/rastreador (C.Panels:Register...): se completan ahora o al cargar la db
function BM:SubDefaults(kind, key, defaults)
    BM.pendingDefaults = BM.pendingDefaults or {}
    BM.pendingDefaults[kind] = BM.pendingDefaults[kind] or {}
    BM.pendingDefaults[kind][key] = defaults
    if BM.db then BM.db[kind][key] = BM.Fill(BM.db[kind][key], defaults) end
end

function BM:InitDB()
    if C.NewDB then
        local ok, dbo = pcall(C.NewDB, C, "CentinelaBossModsDB", BM.DEFAULTS)
        if ok and type(dbo) == "table" then BM.dbo = dbo end
    end
    if BM.dbo then
        BM.dbo.global = BM.dbo.global or {}
        BM.global = BM.dbo.global
        if C.BindDB then pcall(C.BindDB, C, "bossmods", BM.dbo) end
    else
        -- sin nucleo 6.0: variables guardadas propias, un solo perfil
        CentinelaBossModsDB = CentinelaBossModsDB or {}
        local sv = CentinelaBossModsDB
        sv.profile = sv.profile or {}
        sv.global = sv.global or {}
        BM.db, BM.global = sv.profile, sv.global
    end
    Bind()
end

-- El nucleo cambia de perfil: se vuelve a leer y se aplica
function BM:ProfileChanged()
    Bind()
    BM:ApplyAll()
end

-- Aplica los ajustes a todo lo que se ve (lo rellenan los modulos de UI)
BM.appliers = {}
function BM:OnApply(fn) BM.appliers[#BM.appliers + 1] = fn end
function BM:ApplyAll()
    for _, fn in ipairs(BM.appliers) do
        local ok, err = pcall(fn)
        if not ok then geterrorhandler()(err) end
    end
end

-- Valor por ruta "bars.width" dentro del perfil
function BM:Get(path)
    local t = BM.db
    for part in tostring(path):gmatch("[^%.]+") do
        if type(t) ~= "table" then return nil end
        t = t[part]
    end
    return t
end
function BM:Set(path, value)
    local t, last = BM.db, nil
    local parts = {}
    for part in tostring(path):gmatch("[^%.]+") do parts[#parts + 1] = part end
    for i = 1, #parts - 1 do
        if type(t[parts[i]]) ~= "table" then t[parts[i]] = {} end
        t = t[parts[i]]
    end
    last = parts[#parts]
    t[last] = value
    BM:ApplyAll()
end

C:Listen("CENTINELA_MEDIOS", function() if BM.db then BM:ApplyAll() end end)

NS.InitDB = function() BM:InitDB() end

--[[
    Centinela UI - Arranque de las piezas propias
      * Valores de partida y variables guardadas (CentinelaUIPiezasDB, con los perfiles de la Suite)
      * Monta solo las piezas encendidas, al cargar el addon (P:Mount); las que se encienden luego se montan
        en ese momento y reciben lo que se perdieron del arranque (entrar en el mundo, inicio de sesión)
      * CUI:SetPieceEnabled(clave, activo) para encender o apagar una pieza desde sus páginas
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
local P = addon and addon.Piezas
local CUI = addon and addon.CUI
if not P or not C or not CUI then return end

local FRIZ = "Friz Quadrata TT"

-------------------------------------------------------------------------------
-- Valores de partida (los de la Centinela UI anterior; las que hace también la interfaz Forever salen apagadas)
-------------------------------------------------------------------------------
P.defaults = {
    enabled = true,          -- interruptor general de las piezas
    design = "dragonflight", -- selector de diseño (Nucleo/Diseno.lua)
    buttonbag = { enabled = true, size = 46, columns = 6, slotSize = 30, labels = true, locked = false, includeOwn = true, labelSize = 9,
                  font = "", alpha = 1, icon = "INV_Misc_Bag_EnchantedMageweave", exclude = {}, point = { "TOPRIGHT", "TOPRIGHT", -215, -185 } },
    chat = {
        enabled = true, font = FRIZ, fontSize = 0, outline = "", shadow = true, lineSpacing = 1,
        fade = true, fadeTime = 25, fadeDuration = 3, hoverHistory = true, hoverBg = true, gradient = true,
        bgColor = { 0, 0, 0 }, bgAlpha = 0.5, borderColor = { 0, 0, 0 }, accentColor = { 0.78, 0.64, 0.35 },
        tabs = "hover", tabFontSize = 11, tabAccent = true, hideButtons = true,
        editPosition = "below", editBg = true, editFontSize = 13, noAltArrows = true,
        shortChannels = true, timestamps = false, timeFormat = "%H:%M", timeColor = { 0.55, 0.55, 0.6 },
        urls = true, urlColor = { 0.25, 0.68, 1 }, classColors = true, sticky = true,
        scrollLines = 3, jumpButton = true, copyButton = true, history = 300,
    },
    qol = {
        enabled = true, font = FRIZ, outline = "OUTLINE", alertSize = 22, alertPoint = { "CENTER", "CENTER", 0, 170 },
        repair = true, repairGuild = true, sellJunk = true, durability = true, durabilityPct = 20,
        deleteFill = true, quickLoot = false, skipCinematics = false, maxCamera = false, cameraFactor = 4, hideErrors = "never",
        trainAll = true, acceptInvites = false, acceptRes = false, acceptResCombat = false, acceptSummon = false, summonDelay = 1,
        autoRelease = false, deaths = false, deathsAlert = true, deathsChat = "self",
        combatAlert = false, combatInColor = { 1, 0.3, 0.3 }, combatOutColor = { 0.3, 1, 0.4 }, lust = false, lustSound = true,
        lowHealth = false, lowHealthPct = 30,
        crosshair = false, crossWhen = "combat", crossSize = 12, crossThick = 2, crossAlpha = 0.8, crossColor = { 1, 1, 1 },
        cursorRing = false, ringWhen = "combat", ringSize = 48, ringAlpha = 0.8, ringClass = true, ringColor = { 0.78, 0.64, 0.35 },
    },
    tooltip = {
        enabled = false, skin = true, menus = true, bgAlpha = 0.92, accentBorder = false, borderColor = { 0, 0, 0 },
        classBorder = true, reactionBorder = true, qualityBorder = true, className = true, guildRank = true, target = true,
        healthBar = true, healthHeight = 6, healthText = true, classHealth = true, texture = "Centinela",
        font = FRIZ, outline = "OUTLINE", itemLevel = true, ids = false,
        anchor = "default", fixedPoint = "BOTTOMRIGHT", point = { "BOTTOMRIGHT", "BOTTOMRIGHT", -40, 160 },
        combat = "show", combatShift = true, scale = 1,
    },
    swing = {
        enabled = false, mh = true, oh = true, ranged = true, gcd = false, keepIdle = false,
        width = 220, height = 12, gcdWidth = 220, gcdHeight = 4, scale = 1, spark = true, showLabel = true, showTime = true,
        texture = "Centinela", font = FRIZ, outline = "OUTLINE", fontSize = 10, bgAlpha = 0.7, borderColor = { 0, 0, 0 },
        colors = { mh = { 0.85, 0.75, 0.25 }, oh = { 0.75, 0.55, 0.2 }, ranged = { 0.3, 0.7, 0.35 }, gcd = { 0.78, 0.64, 0.35 } },
        points = { mh = { "CENTER", "CENTER", 0, -190 }, oh = { "CENTER", "CENTER", 0, -205 },
                   ranged = { "CENTER", "CENTER", 0, -220 }, gcd = { "CENTER", "CENTER", 0, -178 } },
    },
    contador = { enabled = true, target = true, focus = true, boss = true, names = false, maxNames = 5 },
    -- las bolsas son de la interfaz Forever; calidad de vida solo mira si venden la chatarra ellas
    bags = { enabled = false, autoSellJunk = false },
    cdm = {
        customLayouts = {},
        enabled = true, scale = 1.0, oocAlpha = 1.0, showWithTarget = true, showGCD = false,
        rangeColor = true, manaColor = true, usableColor = true, font = FRIZ,
        attached = true, layout = "pyramid", width = 260, rowSpacing = 2, iconSpacing = 2, showResource = true,
        point = { "CENTER", "CENTER", 0, -120 },
        look = { design = "glass", accent = "blue", border = "each", shadow = "off", applyResource = true,
                 healthColor = "default", powerColor = "default" },
        castbar = { enabled = true, reserve = false, reverse = false, height = 18, showIcon = true, showTime = true, color = "purple",
                    channelColor = { 0.3, 0.8, 0.4 }, hideBlizzard = false, width = 250, point = { "CENTER", "CENTER", 0, -200 } },
        windowAccent = "skin", tourDone = false, windowScale = 1.2, extraAcross = 0,
        groups = {
            essential = { enabled = true, size = 42, spacing = 4, perRow = 8, showText = true, textScale = 0.42,
                          desaturate = true, glow = false, growUp = false, point = { "CENTER", "CENTER", 0, -215 } },
            utility   = { enabled = true, size = 32, spacing = 3, perRow = 10, showText = true, textScale = 0.42,
                          desaturate = true, glow = false, growUp = false, point = { "CENTER", "CENTER", 0, -262 } },
            buffs     = { enabled = true, size = 34, spacing = 3, perRow = 10, showText = true, textScale = 0.42,
                          showInactive = false, glow = false, growUp = true, point = { "CENTER", "CENTER", 0, -125 } },
            debuffs   = { enabled = true, size = 30, spacing = 3, perRow = 10, showText = true, textScale = 0.42,
                          showInactive = false, glow = false, growUp = false, point = { "CENTER", "CENTER", 0, -310 } },
            items     = { enabled = true, size = 34, spacing = 3, perRow = 10, showText = true, textScale = 0.42,
                          desaturate = true, glow = true, growUp = false, point = { "CENTER", "CENTER", -220, -215 } },
            procs     = { enabled = true, size = 38, spacing = 3, perRow = 10, showText = true, textScale = 0.42,
                          showInactive = false, glow = true, growUp = true, point = { "CENTER", "CENTER", 0, -75 } },
        },
        chars = {},
    },
    resource = {
        enabled = false, scale = 1.0, width = 250, healthHeight = 10, powerHeight = 14, classHeight = 8, spacing = 2,
        showHealth = true, showPower = true, showClass = true, showManaInForms = true, classText = true,
        classColorHealth = true, healthColor = { 0.2, 0.85, 0.3 }, healthText = "percent", powerText = "value",
        texture = "Centinela", font = FRIZ, fontSize = 10, bgAlpha = 0.6, border = true,
        oocAlpha = 1.0, showWithTarget = true, point = { "CENTER", "CENTER", 0, -165 },
    },
}

-------------------------------------------------------------------------------
-- Variables guardadas
-------------------------------------------------------------------------------
local dbObj
-- Se crea la primera vez que alguien la pide, nunca antes de que el juego cargue las variables guardadas
function CUI:PiecesDB()
    if dbObj then return dbObj end
    if not CUI.svReady and not (addon.db and addon.db.sv) then return nil end
    dbObj = C:NewDB("CentinelaUIPiezasDB", { profile = P.defaults, global = {} })
    C:BindDB("ui", dbObj)
    P.dbObj = dbObj
    P.db = dbObj.profile
    dbObj.OnProfileChanged = function(db)
        P.db = db.profile
        if CUI.ReapplyPieces then CUI:ReapplyPieces() end
    end
    return dbObj
end

-------------------------------------------------------------------------------
-- Montaje
-------------------------------------------------------------------------------
-- clave -> { módulo, aplicar(mod), lo que se perdió del arranque(mod) }
local PIECES = {
    chat = { "Chat",
        function(m) if m.SetEnabled then m:SetEnabled(P.db.chat.enabled) elseif m.ApplySettings then m:ApplySettings() end end,
        function(m) if P.db.chat.enabled and m.ApplySettings then P:Schedule(0.5, function() m:ApplySettings() end, m) end end },
    buttonbag = { "ButtonBag",
        function(m) if m.SetEnabled then m:SetEnabled(P.db.buttonbag.enabled) else m:ApplySettings() end end,
        function(m) for _, t in ipairs({ 0.5, 3 }) do P:Schedule(t, function() m:Scan() end, m) end end },
    qol = { "QoL", function(m) m:Apply() end, function(m) P:Schedule(0.5, function() m:Apply() end, m) end },
    tooltip = { "Tooltip", function(m) m:Apply() end },
    swing = { "Swing", function(m) m:Apply() end },
    contador = { "ContadorObjetivo", function(m) m:Apply() end },
    cdm = { "CDM", function(m) m:ApplySettings() end, function(m) m.ready = true; m:ApplySettings() end },
    resource = { "Resource", function(m) m:ApplySettings() end, function(m) m:ApplySettings() end },
}
CUI.PIECES = PIECES
local ORDER = { "chat", "buttonbag", "qol", "tooltip", "swing", "contador", "resource", "cdm" }

P.mounted = P.mounted or {}
local pendingCombat = {}

function P:Mount(key)
    if P.mounted[key] then return P[PIECES[key][1]] end
    local spec = PIECES[key]
    if not spec or not P.db then return nil end
    if CUI.elv and CUI.ELV_PIECES and CUI.ELV_PIECES[key] then return nil end
    local mod = P[spec[1]]
    if not mod or not mod.Init then return nil end
    if InCombatLockdown() then pendingCombat[key] = true return nil end
    -- el gestor de reutilizaciones se apoya en la barra de recursos: va montada antes
    if key == "cdm" and not P.mounted.resource then P:Mount("resource") end
    P.mounted[key] = true
    local ok, err = pcall(mod.Init, mod)
    if not ok then geterrorhandler()(err) return nil end
    P:Module(key, mod)
    if IsLoggedIn() and spec[3] then
        local ok2, err2 = pcall(spec[3], mod)
        if not ok2 then geterrorhandler()(err2) end
    end
    if P.unlocked and mod.SetUnlocked then pcall(mod.SetUnlocked, mod, true) end
    return mod
end

local function Apply(key)
    local spec = PIECES[key]
    local mod = spec and P.mounted[key] and P[spec[1]]
    if not mod then return end
    local ok, err = pcall(spec[2], mod)
    if not ok then geterrorhandler()(err) end
end
CUI.ApplyPiece = Apply

-- Tras cambiar de perfil: se montan las que ahora están encendidas y se reaplican las montadas
function CUI:ReapplyPieces()
    for _, key in ipairs(ORDER) do
        local d = P.db[key]
        if P.db.enabled ~= false and type(d) == "table" and d.enabled then P:Mount(key) end
        Apply(key)
    end
end

-- Encender o apagar una pieza (sus páginas del centro de control)
local RELOAD_OFF = { tooltip = true, chat = true }
function CUI:SetPieceEnabled(key, on)
    if not P.db or type(P.db[key]) ~= "table" then return end
    on = on and true or false
    local was = P.db[key].enabled and true or false
    P.db[key].enabled = on
    if on and P.db.enabled ~= false then P:Mount(key) end
    Apply(key)
    -- módulos Forever que ceden o vuelven: se notan al recargar
    local overlap = key == "buttonbag"
    for _, pair in ipairs(CUI.OVERLAP or {}) do if pair[1] == key then overlap = true end end
    if (overlap or key == "qol") and CUI.Sync then pcall(CUI.Sync, CUI) end   -- qol: vendedor y reparador únicos
    if was ~= on and (overlap or (not on and RELOAD_OFF[key])) then C:AskReload(C.L.CUI_RELOAD) end
end

-- Interruptor general de las piezas
function CUI:SetPiecesEnabled(on)
    if not P.db then return end
    P.db.enabled = on and true or false
    if on then CUI:ReapplyPieces() else for _, key in ipairs(ORDER) do Apply(key) end end
    if CUI.Sync then pcall(CUI.Sync, CUI) end
    C:AskReload(C.L.CUI_RELOAD)
end

-- /cen gestor: ventana del gestor de reutilizaciones (la nombran sus textos)
C:RegisterSlash({ "gestor", "manager", "cdm" }, function()
    local m = P:Mount("cdm")
    if m and P.CDMWindow then P.CDMWindow:Toggle() end
end)

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_REGEN_ENABLED")
boot:SetScript("OnEvent", function(self, event, name)
    if event == "PLAYER_REGEN_ENABLED" then
        for key in pairs(pendingCombat) do pendingCombat[key] = nil; P:Mount(key) end
        return
    end
    if name ~= "Centinela_UI" then return end
    self:UnregisterEvent("ADDON_LOADED")
    CUI.svReady = true
    if not CUI:PiecesDB() then return end
    if P.db.enabled == false then return end
    for _, key in ipairs(ORDER) do
        local d = P.db[key]
        if type(d) == "table" and d.enabled then P:Mount(key) end
    end
end)

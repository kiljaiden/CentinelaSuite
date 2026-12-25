--[[
    Centinela UI - Integración con Centinela Suite
      * Se registra en el núcleo (clave "ui"): sus páginas salen en el centro de control y cargan
        Centinela_UIOpciones solo cuando se abren (Nucleo/Paginas.lua).
      * Perfiles: el de la interfaz Forever (CentinelaUIDB) sigue al de la Suite.
      * Convivencia: si una pieza propia está encendida, se apaga el módulo Forever que hace lo mismo
        (y vuelve cuando la pieza se apaga). Con ElvUI o EllesmereUI: avisa una vez y les deja lo que ellas hacen (EllesmereUI por módulos).
      * Un solo modo edición: el de la Suite abre también el editor Forever (y al revés).
      * Un solo comando: /cui (sin nada abre el centro de control; el resto, los subcomandos de siempre).
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C then return end

local CUI = addon.CUI or {}
addon.CUI = CUI
CUI.OPTIONS = "Centinela_UIOpciones"
CUI.ICON = "INV_Misc_Head_Dragon_Bronze"

-------------------------------------------------------------------------------
-- Textos de la integración
-------------------------------------------------------------------------------
C:AddLocale("esES", {
    CUI_TITLE = "Interfaz",
    CUI_DESC = "Toda la interfaz con diseño Forever: barras, marcos de unidad, placas, minimapa, bolsas, ventanas y piezas propias.",
    CUI_COMBAT = "Los ajustes de la interfaz no se abren en combate. Sal del combate y vuelve a abrir la página.",
    CUI_NO_OPTIONS = "No se pudo cargar Centinela UI (ajustes): actívalo en la lista de accesorios y recarga.",
    CUI_RIVAL = "Centinela UI: %s está activo. Para no pisarlo, le deja: %s. Si lo quitas, vuelven solas.",
    CUI_ELVUI_PIECE = "Esta pieza está en pausa porque otro accesorio activo ya hace lo mismo. Si es uno de los especialistas, puedes usarla aquí igualmente desde la página Convivencia.",
    CUI_Y_ADDONS = "el gestor de accesorios",
    CUI_PAGE_COEX = "Convivencia",
    CUI_COEX_HELP = "Los accesorios que se dedican a una sola cosa mandan sobre Centinela UI: si uno está activo, su parte queda en pausa aquí (no se borra nada). Marca la casilla para usar la de Centinela igualmente; entonces apaga tú la del otro para no verla dos veces. Se aplica al recargar.",
    CUI_COEX_NONE = "Ahora no hay ningún accesorio especialista activo: Centinela UI lo hace todo.",
    CUI_COEX_FORCE = "Usar aquí %s aunque esté %s",
    CUI_Y_BARS = "las barras de acción", CUI_Y_MINIMAP = "el minimapa", CUI_Y_MICRO = "el micromenú",
    CUI_Y_BUFFS = "los beneficios", CUI_Y_PLATES = "las placas", CUI_Y_BAGS = "las bolsas", CUI_Y_CHAT = "el chat",
    CUI_Y_TOOLTIP = "la información (tooltips)", CUI_Y_UF = "los marcos de unidad", CUI_Y_CB = "las barras de lanzamiento",
    CUI_Y_QUESTS = "el seguimiento de misiones", CUI_Y_SWING = "el temporizador de golpes", CUI_Y_RESOURCE = "la barra de recursos",
    CUI_Y_CDM = "el gestor de reutilizaciones", CUI_Y_QOL = "la calidad de vida",
    CUI_ORIGINAL = "Centinela UI ya trae todo lo del accesorio original del que sale su interfaz. Tener los dos a la vez rompe la interfaz.\n\n¿Desactivar el original y recargar?",
    CUI_DISABLE = "Desactivar y recargar",
    CUI_LATER = "Ahora no",
    CUI_HELP = "/cui: abre la interfaz en el centro de control. /cui editar: modo edición. /cui ayuda: el resto de subcomandos.",
    CUI_RELOAD = "Hay que recargar la interfaz para aplicar el cambio. ¿Recargar ahora?",
})
C:AddLocale("enUS", {
    CUI_TITLE = "Interface",
    CUI_DESC = "The whole interface with the Forever look: bars, unit frames, nameplates, minimap, bags, windows and own pieces.",
    CUI_COMBAT = "Interface settings cannot be opened in combat. Leave combat and open the page again.",
    CUI_NO_OPTIONS = "Could not load Centinela UI (settings): enable it in the AddOns list and reload.",
    CUI_RIVAL = "Centinela UI: %s is active. To stay out of its way, it leaves it: %s. They come back by themselves if you remove it.",
    CUI_ELVUI_PIECE = "This piece is paused because another active addon already does the same. If it is one of the specialists, you can still use this one from the Coexistence page.",
    CUI_Y_ADDONS = "addon manager",
    CUI_PAGE_COEX = "Coexistence",
    CUI_COEX_HELP = "Addons that do a single job take priority over Centinela UI: while one is active, that part is paused here (nothing is deleted). Tick the box to use Centinela's anyway, and turn the other one off yourself so you do not see it twice. Applied on reload.",
    CUI_COEX_NONE = "No specialist addon is active right now: Centinela UI does everything.",
    CUI_COEX_FORCE = "Use %s here even with %s",
    CUI_Y_BARS = "action bars", CUI_Y_MINIMAP = "minimap", CUI_Y_MICRO = "micro menu",
    CUI_Y_BUFFS = "buffs", CUI_Y_PLATES = "nameplates", CUI_Y_BAGS = "bags", CUI_Y_CHAT = "chat",
    CUI_Y_TOOLTIP = "tooltips", CUI_Y_UF = "unit frames", CUI_Y_CB = "cast bars",
    CUI_Y_QUESTS = "quest tracker", CUI_Y_SWING = "swing timer", CUI_Y_RESOURCE = "resource bar",
    CUI_Y_CDM = "cooldown manager", CUI_Y_QOL = "quality of life",
    CUI_ORIGINAL = "Centinela UI already includes everything from the original addon its interface comes from. Running both breaks the interface.\n\nDisable the original and reload?",
    CUI_DISABLE = "Disable and reload",
    CUI_LATER = "Not now",
    CUI_HELP = "/cui: opens the interface in the control center. /cui edit: edit mode. /cui help: the other subcommands.",
    CUI_RELOAD = "The interface must be reloaded to apply the change. Reload now?",
})
local L = C.L

-------------------------------------------------------------------------------
-- ElvUI y EllesmereUI
-------------------------------------------------------------------------------
-- Otras interfaces completas (ElvUI y EllesmereUI): Centinela UI les deja lo que ellas hacen.
local function AddonActive(name)
    if IsAddOnLoaded(name) then return true end
    local n, _, _, enabled, _, reason = GetAddOnInfo(name)
    return (n and enabled and reason ~= "MISSING" and reason ~= "DISABLED") and true or false
end

-- Qué cede cada parte: m = módulos Forever, p = piezas propias, uf = marcos de unidad, cb = barras de lanzamiento,
-- t = clave del texto de lo cedido
local ELV_ALL = { m = { "mainbars", "buttons", "stance", "petbar", "multicast", "vehicle", "micromenu", "minimap", "buffs",
                        "nameplates", "chatmods", "tooltip", "bagster", "bags_skin" },
                  p = { "chat", "tooltip" }, uf = true, cb = true,
                  t = { "BARS", "MINIMAP", "MICRO", "BUFFS", "PLATES", "BAGS", "CHAT", "TOOLTIP", "UF", "CB" } }
-- EllesmereUI va por módulos: solo se cede lo de los módulos activos
local ELLES_PARTS = {
    { "EllesmereUIActionBars", { m = { "mainbars", "buttons", "stance", "petbar", "multicast", "vehicle", "micromenu" }, t = { "BARS", "MICRO" } } },
    { "EllesmereUIUnitFrames", { uf = true, cb = true, t = { "UF", "CB" } } },
    { "EllesmereUINameplates", { m = { "nameplates" }, t = { "PLATES" } } },
    { "EllesmereUIMinimap",    { m = { "minimap" }, t = { "MINIMAP" } } },
    { "EllesmereUIChat",       { m = { "chatmods" }, p = { "chat" }, t = { "CHAT" } } },
    { "EllesmereUIBags",       { m = { "bagster", "bags_skin" }, t = { "BAGS" } } },
    { "EllesmereUIQuestTracker", { m = { "questtracker" }, t = { "QUESTS" } } },
    { "EllesmereUISwingBars",  { m = { "swingtimer" }, p = { "swing" }, t = { "SWING" } } },
    { "EllesmereUIResourceBars", { m = { "personalresource" }, p = { "resource" }, t = { "RESOURCE" } } },
    { "EllesmereUICooldownManager", { p = { "cdm" }, t = { "CDM" } } },
    { "EllesmereUIQoL",        { p = { "qol" }, t = { "QOL" } } },
}

-- (6.6.2) Especialistas de la comunidad: el accesorio que se dedica a una sola cosa manda sobre Centinela UI.
-- No se borra nada: la parte queda en pausa y en Convivencia se puede usar igualmente (perfil: cenForce[accesorio]).
local SPECIALISTS = {
    { "WargamesPlater",             "Wargames Plater",              { m = { "nameplates" },   t = { "PLATES" } } },
    { "WargamesCooldownManager",    "Wargames Cooldown Manager",    { p = { "cdm" },          t = { "CDM" } } },
    { "PathwatchQuester",           "Pathwatch Quester",            { m = { "questtracker" }, t = { "QUESTS" } } },
    { "PathwatchAddonControlPanel", "Pathwatch Addon Control Panel", { m = { "addonmanager" }, t = { "ADDONS" } } },
}
CUI.SPECIALISTS = SPECIALISTS
CUI.AddonActive = AddonActive
function CUI:IsForced(name)
    local p = addon.db and addon.db.profile
    return p and type(p.cenForce) == "table" and p.cenForce[name] and true or false
end
function CUI:SetForced(name, on)
    local p = addon.db and addon.db.profile
    if not p then return end
    if type(p.cenForce) ~= "table" then p.cenForce = {} end
    p.cenForce[name] = on and true or nil
    local ok, err = pcall(CUI.Sync, CUI)
    if not ok then geterrorhandler()(err) end
    C:AskReload(L.CUI_RELOAD)
end

local ELV_MODULES, ELV_PIECES = {}, {}
CUI.ELV_PIECES = ELV_PIECES
CUI.rivals = {}          -- { {name=, texts={...}} }
CUI.owner = {}           -- "m:<módulo>", "p:<pieza>", "uf", "cb" -> { nombre, carpeta si es un especialista }
local function Detect()
    for k in pairs(ELV_MODULES) do ELV_MODULES[k] = nil end
    for k in pairs(ELV_PIECES) do ELV_PIECES[k] = nil end
    CUI.yieldUF, CUI.yieldCB = false, false
    local rivals = {}
    wipe(CUI.owner)
    local function Take(part, list, who, folder)
        local o = { who, folder }
        for _, m in ipairs(part.m or {}) do CUI.owner["m:" .. m] = o end
        for _, p in ipairs(part.p or {}) do CUI.owner["p:" .. p] = o end
        if part.uf then CUI.owner.uf = o end
        if part.cb then CUI.owner.cb = o end
        for _, m in ipairs(part.m or {}) do ELV_MODULES[m] = true end
        for _, p in ipairs(part.p or {}) do ELV_PIECES[p] = true end
        if part.uf then CUI.yieldUF = true end
        if part.cb then CUI.yieldCB = true end
        for _, t in ipairs(part.t or {}) do list[#list + 1] = t end
    end
    if AddonActive("ElvUI") then
        local r = { name = "ElvUI", texts = {} }
        Take(ELV_ALL, r.texts, r.name); rivals[#rivals + 1] = r
    end
    if AddonActive("EllesmereUI") then
        local r = { name = "EllesmereUI", texts = {} }
        for _, e in ipairs(ELLES_PARTS) do
            if AddonActive(e[1]) then Take(e[2], r.texts, r.name) end
        end
        if #r.texts > 0 then rivals[#rivals + 1] = r end
    end
    for _, s in ipairs(SPECIALISTS) do
        if AddonActive(s[1]) and not CUI:IsForced(s[1]) then
            local r = { name = s[2], texts = {} }
            Take(s[3], r.texts, r.name, s[1]); rivals[#rivals + 1] = r
        end
    end
    CUI.rivals = rivals
    CUI.elv = #rivals > 0
    return CUI.elv
end
CUI.DetectRivals = Detect
-- todos los módulos que se pueden ceder (para devolverlos cuando la otra interfaz ya no está)
local YIELDABLE = {}
do
    local seen = {}
    local function add(list) for _, m in ipairs(list or {}) do if not seen[m] then seen[m] = true; YIELDABLE[#YIELDABLE + 1] = m end end end
    add(ELV_ALL.m)
    for _, e in ipairs(ELLES_PARTS) do add(e[2].m) end
    for _, s in ipairs(SPECIALISTS) do add(s[3].m) end
end
Detect()

-------------------------------------------------------------------------------
-- Convivencia piezas propias <-> módulos Forever
-------------------------------------------------------------------------------
-- pieza propia -> módulos Forever que hacen lo mismo
local OVERLAP = {
    { "chat",    { "chatmods" } },
    { "tooltip", { "tooltip" } },
    { "swing",   { "swingtimer" } },
}
CUI.OVERLAP = OVERLAP

-- ¿Pieza propia encendida? (lo lee de CentinelaUIPiezasDB, que crea piezas/Arranque.lua)
function CUI:PieceOn(key)
    if CUI.elv and ELV_PIECES[key] then return false end
    local db = CUI.PiecesDB and CUI:PiecesDB()
    local p = db and db.profile
    return p and p.enabled ~= false and type(p[key]) == "table" and p[key].enabled == true or false
end

function CUI:Sync()
    local p = addon.db and addon.db.profile
    if not p or type(p.modules) ~= "table" then return end
    if type(p.cenOff) ~= "table" then p.cenOff = {} end
    Detect()   -- con el perfil ya cargado: cuenta lo que se quiere usar aquí igualmente
    local want, names = {}, {}
    for _, pair in ipairs(OVERLAP) do
        local on = CUI:PieceOn(pair[1])
        for _, m in ipairs(pair[2]) do
            names[m] = true
            if on then want[m] = true end
        end
    end
    for _, m in ipairs(YIELDABLE) do
        names[m] = true
        if ELV_MODULES[m] then want[m] = true end
    end
    for m in pairs(names) do
        local cfg = p.modules[m]
        if type(cfg) == "table" then
            if want[m] and cfg.enabled then
                cfg.enabled = false
                p.cenOff[m] = true
            elseif not want[m] and p.cenOff[m] then
                cfg.enabled = true
                p.cenOff[m] = nil
            end
        end
    end
    -- con ElvUI también se le dejan los marcos de unidad y las barras de lanzamiento (vuelven sin ElvUI)
    local function Cede(tbl, key, offKey, yield)
        if type(tbl) ~= "table" then return end
        if yield and tbl[key] ~= false then
            tbl[key] = false
            p.cenOff[offKey] = true
        elseif not yield and p.cenOff[offKey] then
            tbl[key] = true
            p.cenOff[offKey] = nil
        end
    end
    if type(p.unitframe) == "table" then
        for _, u in ipairs({ "player", "target", "focus", "pet", "party", "tot", "fot", "boss" }) do
            Cede(p.unitframe[u], "enabled", "uf_" .. u, CUI.yieldUF)
        end
    end
    if type(p.castbar) == "table" then
        Cede(p.castbar, "enabled", "cb_player", CUI.yieldCB)
        Cede(p.castbar.target, "enabled", "cb_target", CUI.yieldCB)
        Cede(p.castbar.focus, "enabled", "cb_focus", CUI.yieldCB)
    end
    -- un solo vendedor de chatarra y reparador: el de calidad de vida si está encendida; si no, el comerciante Forever
    local qol = CUI:PieceOn("qol")
    local merchant = p.modules.merchant
    if type(merchant) == "table" then
        for _, k in ipairs({ "autoSellJunk", "autoRepair" }) do
            if qol and merchant[k] then
                merchant[k] = false
                p.cenOff["merchant_" .. k] = true
            elseif not qol and p.cenOff["merchant_" .. k] then
                merchant[k] = true
                p.cenOff["merchant_" .. k] = nil
            end
        end
    end
    -- una sola bolsa de botones del minimapa: la propia
    local bag = CUI:PieceOn("buttonbag")
    if type(p.minimap) == "table" then
        if bag and p.minimap.collector_enabled ~= false then
            p.minimap.collector_enabled = false
            p.cenOff.collector = true
        elseif not bag and p.cenOff.collector then
            p.minimap.collector_enabled = true
            p.cenOff.collector = nil
        end
    end
end

-- RefreshConfig corre al crear la base de datos (antes de montar nada) y al cambiar de perfil
local refresh = addon.RefreshConfig
if refresh then
    addon.RefreshConfig = function(self, ...)
        local ok, err = pcall(CUI.Sync, CUI)
        if not ok then geterrorhandler()(err) end
        return refresh(self, ...)
    end
end

-------------------------------------------------------------------------------
-- Perfiles: los de la Suite
-------------------------------------------------------------------------------
-- Antes de crear la base de datos se apunta a este personaje el perfil de la Suite (así no hay un perfil
-- distinto por personaje ni un cambio de perfil nada más entrar)
local core = addon.core
if core and core.OnInitialize then
    local init = core.OnInitialize
    core.OnInitialize = function(self, ...)
        local sv = _G.CentinelaUIDB
        if type(sv) ~= "table" then sv = {}; _G.CentinelaUIDB = sv end
        if type(sv.profileKeys) ~= "table" then sv.profileKeys = {} end
        if C.Profiles.Rename then C.Profiles.Rename(sv.profiles) end      -- «Don Arequipa» -> «Perfil Básico»
        for ch, n in pairs(sv.profileKeys) do if n == "Don Arequipa" then sv.profileKeys[ch] = C.DEFAULT_PROFILE end end
        sv.profileKeys[C.CHARKEY] = C.Profiles:Current()
        local r = init(self, ...)
        CUI:LinkProfiles()
        return r
    end
end

-- (6.9) La Suite copia, restablece, exporta e importa también los ajustes de la interfaz
function CUI:LinkProfiles()
    local db = addon.db
    if CUI.linked or not (C.Profiles.RegisterExternal and db and db.sv and db.CopyProfile) then return end
    CUI.linked = true
    local TMP = "~centinela"
    C.Profiles:RegisterExternal("CentinelaUIDB", {
        profiles = function() db.sv.profiles = db.sv.profiles or {}; return db.sv.profiles end,
        defaults = function() return addon.defaults and addon.defaults.profile end,
        put = function(data)
            CUI.FollowProfile()
            if db:GetCurrentProfile() ~= C.Profiles:Current() then return end      -- en combate no se cambia
            if type(data) ~= "table" then db:ResetProfile() return end
            db.sv.profiles[TMP] = C.CopyTable(data)
            db:CopyProfile(TMP, true)
            db.sv.profiles[TMP] = nil
        end,
    })
end

local pendingProfile
local function FollowProfile()
    local db = addon.db
    if not (db and db.SetProfile and db.GetCurrentProfile) then return end
    local name = C.Profiles:Current()
    if db:GetCurrentProfile() == name then return end
    if InCombatLockdown() then pendingProfile = true return end
    pendingProfile = nil
    local ok, err = pcall(db.SetProfile, db, name)
    if not ok then geterrorhandler()(err) end
end
CUI.FollowProfile = FollowProfile
C:Listen("CENTINELA_PROFILE_CHANGED", FollowProfile)
C:Listen("PLAYER_REGEN_ENABLED", function() if pendingProfile then FollowProfile() end end)

-------------------------------------------------------------------------------
-- Ajustes: siempre en el centro de control
-------------------------------------------------------------------------------
function CUI:LoadOptions()
    if IsAddOnLoaded(CUI.OPTIONS) then return true end
    local _, _, _, _, _, reason = GetAddOnInfo(CUI.OPTIONS)
    if reason == "MISSING" then return false end
    local loaded = LoadAddOn(CUI.OPTIONS)
    if loaded then addon.OptionsLoaded = true end
    return loaded and true or false
end

-- Abre la página de la interfaz que corresponde a una pestaña Forever (o la primera)
function CUI:Open(tab)
    if type(tab) == "string" and tab ~= "" and CUI.TAB_PAGE then
        C:Open("ui", CUI.TAB_PAGE[tab] or tab)
    else
        C:Open("ui")
    end
end

function addon:ToggleOptionsUI(msg)
    if InCombatLockdown() then C:Print(L.CUI_COMBAT) return end
    local f = C.Control and C.Control.frame
    local cur = C.Control and C.Control.current
    if f and f:IsShown() and cur and cur.def and cur.def.key == "ui" and (msg == nil or msg == "") then
        f:Hide()
        return
    end
    CUI:Open(msg)
end

-------------------------------------------------------------------------------
-- Modo edición compartido
-------------------------------------------------------------------------------
local Editor = addon.EditorMode
local syncing = false

function CUI:SetEditMode(on)
    if on == nil then on = not C.EditMode:IsActive() end
    C.EditMode:Toggle(on and true or false)
end

C:Listen("CENTINELA_EDITMODE", function(on)
    local P = addon.Piezas
    if P and P.SetUnlocked then
        local ok, err = pcall(P.SetUnlocked, P, on)
        if not ok then geterrorhandler()(err) end
    end
    if syncing or not Editor or InCombatLockdown() then return end
    syncing = true
    if on and not Editor:IsActive() then pcall(Editor.Show, Editor)
    elseif not on and Editor:IsActive() then pcall(Editor.Hide, Editor) end
    syncing = false
end)

if Editor and Editor.Show and Editor.Hide then
    hooksecurefunc(Editor, "Show", function()
        if syncing or not Editor:IsActive() or C.EditMode:IsActive() then return end
        syncing = true
        C.EditMode:Toggle(true)
        syncing = false
    end)
    hooksecurefunc(Editor, "Hide", function()
        if syncing or Editor:IsActive() or not C.EditMode:IsActive() then return end
        syncing = true
        C.EditMode:Toggle(false)
        syncing = false
    end)
end

-------------------------------------------------------------------------------
-- /cui
-------------------------------------------------------------------------------
local EDIT = { editar = true, edit = true, editor = true, mover = true }
SLASH_CENTINELAUICMD1 = "/cui"
SlashCmdList["CENTINELAUICMD"] = function(msg)
    msg = strtrim(msg or "")
    local cmd = msg:match("^(%S*)") or ""
    cmd = cmd:lower()
    if cmd == "" or cmd == "config" or cmd == "opciones" then
        if InCombatLockdown() then C:Print(L.CUI_COMBAT) return end
        CUI:Open()
    elseif EDIT[cmd] then
        CUI:SetEditMode()
    elseif cmd == "ayuda" then
        C:Print(L.CUI_HELP)
        if addon.ForeverSlash then pcall(addon.ForeverSlash, "help") end
    elseif addon.ForeverSlash then
        local ok, err = pcall(addon.ForeverSlash, msg)
        if not ok then geterrorhandler()(err) end
    end
end
C:RegisterSlash({ "interfaz", "ui", "cui" }, function(rest)
    SlashCmdList["CENTINELAUICMD"](rest)
end, L.CUI_HELP)

-------------------------------------------------------------------------------
-- Registro en el núcleo (las páginas las declara Nucleo/Paginas.lua, que carga al final)
-------------------------------------------------------------------------------
CUI.def = C:RegisterAddon({
    key = "ui", addon = "Centinela_UI", title = L.CUI_TITLE, icon = CUI.ICON, order = 30, version = "6.2.0",
    desc = L.CUI_DESC,
    pages = function(O) if CUI.BuildPages then CUI.BuildPages(O) end end,
    onChange = function(path, value) if CUI.OnOptionChanged then CUI.OnOptionChanged(path, value) end end,
})

-------------------------------------------------------------------------------
-- Avisos al entrar: ElvUI (una vez) y el accesorio original (si sigue activo)
-------------------------------------------------------------------------------
local ORIGINAL = "Dragon" .. "UI"
StaticPopupDialogs["CENTINELAUI_ORIGINAL"] = {
    text = "%s", button1 = L.CUI_DISABLE, button2 = L.CUI_LATER,
    OnAccept = function()
        DisableAddOn(ORIGINAL)
        DisableAddOn(ORIGINAL .. "_Options")
        C:Reload()
    end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
}

local watch = CreateFrame("Frame")
watch:RegisterEvent("PLAYER_LOGIN")
watch:SetScript("OnEvent", function(self)
    self:UnregisterAllEvents()
    Detect()
    if CUI.elv then
        local db = CUI.PiecesDB and CUI:PiecesDB()
        local g = db and db.global
        -- se avisa una vez por cada combinación distinta de lo cedido
        local sig = {}
        for _, r in ipairs(CUI.rivals) do sig[#sig + 1] = r.name .. ":" .. table.concat(r.texts, ",") end
        sig = table.concat(sig, ";")
        if g and g.elvWarned ~= sig then
            g.elvWarned = sig
            C:After(4, function()
                for _, r in ipairs(CUI.rivals) do
                    local parts = {}
                    for _, t in ipairs(r.texts) do parts[#parts + 1] = L["CUI_Y_" .. t] end
                    C:Print(string.format(L.CUI_RIVAL, r.name, table.concat(parts, ", ")))
                end
            end)
        end
    elseif CUI.PiecesDB then
        local db = CUI:PiecesDB()
        if db and db.global then db.global.elvWarned = nil end
    end
    if IsAddOnLoaded(ORIGINAL) then
        local d = StaticPopup_Show("CENTINELAUI_ORIGINAL", L.CUI_ORIGINAL)
        if d then d:SetFrameStrata("FULLSCREEN_DIALOG") end
    end
end)

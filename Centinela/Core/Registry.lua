--[[
    Centinela Suite 6 - Registro de addons, contenedores, comandos e inicio
      C:RegisterAddon{ key, title, icon, order, pages, onInit, onEnable, addon, version, desc, onChange }
      C:Holder(clave) / C:HolderConfig(clave)
      C:RegisterSlash({palabras}, fn, ayuda)
]]
local C = Centinela
local L = C.L

-------------------------------------------------------------------------------
-- Catálogo de las piezas de Centinela 6 (para el Inicio y el instalador)
-------------------------------------------------------------------------------
C.CATALOG = {
    { addon = "Centinela",             key = "suite",    title = "Centinela Suite",  icon = C.LOGO,                          desc = "CAT_DESC_SUITE" },
    { addon = "Centinela_BossMods",    key = "bossmods", title = "Boss Mods",        icon = "Achievement_Boss_LichKing",     desc = "CAT_DESC_BOSSMODS" },
    { addon = "Centinela_UI",          key = "ui",       title = "Interfaz",         icon = "INV_Misc_Head_Dragon_Bronze",   desc = "CAT_DESC_UI" },
    { addon = "Centinela_DamageMeter", key = "meter",    title = "Damage Meter",     icon = "Spell_Nature_Bloodlust",        desc = "CAT_DESC_METER" },
    { addon = "Centinela_Banda",       key = "banda",    title = "Marcos de Banda",  icon = "Spell_Holy_PrayerOfHealing02",  desc = "CAT_DESC_BANDA" },
}

-- Estado de un addon por su carpeta: "loaded", "disabled", "missing" (y título del .toc)
local installedCache
function C:AddonState(folder)
    if not installedCache then
        installedCache = {}
        for i = 1, GetNumAddOns() do
            local name, title, _, enabled = GetAddOnInfo(i)
            if name then installedCache[name] = { title = title, enabled = enabled and true or false } end
        end
    end
    local info = installedCache[folder]
    if not info then return "missing" end
    if IsAddOnLoaded(folder) then return "loaded", info.title end
    local _, _, _, enabled = GetAddOnInfo(folder)
    if enabled then return "enabled", info.title end   -- activado pero sin cargar (a la espera de recargar o bajo demanda)
    return "disabled", info.title
end

-------------------------------------------------------------------------------
-- Registro de addons
-------------------------------------------------------------------------------
C.addons = {}       -- clave -> definición
C.addonList = {}    -- ordenado por order
local loggedIn = false

local function Sort()
    table.sort(C.addonList, function(a, b)
        local oa, ob = a.order or 50, b.order or 50
        if oa ~= ob then return oa < ob end
        return tostring(a.title) < tostring(b.title)
    end)
end

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
end

local function Start(def)
    if def.started then return end
    def.started = true
    SafeCall(def.onInit, def)
    SafeCall(def.onEnable, def)
end

function C:RegisterAddon(def)
    if type(def) ~= "table" or type(def.key) ~= "string" then return end
    local old = C.addons[def.key]
    if old then
        for i, d in ipairs(C.addonList) do if d == old then table.remove(C.addonList, i) break end end
    end
    def.title = def.title or def.key
    C.addons[def.key] = def
    C.addonList[#C.addonList + 1] = def
    Sort()
    if loggedIn then Start(def) end
    if C.Control and C.Control.OnAddonRegistered then C.Control:OnAddonRegistered(def) end
    return def
end

function C:GetAddon(key) return C.addons[key] end

-- Definición registrada que corresponde a una entrada del catálogo
function C:AddonForCatalog(entry)
    local def = C.addons[entry.key]
    if def then return def end
    for _, d in ipairs(C.addonList) do if d.addon == entry.addon then return d end end
end

-------------------------------------------------------------------------------
-- Contenedores con escala y alfa (los marcos movibles cuelgan de aquí)
-------------------------------------------------------------------------------
local holders = {}

function C:HolderConfig(key)
    local p = C.db and C.db.profile
    if not p then return { scale = 1, alpha = 1 } end
    p.holders = type(p.holders) == "table" and p.holders or {}
    local h = p.holders[key]
    if type(h) ~= "table" then h = {}; p.holders[key] = h end
    if h.scale == nil then h.scale = 1 end
    if h.alpha == nil then h.alpha = 1 end
    return h
end

local function ApplyHolder(key, f)
    local cfg = C:HolderConfig(key)
    local global = (C.db and C.db.profile and C.db.profile.scale) or 1
    f:SetScale(math.max(0.3, math.min(3, (cfg.scale or 1) * global)))
    f:SetAlpha(cfg.alpha or 1)
end

function C:Holder(key)
    key = tostring(key or "general")
    local f = holders[key]
    if f then return f end
    f = CreateFrame("Frame", "CentinelaHolder_" .. key:gsub("[^%w_]", "_"), UIParent)
    f:SetAllPoints(UIParent)
    f:SetFrameStrata("MEDIUM")
    f:EnableMouse(false)
    f.key = key
    holders[key] = f
    if C.db then ApplyHolder(key, f) end
    return f
end

function C:ApplyHolders()
    for key, f in pairs(holders) do ApplyHolder(key, f) end
end

-------------------------------------------------------------------------------
-- Diálogos
-------------------------------------------------------------------------------
local function Raise(d)
    if d and d.SetFrameStrata then d:SetFrameStrata("FULLSCREEN_DIALOG"); d:Raise() end
    return d
end

StaticPopupDialogs["CENTINELA6_CONFIRM"] = {
    text = "%s", button1 = YES, button2 = NO, timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    OnAccept = function(_, data) if type(data) == "function" then data() end end,
}
StaticPopupDialogs["CENTINELA6_RELOAD"] = {
    text = "%s", button1 = RELOADUI or "Recargar", button2 = LATER or "Más tarde", timeout = 0, whileDead = 1,
    hideOnEscape = 1, preferredIndex = 3,
    OnAccept = function() C:Reload() end,
}

function C:Confirm(text, fn)
    return Raise(StaticPopup_Show("CENTINELA6_CONFIRM", text, nil, fn))
end

function C:AskReload(text)
    return Raise(StaticPopup_Show("CENTINELA6_RELOAD", text or L.RELOAD_ASK))
end

-- Recargar: nunca en combate
function C:Reload()
    if InCombatLockdown() then
        C:Print(L.RELOAD_COMBAT)
        C.reloadAfterCombat = true
        return
    end
    ReloadUI()
end
C:Listen("PLAYER_REGEN_ENABLED", function()
    if C.reloadAfterCombat then
        C.reloadAfterCombat = nil
        C:AskReload()
    end
end)

-------------------------------------------------------------------------------
-- Comandos: /cen y /centinela
-------------------------------------------------------------------------------
local slash = {}
local slashOrder = {}

function C:RegisterSlash(words, fn, help)
    if type(words) == "string" then words = { words } end
    if type(words) ~= "table" or type(fn) ~= "function" then return end
    local entry = { words = words, fn = fn, help = help }
    for _, w in ipairs(words) do slash[w:lower()] = entry end
    slashOrder[#slashOrder + 1] = entry
end

local function Help()
    C:Print(L.HELP_HEADER)
    for _, e in ipairs(slashOrder) do
        if e.help then DEFAULT_CHAT_FRAME:AddMessage("  |cffc8a45a/cen " .. e.words[1] .. "|r  " .. e.help) end
    end
end

local function SlashHandler(input)
    input = strtrim(input or "")
    local cmd, rest = input:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()
    if cmd == "" then C:Open() return end
    local e = slash[cmd]
    if e then
        local ok, err = pcall(e.fn, rest or "")
        if not ok then geterrorhandler()(err) end
        return
    end
    Help()
end

SLASH_CENTINELASUITE1 = "/cen"
SLASH_CENTINELASUITE2 = "/centinela"
SlashCmdList["CENTINELASUITE"] = SlashHandler

C:RegisterSlash({ "ayuda", "help", "?" }, Help)
C:RegisterSlash({ "editar", "edit", "mover" }, function() C.EditMode:Toggle() end, L.HELP_EDIT)
C:RegisterSlash({ "perfiles", "perfil", "profiles" }, function() C:Open("suite", "perfiles") end, L.HELP_PROFILES)
C:RegisterSlash({ "ajustes", "opciones", "config" }, function() C:Open("suite", "ajustes") end, L.HELP_SETTINGS)
C:RegisterSlash({ "instalar", "instalador", "install" }, function() C.Installer:Show() end, L.HELP_INSTALL)
C:RegisterSlash({ "minimapa", "minimap" }, function()
    local g = C.db.global.minimap
    g.show = not g.show
    C.Minimap:Update()
end, L.HELP_MINIMAP)
C:RegisterSlash({ "errores", "errors", "bugs" }, function() C.Errors:Toggle() end, L.HELP_ERRORS)
C:RegisterSlash({ "version", "ver" }, function()
    C:Print(string.format(L.MSG_VERSION, C.VERSION))
    for _, e in ipairs(C.CATALOG) do
        local st = C:AddonState(e.addon)
        DEFAULT_CHAT_FRAME:AddMessage("  " .. e.title .. ": " .. (L["STATE_" .. st] or st))
    end
end, L.HELP_VERSION)

-------------------------------------------------------------------------------
-- Inicio
-------------------------------------------------------------------------------
C.SUITE_DEFAULTS = {
    profile = {
        scale = 1,          -- escala general de los marcos de Centinela (contenedores)
        positions = {},     -- modo edición: clave -> { punto, puntoRelativo, x, y }
        holders = {},       -- clave -> { scale, alpha }
    },
    global = {
        minimap = { show = true, angle = 200 },
        controlScale = 1,   -- escala del centro de control
        installed = false,
        errors = { enabled = true, list = {} },
        grid = true,
    },
}

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= C.ADDON then return end
        self:UnregisterEvent("ADDON_LOADED")
        C.Profiles:InitPending()
        C.db = C:NewDB("CentinelaDB", C.SUITE_DEFAULTS)
        if C.db.global.estilo and C.PonerMedios then C:PonerMedios() end
        C:BindDB("suite", C.db)
        C.db.OnProfileChanged = function()
            C:ApplyHolders()
            if C.EditMode then C.EditMode:ApplyAll() end
        end
        C:ApplyHolders()
        if C.Errors then C.Errors:Init() end
        return
    end
    -- PLAYER_LOGIN: todos los addons ya cargaron
    self:UnregisterEvent("PLAYER_LOGIN")
    loggedIn = true
    for _, step in ipairs({
        function() C.EditMode:ApplyAll() end,
        function() C.Minimap:Init() end,
    }) do SafeCall(step) end
    local list = {}
    for i = 1, #C.addonList do list[i] = C.addonList[i] end
    for _, def in ipairs(list) do Start(def) end
    C:Fire("CENTINELA_READY")
    C:Print(string.format(L.MSG_LOADED, C.VERSION))
    if not C.db.global.installed then
        C:After(3, function() if not InCombatLockdown() then C.Installer:Show() end end)
    end
end)

--[[
    Centinela UI - Páginas en el centro de control de Centinela Suite
      Diseño       selector de los tres diseños, modo edición, modo de teclas y recargar
      Núcleo / Marcos / Barras / Ventanas: las pestañas de la interfaz Forever (se pintan aquí dentro y cargan
                   Centinela_UIOpciones la primera vez que se abren)
      Piezas propias: chat Glass, bolsa de botones, gestor de reutilizaciones, golpes, calidad de vida e información
      Añadidos     buscador de grupos, contador de cola, logros, misiones, pieles y social
    Los perfiles son los de la Suite (la pestaña de perfiles de la interfaz Forever no sale).
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
local CUI = addon and addon.CUI
if not CUI or not C or not C.Kit then return end
local K = C.Kit
local COL = K.COLORS

C:AddLocale("esES", {
    CUI_PAGE_DESIGN = "Diseño", CUI_PAGE_CORE = "General", CUI_PAGE_FRAMES = "Marcos", CUI_PAGE_BARS = "Barras",
    CUI_PAGE_WINDOWS = "Ventanas y mapa", CUI_PAGE_PIECES = "Piezas propias", CUI_PAGE_EXTRAS = "Añadidos",
    CUI_TAB_general = "General", CUI_TAB_modules = "Módulos", CUI_TAB_enhancements = "Mejoras",
    CUI_TAB_unitframes = "Marcos de unidad", CUI_TAB_nameplates = "Placas", CUI_TAB_auras = "Auras",
    CUI_TAB_actionbars = "Barras de acción", CUI_TAB_additionalbars = "Barras adicionales",
    CUI_TAB_xprepbars = "Experiencia y reputación", CUI_TAB_castbars = "Barras de lanzamiento",
    CUI_TAB_minimap = "Minimapa", CUI_TAB_questtracker = "Seguimiento de misiones", CUI_TAB_chat = "Chat de la interfaz",
    CUI_TAB_micromenu = "Micromenú", CUI_TAB_bags = "Bolsas", CUI_TAB_panels = "Ventanas (personaje, profesiones...)",
    CUI_P_chat = "Chat Glass", CUI_P_buttonbag = "Bolsa de botones", CUI_P_cdm = "Gestor de reutilizaciones",
    CUI_P_swing = "Golpes y tiempo global", CUI_P_qol = "Calidad de vida", CUI_P_tooltip = "Información (tooltips)",
    CUI_P_chat_HELP = "Chat transparente al estilo Glass: se desvanece, enseña el historial al pasar el ratón, acorta los canales y marca los enlaces. Sustituye al chat de la interfaz Forever.",
    CUI_P_buttonbag_HELP = "Junta en un solo botón del minimapa los botones de todos los accesorios. Sustituye a la bolsa del minimapa de la interfaz Forever.",
    CUI_P_cdm_HELP = "Tus reutilizaciones, beneficios, procs y abalorios en un bloque bajo el personaje, con su barra de lanzamiento y la barra de recursos.",
    CUI_P_swing_HELP = "Barras del golpe de arma (mano derecha, izquierda y a distancia) y del tiempo global. Sustituye al temporizador de golpes de la interfaz Forever.",
    CUI_P_qol_HELP = "Ayudas sueltas: reparar y vender chatarra, aceptar invitaciones y resurrecciones, avisos de combate y de vida baja, mira y anillo del cursor.",
    CUI_P_tooltip_HELP = "Tooltips con color de clase o de calidad, barra de vida, nivel de objeto e identificadores. Sustituye a la información de la interfaz Forever.",
    CUI_P_contador = "Contador de objetivo",
    CUI_P_contador_HELP = "Cuántos de tu grupo o banda tienen seleccionado a tu objetivo, a tu foco o a cada jefe. Pasa el ratón por el número para ver quiénes. Solo sale en grupo.",
    CUI_TC_target = "En el marco del objetivo", CUI_TC_focus = "En el marco del foco", CUI_TC_boss = "En los marcos de jefe",
    CUI_TC_names = "Lista de nombres debajo del número", CUI_TC_max = "Nombres como máximo",
    CUI_PIECE_ON = "Activar esta pieza",
    CUI_PIECES_ON = "Activar las piezas propias",
    CUI_PIECES_HELP = "Piezas que hace Centinela y que la interfaz Forever no tiene (o que hace distinto). Cuando una está encendida, la parte de la interfaz Forever que hace lo mismo se pone en pausa.",
    CUI_EXTRAS_HELP = "Ventanas nuevas con el diseño Forever. Se aplican al recargar.",
    CUI_X_finder = "Buscador de grupos (/buscador)", CUI_X_queue = "Contador de cola",
    CUI_X_achievements = "Ventana de logros (/logros)", CUI_X_questlog = "Registro de misiones",
    CUI_X_skins = "Pieles Forever de las ventanas de Blizzard", CUI_X_social = "Ventana social (/social)",
    CUI_X_socialScale = "Tamaño de la ventana social",
    CUI_X_inspect = "Inspección que no se cierra sola, con resumen", CUI_X_trade = "Comercio con avisos y registro (/comercios)",
    CUI_X_mail = "Agenda y ayudas del correo", CUI_X_menu = "Menú de jugador con iconos, marcas y más opciones",
    CUI_X_queue_HELP = "Sale mientras estás en cola. Mayús + arrastrar para moverlo.",
    CUI_BTN_EDIT = "Modo edición", CUI_BTN_KEYS = "Modo de teclas", CUI_BTN_RELOAD = "Recargar",
    CUI_DESIGN_NOW = "Diseño elegido: |cffffd100%s|r",
    CUI_LOADING = "Cargando los ajustes...",
})
C:AddLocale("enUS", {
    CUI_PAGE_DESIGN = "Design", CUI_PAGE_CORE = "General", CUI_PAGE_FRAMES = "Frames", CUI_PAGE_BARS = "Bars",
    CUI_PAGE_WINDOWS = "Windows and map", CUI_PAGE_PIECES = "Own pieces", CUI_PAGE_EXTRAS = "Extras",
    CUI_TAB_general = "General", CUI_TAB_modules = "Modules", CUI_TAB_enhancements = "Enhancements",
    CUI_TAB_unitframes = "Unit frames", CUI_TAB_nameplates = "Nameplates", CUI_TAB_auras = "Auras",
    CUI_TAB_actionbars = "Action bars", CUI_TAB_additionalbars = "Additional bars",
    CUI_TAB_xprepbars = "XP and reputation", CUI_TAB_castbars = "Cast bars",
    CUI_TAB_minimap = "Minimap", CUI_TAB_questtracker = "Quest tracker", CUI_TAB_chat = "Interface chat",
    CUI_TAB_micromenu = "Micro menu", CUI_TAB_bags = "Bags", CUI_TAB_panels = "Windows (character, professions...)",
    CUI_P_chat = "Glass chat", CUI_P_buttonbag = "Button bag", CUI_P_cdm = "Cooldown manager",
    CUI_P_swing = "Swing and global cooldown", CUI_P_qol = "Quality of life", CUI_P_tooltip = "Tooltips",
    CUI_P_chat_HELP = "Glass-style transparent chat: fades out, shows history on mouseover, shortens channels and marks links. Replaces the Forever interface chat.",
    CUI_P_buttonbag_HELP = "Gathers every addon minimap button into one button. Replaces the Forever interface minimap bag.",
    CUI_P_cdm_HELP = "Your cooldowns, buffs, procs and trinkets in one block under your character, with its cast bar and the resource bar.",
    CUI_P_swing_HELP = "Weapon swing bars (main hand, off hand and ranged) and the global cooldown. Replaces the Forever interface swing timer.",
    CUI_P_qol_HELP = "Small helpers: repair and sell junk, accept invites and resurrections, combat and low health alerts, crosshair and cursor ring.",
    CUI_P_tooltip_HELP = "Tooltips with class or quality colours, health bar, item level and IDs. Replaces the Forever interface tooltips.",
    CUI_P_contador = "Target counter",
    CUI_P_contador_HELP = "How many of your party or raid have your target, your focus or each boss targeted. Hover the number to see who. Only shown in a group.",
    CUI_TC_target = "On the target frame", CUI_TC_focus = "On the focus frame", CUI_TC_boss = "On the boss frames",
    CUI_TC_names = "Name list below the number", CUI_TC_max = "Maximum names",
    CUI_PIECE_ON = "Enable this piece",
    CUI_PIECES_ON = "Enable the own pieces",
    CUI_PIECES_HELP = "Pieces made by Centinela that the Forever interface does not have (or does differently). When one is on, the part of the Forever interface that does the same is paused.",
    CUI_EXTRAS_HELP = "New windows with the Forever look. Applied on reload.",
    CUI_X_finder = "Group finder (/buscador)", CUI_X_queue = "Queue timer",
    CUI_X_achievements = "Achievements window (/logros)", CUI_X_questlog = "Quest log",
    CUI_X_skins = "Forever skins for the Blizzard windows", CUI_X_social = "Social window (/social)",
    CUI_X_socialScale = "Social window size",
    CUI_X_inspect = "Inspect window that stays open, with summary", CUI_X_trade = "Trade with alerts and log (/trades)",
    CUI_X_mail = "Mail address book and helpers", CUI_X_menu = "Player menu with icons, marks and more options",
    CUI_X_queue_HELP = "Shown while you are queued. Shift + drag to move it.",
    CUI_BTN_EDIT = "Edit mode", CUI_BTN_KEYS = "Keybind mode", CUI_BTN_RELOAD = "Reload",
    CUI_DESIGN_NOW = "Current design: |cffffd100%s|r",
    CUI_LOADING = "Loading the settings...",
})
local L = C.L

-------------------------------------------------------------------------------
-- Grupos de pestañas de la interfaz Forever
-------------------------------------------------------------------------------
local GROUPS = {
    { key = "nucleo",   title = "CUI_PAGE_CORE",    icon = "INV_Misc_Gear_01",            tabs = { "general", "modules", "enhancements" } },
    { key = "marcos",   title = "CUI_PAGE_FRAMES",  icon = "Achievement_Character_Human_Male", tabs = { "unitframes", "nameplates", "auras" } },
    { key = "barras",   title = "CUI_PAGE_BARS",    icon = "INV_Misc_Book_09",            tabs = { "actionbars", "additionalbars", "xprepbars", "castbars" } },
    { key = "ventanas", title = "CUI_PAGE_WINDOWS", icon = "INV_Misc_Map_01",             tabs = { "minimap", "questtracker", "chat", "micromenu", "bags", "panels" } },
}
CUI.TAB_PAGE = {}
CUI.hosts = {}
for _, g in ipairs(GROUPS) do
    for _, t in ipairs(g.tabs) do CUI.TAB_PAGE[t] = "f_" .. t end
end
-- la pestaña de perfiles no sale (los perfiles son los de la Suite): se va a la página de diseño
CUI.TAB_PAGE.profiles = "diseno"

-- Alto visible de la zona de contenido del centro de control
local function VisibleHeight()
    local sc = C.Control and C.Control.scroll
    local h = sc and sc:GetHeight() or 0
    if h < 200 then h = 480 end
    return h - 12
end

local function Message(f)
    if not f.msg then
        f.msg = K:Text(f, 13, COL.muted)
        f.msg:SetPoint("TOPLEFT", 8, -12)
        f.msg:SetPoint("RIGHT", -8, 0)
        f.msg:SetJustifyH("LEFT")
    end
    return f.msg
end

-- Página que pinta una pestaña de la interfaz Forever
local function ForeverTab(O, pageKey, tab)
    O:Custom(pageKey, function(f)
        CUI.hosts[tab] = f
        f:SetWidth(620)
        local h = VisibleHeight()
        f:SetHeight(h)
        f.Refresh = function(self)
            if not self:IsVisible() then return end
            if InCombatLockdown() then Message(self):SetText(L.CUI_COMBAT) return end
            if not CUI:LoadOptions() or not addon.OptionsPanel then Message(self):SetText(L.CUI_NO_OPTIONS) return end
            Message(self):SetText("")
            addon.OptionsPanel:Render(tab)
        end
        f:SetScript("OnHide", function()
            local Panel = addon.OptionsPanel
            if Panel and Panel.currentTab == tab and Panel.Release then
                Panel.Release()
                Panel.currentTab = nil
            end
        end)
        return h
    end)
end

-- Página de una pieza propia: interruptor (se encuentra con el buscador) y el resto de sus ajustes
local function PiecePage(O, key, icon)
    local page = "ui_" .. key
    O:Page({ key = page, title = L["CUI_P_" .. key], icon = icon, parent = "piezas" })
    O:Text(page, L["CUI_P_" .. key .. "_HELP"])
    if CUI.elv and CUI.ELV_PIECES and CUI.ELV_PIECES[key] then
        O:Text(page, "|cffff8040" .. L.CUI_ELVUI_PIECE .. "|r")
        return
    end
    O:Toggle(page, L.CUI_PIECE_ON, {
        get = function() local P = addon.Piezas; return P and P.db and P.db[key] and P.db[key].enabled end,
        set = function(v) CUI:SetPieceEnabled(key, v) end,
    })
    O:Custom(page, function(f)
        local UIO = CUI:LoadOptions() and addon.UIOpciones
        local build = UIO and UIO.Piezas and UIO.Piezas[key]
        if not build or not (addon.Piezas and addon.Piezas.db) then
            Message(f):SetText(L.CUI_NO_OPTIONS)
            return 40
        end
        local ok, h = pcall(build, f)
        if not ok then geterrorhandler()(h); return 40 end
        return h
    end)
end

-- Contador de objetivo: sus ajustes caben en el formulario normal
local function CounterPage(O)
    local page = "ui_contador"
    O:Page({ key = page, title = L.CUI_P_contador, icon = "Ability_Hunter_SniperShot", parent = "piezas" })
    O:Text(page, L.CUI_P_contador_HELP)
    local function Path(key)
        return {
            get = function() local P = addon.Piezas; return P and P.db and P.db.contador[key] end,
            set = function(v)
                local P = addon.Piezas
                if not (P and P.db) then return end
                P.db.contador[key] = v
                CUI.ApplyPiece("contador")
            end,
        }
    end
    O:Toggle(page, L.CUI_PIECE_ON, {
        get = Path("enabled").get,
        set = function(v) CUI:SetPieceEnabled("contador", v) end,
    })
    for _, key in ipairs({ "target", "focus", "boss", "names" }) do O:Toggle(page, L["CUI_TC_" .. key], Path(key)) end
    O:Slider(page, L.CUI_TC_max, Path("maxNames"), 1, 25, 1)
end

-- Ajuste de un añadido (perfil de la interfaz Forever: <clave> ~= false)
local function ExtraToggle(O, page, text, getter, setter, help)
    O:Toggle(page, text, {
        get = function() local p = addon.db and addon.db.profile; return p and getter(p) end,
        set = function(v)
            local p = addon.db and addon.db.profile
            if not p then return end
            setter(p, v)
            C:AskReload(L.CUI_RELOAD)
        end,
    }, help)
end

-------------------------------------------------------------------------------
-- Declaración de las páginas (el núcleo la llama la primera vez que se abre el centro de control)
-------------------------------------------------------------------------------
function CUI.BuildPages(O)
    -- Diseño
    O:Page({ key = "diseno", title = L.CUI_PAGE_DESIGN, icon = CUI.ICON })
    O:Section("diseno", L.CUI_DESIGN)
    O:Text("diseno", L.CUI_DESIGN_HELP)
    O:Select("diseno", L.CUI_DESIGN, {
        get = function() return CUI:GetDesign() end,
        set = function(v) CUI:ApplyDesign(v) end,
    }, CUI:DesignOptions())
    for _, d in ipairs(CUI.DESIGNS) do
        O:Text("diseno", "|cffffd100" .. d.text .. ":|r " .. d.desc)
    end
    O:Button("diseno", L.CUI_BTN_EDIT, function() CUI:SetEditMode(true) end)
    O:Button("diseno", L.CUI_BTN_KEYS, function()
        if InCombatLockdown() then return end
        C:CloseControl()
        if addon.ForeverSlash then addon.ForeverSlash("kb") end
    end)
    O:Button("diseno", L.CUI_BTN_RELOAD, function() C:Reload() end)

    -- Convivencia: qué lleva cada accesorio especialista y si se quiere usar aquí igualmente
    O:Page({ key = "convivencia", title = L.CUI_PAGE_COEX, icon = "INV_Misc_GroupLooking" })
    O:Text("convivencia", L.CUI_COEX_HELP)
    local any
    for _, s in ipairs(CUI.SPECIALISTS) do
        if CUI.AddonActive(s[1]) then
            any = true
            O:Toggle("convivencia", string.format(L.CUI_COEX_FORCE, L["CUI_Y_" .. s[3].t[1]], s[2]), {
                get = function() return CUI:IsForced(s[1]) end,
                set = function(v) CUI:SetForced(s[1], v) end,
            })
        end
    end
    if not any then O:Text("convivencia", L.CUI_COEX_NONE) end

    -- Pestañas de la interfaz Forever
    for _, g in ipairs(GROUPS) do
        O:Page({ key = g.key, title = L[g.title], icon = g.icon })
        for _, t in ipairs(g.tabs) do
            local pk = CUI.TAB_PAGE[t]
            O:Page({ key = pk, title = L["CUI_TAB_" .. t], icon = g.icon, parent = g.key })
            ForeverTab(O, pk, t)
        end
    end

    -- Piezas propias
    O:Page({ key = "piezas", title = L.CUI_PAGE_PIECES, icon = "INV_Misc_Bag_EnchantedMageweave" })
    O:Text("piezas", L.CUI_PIECES_HELP)
    O:Toggle("piezas", L.CUI_PIECES_ON, {
        get = function() local P = addon.Piezas; return P and P.db and P.db.enabled ~= false end,
        set = function(v) CUI:SetPiecesEnabled(v) end,
    })
    PiecePage(O, "chat", "INV_Letter_15")
    PiecePage(O, "buttonbag", "INV_Misc_Bag_EnchantedMageweave")
    PiecePage(O, "cdm", "INV_Misc_PocketWatch_01")
    PiecePage(O, "swing", "Ability_Warrior_Cleave")
    CounterPage(O)
    PiecePage(O, "qol", "INV_Misc_EngGizmos_30")
    PiecePage(O, "tooltip", "INV_Misc_Note_01")

    -- Añadidos
    O:Page({ key = "anadidos", title = L.CUI_PAGE_EXTRAS, icon = "Achievement_General" })
    O:Text("anadidos", L.CUI_EXTRAS_HELP)
    ExtraToggle(O, "anadidos", L.CUI_X_finder,
        function(p) return not (type(p.cenFinder) == "table" and p.cenFinder.enabled == false) end,
        function(p, v)
            if type(p.cenFinder) ~= "table" then p.cenFinder = { enabled = true, picked = {} } end
            p.cenFinder.enabled = v and true or false
        end)
    ExtraToggle(O, "anadidos", L.CUI_X_queue, function(p) return p.cenQueueTimer ~= false end,
        function(p, v) p.cenQueueTimer = v and true or false end, L.CUI_X_queue_HELP)
    ExtraToggle(O, "anadidos", L.CUI_X_achievements, function(p) return p.cenAchievements ~= false end,
        function(p, v) p.cenAchievements = v and true or false end)
    ExtraToggle(O, "anadidos", L.CUI_X_questlog, function(p) return p.cenQuestLog ~= false end,
        function(p, v) p.cenQuestLog = v and true or false end)
    ExtraToggle(O, "anadidos", L.CUI_X_skins, function(p) return p.cenSkins ~= false end,
        function(p, v) p.cenSkins = v and true or false end)
    ExtraToggle(O, "anadidos", L.CUI_X_social, function(p) return p.cenSocial ~= false end,
        function(p, v) p.cenSocial = v and true or false end)
    for _, e in ipairs({ { "inspect", "cenInspect" }, { "trade", "cenTrade" }, { "mail", "cenMail" }, { "menu", "cenUnitMenu" } }) do
        ExtraToggle(O, "anadidos", L["CUI_X_" .. e[1]], function(p) return p[e[2]] ~= false end,
            function(p, v) p[e[2]] = v and true or false end)
    end
    O:Slider("anadidos", L.CUI_X_socialScale, {
        get = function() local p = addon.db and addon.db.profile; return (p and p.cenSocialScale) or 1.2 end,
        set = function(v)
            local p = addon.db and addon.db.profile
            if p then p.cenSocialScale = v end
            local f = _G.FriendsFrame
            if f and not InCombatLockdown() and p and p.cenSkins ~= false then f:SetScale(v) end
        end,
    }, 0.8, 1.6, 0.05)
end

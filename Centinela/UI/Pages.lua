--[[
    Centinela Suite 6 - Páginas propias del centro de control
      Inicio (tablero con el estado de cada pieza), Perfiles y Ajustes.
]]
local C = Centinela
local K = C.Kit
-- (6.7.0) letra del centro de control: C.db.global.letra = { font, letra }
local LT = select(2, ...).Letra
LT:Init(function()
    local g = C.db and C.db.global
    if not g then return nil end
    g.letra = g.letra or {}
    return g.letra
end)
do      -- registro común: aquí la letra vale para el centro de control y para lo que sale en combate
    local G = _G.WargamesEstilo or {}; _G.WargamesEstilo = G; G.addons = G.addons or {}
    G.addons.Centinela = {
        claves = function() return { font = true, letra = true, barra = true, escala = true } end,
        leer = function()
            if not C.db then return end
            local e = C.db.global.estilo or {}
            return { font = e.font or "", letra = LT.DB().letra, barra = e.barra or "", escala = C.db.global.controlScale or 1 }
        end,
        poner = function(t)
            if not C.db then return end
            if t.font then LT:Set("font", t.font) end
            if t.letra then LT:Set("letra", t.letra) end
            if t.escala then C.db.global.controlScale = t.escala; if C.Control and C.Control.frame then C.Control:ApplyScale() end end
            if (t.font or t.barra) and C.PonerEstilo then C:PonerEstilo(t) end
        end,
    }
end
LT:Add(function() return C.Control and C.Control.frame end)
LT:Add(function() return C.Errors and C.Errors.frame end)          -- la nota de errores (/cen errores)
LT:Add(function() return C.Installer and C.Installer.frame end)
local L = C.L
local COL = K.COLORS
local P = C.Profiles

local CONTENT_W = 620

-------------------------------------------------------------------------------
-- Inicio
-------------------------------------------------------------------------------
local STATE_COLOR = {
    loaded = COL.good, enabled = { 1, 0.82, 0 }, disabled = { 0.95, 0.55, 0.2 }, missing = COL.muted,
}

local function AddonCard(parent, entry)
    local card = K:Card(parent, "")
    card:SetWidth(302); card:SetHeight(118)
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(34); icon:SetHeight(34)
    icon:SetPoint("TOPRIGHT", -10, -10)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    card.title:SetPoint("RIGHT", icon, "LEFT", -6, 0)
    local desc = K:Text(card.body, 11, COL.muted)
    desc:SetPoint("TOPLEFT", 0, 0); desc:SetPoint("RIGHT", card.body, "RIGHT", -40, 0)
    desc:SetJustifyV("TOP")
    desc:SetHeight(30)
    local state = K:Text(card.body, 11)
    state:SetPoint("BOTTOMLEFT", 0, 6)
    local btn = K:Button(card.body, "", 110, 24, "red")
    btn:SetPoint("BOTTOMRIGHT", 0, 0)
    function card:Refresh()
        local def = C:AddonForCatalog(entry)
        local st = entry.addon and C:AddonState(entry.addon) or "loaded"
        if def and st ~= "loaded" then st = "loaded" end
        self:SetTitle((def and def.title) or entry.title)
        icon:SetTexture(C.IconPath((def and def.icon) or entry.icon))
        desc:SetText((def and def.desc) or L[entry.desc or ""] or "")
        local col = STATE_COLOR[st] or COL.muted
        local ver = def and def.version and ("  |cff8a7a5av" .. def.version .. "|r") or ""
        state:SetText(L["STATE_" .. st] .. ver)
        state:SetTextColor(col[1], col[2], col[3])
        self:SetAccent(col)
        btn:Show()
        if st == "loaded" and def and def.pages then
            btn:SetText(L.HOME_SETTINGS); btn:SetStyle("red")
            btn:SetScript("OnClick", function() C:Open(def.key) end)
        elseif st == "disabled" then
            btn:SetText(L.HOME_ENABLE); btn:SetStyle("dark")
            btn:SetScript("OnClick", function()
                EnableAddOn(entry.addon)
                C:AskReload(string.format(L.HOME_ENABLED_RELOAD, entry.title))
                self:Refresh()
            end)
        elseif st == "enabled" then
            btn:SetText(L.CC_RELOAD); btn:SetStyle("dark")
            btn:SetScript("OnClick", function() C:Reload() end)
        else
            btn:Hide()
        end
    end
    return card
end

local function HomePage(parent)
    local y = 0
    -- portada
    local hero = CreateFrame("Frame", nil, parent)
    hero:SetWidth(CONTENT_W); hero:SetHeight(150)
    hero:SetPoint("TOPLEFT", 0, y)
    K:Backdrop(hero, { 0, 0, 0, 1 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.5 })
    local art = hero:CreateTexture(nil, "ARTWORK")
    art:SetTexture(C.MEDIA .. "hero")
    art:SetPoint("TOPLEFT", 1, -1); art:SetPoint("BOTTOMRIGHT", -1, 1)
    -- recorte para mantener la proporción (1024x256 -> 618x148)
    local frac = (148 / 618) / (256 / 1024)
    art:SetTexCoord(0, 1, math.max(0, 1 - frac), 1)
    local logo = hero:CreateTexture(nil, "OVERLAY")
    logo:SetTexture(C.LOGO)
    logo:SetWidth(84); logo:SetHeight(84)
    logo:SetPoint("LEFT", 22, 0)
    local t1 = K:Text(hero, 24, COL.gold, "OUTLINE")
    t1:SetPoint("TOPLEFT", logo, "TOPRIGHT", 16, -10)
    t1:SetText("Centinela Suite")
    local t2 = K:Text(hero, 12, COL.text)
    t2:SetPoint("TOPLEFT", t1, "BOTTOMLEFT", 0, -6)
    t2:SetText(string.format(L.HOME_VERSION, C.VERSION))
    local t3 = K:Text(hero, 11, COL.muted)
    t3:SetPoint("TOPLEFT", t2, "BOTTOMLEFT", 0, -6)
    t3:SetText(C.AUTHOR)
    y = y - 162

    -- accesos rápidos
    local quick = {
        { L.CC_EDITMODE, function() C.EditMode:Toggle(true) end },
        { L.HOME_PROFILES, function() C:Open("suite", "perfiles") end },
        { L.HOME_INSTALLER, function() C.Installer:Show() end },
        { C.Tr("Ayuda", "Help"), function() C:Open("suite", "ayuda") end },
    }
    local x = 0
    for _, q in ipairs(quick) do
        local b = K:Button(parent, q[1], 148, 26, "dark")
        b:SetPoint("TOPLEFT", x, y)
        b:SetScript("OnClick", q[2])
        x = x + 157
    end
    y = y - 40

    local head = K:Text(parent, 14, COL.gold)
    head:SetPoint("TOPLEFT", 0, y)
    head:SetText(L.HOME_PIECES)
    local d = K:Divider(parent)
    d:SetPoint("TOPLEFT", 0, y - 20); d:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 30

    -- tarjetas: catálogo + addons registrados que no estén en él
    local entries = {}
    for _, e in ipairs(C.CATALOG) do if e.key ~= "suite" then entries[#entries + 1] = e end end
    for _, def in ipairs(C.addonList) do
        local known = def.key == "suite"
        for _, e in ipairs(C.CATALOG) do if e.key == def.key or (def.addon and e.addon == def.addon) then known = true end end
        if not known then entries[#entries + 1] = { key = def.key, addon = def.addon, title = def.title, icon = def.icon } end
    end
    local cards = {}
    for i, e in ipairs(entries) do
        local card = AddonCard(parent, e)
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        card:SetPoint("TOPLEFT", col * 316, y - row * 128)
        cards[#cards + 1] = card
    end
    y = y - math.ceil(#entries / 2) * 128
    parent.Refresh = function()
        for _, c in ipairs(cards) do c:Refresh() end
    end
    parent.Refresh()
    return -y + 4
end

-------------------------------------------------------------------------------
-- Perfiles
-------------------------------------------------------------------------------
local function ProfileOptions(exclude)
    local out = {}
    for _, n in ipairs(P:List()) do
        if n ~= exclude then out[#out + 1] = { value = n, text = n } end
    end
    return out
end

local function ProfilesPage(parent)
    local y = 0
    local intro = K:Text(parent, 12, COL.muted)
    intro:SetWidth(CONTENT_W)
    intro:SetPoint("TOPLEFT", 0, y)
    intro:SetText(L.PROF_INTRO)
    y = y - math.ceil(intro:GetStringHeight()) - 12

    -- perfil activo
    local cur = K:Dropdown(parent, L.PROF_ACTIVE, function() return ProfileOptions() end,
        function() return P:Current() end,
        function(v) P:Set(v) end)
    cur:SetWidth(300)
    cur:SetPoint("TOPLEFT", 0, y)
    local users = K:Text(parent, 11, COL.muted)
    users:SetPoint("TOPLEFT", cur, "TOPRIGHT", 16, -22)
    users:SetWidth(CONTENT_W - 320)
    y = y - 56

    local own = K:Button(parent, L.PROF_OWN, 220, 26, "dark")
    own:SetPoint("TOPLEFT", 0, y)
    own:SetScript("OnClick", function()
        P:Set(C.CHARKEY)
    end)
    local shared = K:Button(parent, string.format(L.PROF_SHARED, C.DEFAULT_PROFILE), 220, 26, "dark")
    shared:SetPoint("LEFT", own, "RIGHT", 8, 0)
    shared:SetScript("OnClick", function() P:Set(C.DEFAULT_PROFILE) end)
    local reset = K:Button(parent, L.PROF_RESET, 150, 26, "dark")
    reset:SetPoint("LEFT", shared, "RIGHT", 8, 0)
    reset:SetScript("OnClick", function()
        C:Confirm(string.format(L.PROF_RESET_ASK, P:Current()), function() P:Reset(); C:Print(L.PROF_DONE) end)
    end)
    y = y - 40

    -- nuevo
    local sec1 = K:Text(parent, 14, COL.gold); sec1:SetPoint("TOPLEFT", 0, y); sec1:SetText(L.PROF_NEW)
    local d1 = K:Divider(parent); d1:SetPoint("TOPLEFT", 0, y - 20); d1:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 30
    local newName = K:EditBox(parent, 300, 26)
    newName:SetPoint("TOPLEFT", 0, y)
    local create = K:Button(parent, L.PROF_CREATE, 120, 26, "red")
    create:SetPoint("LEFT", newName, "RIGHT", 8, 0)
    create:SetScript("OnClick", function()
        local n = strtrim(newName:GetText() or "")
        if n == "" then C:Print(L.PROF_NEED_NAME) return end
        if P:Exists(n) then C:Print(L.PROF_EXISTS) return end
        P:Set(n)
        newName:SetText(""); newName:ClearFocus()
        C:Print(string.format(L.PROF_CREATED, n))
    end)
    y = y - 40

    -- copiar y borrar
    local sec2 = K:Text(parent, 14, COL.gold); sec2:SetPoint("TOPLEFT", 0, y); sec2:SetText(L.PROF_MANAGE)
    local d2 = K:Divider(parent); d2:SetPoint("TOPLEFT", 0, y - 20); d2:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 30
    local pick
    local picker = K:Dropdown(parent, L.PROF_OTHER, function() return ProfileOptions(P:Current()) end,
        function() return pick end, function(v) pick = v end)
    picker:SetWidth(300)
    picker:SetPoint("TOPLEFT", 0, y)
    local copy = K:Button(parent, L.PROF_COPY, 150, 26, "dark")
    copy:SetPoint("TOPLEFT", picker, "TOPRIGHT", 8, -17)
    copy:SetScript("OnClick", function()
        if not pick then return end
        C:Confirm(string.format(L.PROF_COPY_ASK, pick, P:Current()), function() P:CopyFrom(pick); C:Print(L.PROF_DONE) end)
    end)
    local del = K:Button(parent, L.PROF_DELETE, 110, 26, "dark")
    del:SetPoint("LEFT", copy, "RIGHT", 8, 0)
    del:SetScript("OnClick", function()
        if not pick then return end
        local n = pick
        C:Confirm(string.format(L.PROF_DELETE_ASK, n), function()
            P:Delete(n); pick = nil; picker:Refresh(); C:Print(L.PROF_DONE)
        end)
    end)
    y = y - 56

    -- exportar / importar
    local sec3 = K:Text(parent, 14, COL.gold); sec3:SetPoint("TOPLEFT", 0, y); sec3:SetText(L.PROF_SHARE)
    local d3 = K:Divider(parent); d3:SetPoint("TOPLEFT", 0, y - 20); d3:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y - 20)
    y = y - 28
    local hint = K:Text(parent, 11, COL.muted)
    hint:SetWidth(CONTENT_W); hint:SetPoint("TOPLEFT", 0, y)
    hint:SetText(L.PROF_SHARE_HINT)
    y = y - math.ceil(hint:GetStringHeight()) - 8
    local area = K:TextArea(parent)
    area:SetWidth(CONTENT_W); area:SetHeight(110)
    area:SetPoint("TOPLEFT", 0, y)
    y = y - 118
    local export = K:Button(parent, L.PROF_EXPORT, 130, 26, "dark")
    export:SetPoint("TOPLEFT", 0, y)
    export:SetScript("OnClick", function()
        area:SetText(P:Export())
        area.edit:SetFocus()
        area.edit:HighlightText()
    end)
    local impName = K:EditBox(parent, 200, 26)
    impName:SetPoint("LEFT", export, "RIGHT", 16, 0)
    local impHint = K:Text(impName, 11, COL.muted)
    impHint:SetPoint("LEFT", 8, 0)
    impHint:SetText(L.PROF_IMPORT_NAME)
    impName:SetScript("OnTextChanged", function(self) if (self:GetText() or "") == "" then impHint:Show() else impHint:Hide() end end)
    local import = K:Button(parent, L.PROF_IMPORT, 130, 26, "red")
    import:SetPoint("LEFT", impName, "RIGHT", 8, 0)
    import:SetScript("OnClick", function()
        local name, err = P:Import(area:GetText(), strtrim(impName:GetText() or "") ~= "" and impName:GetText() or nil)
        if not name then C:Print("|cffff5555" .. tostring(err) .. "|r") return end
        C:Print(string.format(L.PROF_IMPORTED_OK, name))
        if name ~= P:Current() then
            C:Confirm(string.format(L.PROF_USE_ASK, name), function() P:Set(name) end)
        end
        area:SetText(""); impName:SetText("")
    end)
    y = y - 36

    parent.Refresh = function()
        cur:Refresh(); picker:Refresh()
        local u = P:Users(P:Current())
        users:SetText(#u > 0 and (L.PROF_USED_BY .. " " .. table.concat(u, ", ")) or "")
    end
    parent.Refresh()
    return -y + 4
end

-------------------------------------------------------------------------------
-- Registro de la propia Suite
-------------------------------------------------------------------------------
C:RegisterAddon{
    key = "suite", title = "Centinela Suite", icon = C.LOGO, order = 0, addon = "Centinela", version = C.VERSION,
    desc = L.CAT_DESC_SUITE,
    onChange = function(path)
        if path == "suite.scale" then C:ApplyHolders() end
    end,
    pages = function(O)
        O:Page{ key = "inicio", title = L.PAGE_HOME, icon = C.LOGO }
        O:Custom("inicio", HomePage)

        O:Page{ key = "perfiles", title = L.PAGE_PROFILES, icon = "INV_Misc_Note_05" }
        O:Custom("perfiles", ProfilesPage)

        O:Page{ key = "ayuda", title = C.Tr("Ayuda", "Help"), icon = "INV_Misc_QuestionMark" }
        O:Custom("ayuda", function(parent)
            local f = CreateFrame("Frame", nil, parent); f:SetPoint("TOPLEFT", 0, 0); f:SetWidth(610); f:SetHeight(10)
            return C.Ayuda and C.Ayuda:Pintar(f, 610) + 4 or 10
        end)
        O:Page{ key = "ajustes", title = L.PAGE_SETTINGS, icon = "Trade_Engineering" }
        O:Section("ajustes", L.SET_GENERAL)
        O:Slider("ajustes", L.SET_SCALE, "suite.scale", 0.5, 2, 0.05)
        O:Slider("ajustes", L.SET_CONTROL_SCALE, {
            get = function() return C.db.global.controlScale end,
            set = function(v) C.db.global.controlScale = v; C.Control:ApplyScale() end,
        }, 0.7, 1.3, 0.05)
        -- (6.7.0) fuente y tamaño de letra del centro de control (Kit/Letra.lua)
        local fonts = {}
        for _, f in ipairs(LT.FontList()) do fonts[#fonts + 1] = { value = f[1], text = f[2] } end
        O:Select("ajustes", "Fuente (centro de control, errores e instalador)", {
            get = function() return LT.DB().font end, set = function(v) LT:Set("font", v) end }, fonts)
        O:Slider("ajustes", "Tamaño de letra (centro de control, errores e instalador)", {
            get = function() return LT.DB().letra end, set = function(v) LT:Set("letra", v) end }, 0.8, 1.6, 0.05)
        if C.PonerEstilo then
            local function E(k) return { get = function() return (C.db.global.estilo or {})[k] or "" end, set = function(v) C:PonerEstilo({ [k] = v }) end } end
            local barras = {}
            for _, f in ipairs(LT.BarList and LT.BarList() or { { "", "La del addon" } }) do barras[#barras + 1] = { value = f[1], text = f[2] } end
            O:Select("ajustes", "Fuente en combate (avisos, barras, banda e interfaz)", E("font"), fonts)
            O:Select("ajustes", "Barras en combate", E("barra"), barras)
        end
        O:Section("ajustes", L.SET_MINIMAP)
        O:Toggle("ajustes", L.SET_MINIMAP_SHOW, {
            get = function() return C.db.global.minimap.show end,
            set = function(v) C.db.global.minimap.show = v; C.Minimap:Update() end,
        }, L.SET_MINIMAP_HELP)
        O:Section("ajustes", L.SET_ERRORS)
        O:Toggle("ajustes", L.SET_ERRORS_ON, {
            get = function() return C.db.global.errors.enabled end,
            set = function(v) C.db.global.errors.enabled = v end,
        }, L.SET_ERRORS_HELP)
        O:Button("ajustes", L.HOME_ERRORS, function() C.Errors:Toggle() end)
        O:Section("ajustes", L.SET_OTHER)
        O:Button("ajustes", L.HOME_INSTALLER, function() C.Installer:Show() end)
        O:Button("ajustes", L.CC_EDITMODE, function() C.EditMode:Toggle(true) end)
        O:Button("ajustes", L.SET_RESET_POS, function()
            C:Confirm(L.EDIT_RESET_ASK, function()
                wipe(C.db.profile.positions)
                C.EditMode:ApplyAll()
            end)
        end)
    end,
}

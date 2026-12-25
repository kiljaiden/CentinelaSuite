--[[
    Centinela UI - Piezas con el diseño DragonflightUI para ventanas propias
      R.Chrome(f, opts)  marco de metal, piedra, retrato y cierre rojo    R.Inset(f, l, t, r, b)  hueco de mármol
      R.Tabs(f, names, fn)  pestañas de abajo                              R.Escape(f)  se cierra con Esc y solo con Esc
      R.Icon(parent, size)  casilla de objeto con borde de calidad         R.Movable(f, key)  arrastrar y recordar
      R.Card(f, esquina, l, t, r, b)  tarjeta marrón de filo dorado        R.Ring(f, retrato)  aro dorado de un retrato
    Lo usan Inspeccion.lua, Comercio.lua y modules/mail.lua.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI
local DIR = addon._dir
local TAB = DIR .. "UI\\uiframetabs"

local R = {}
addon.CenRetail = R

local COLORS = {
    [1] = { 0.659, 0.659, 0.659 }, [2] = { 0.082, 0.702, 0 }, [3] = { 0, 0.569, 0.949 }, [4] = { 0.784, 0.271, 0.98 },
    [5] = { 1, 0.502, 0 }, [6] = { 0.902, 0.8, 0.502 }, [7] = { 0, 0.8, 1 },
}

local function Slices(f, name)
    local NS = _G.Centinela_UI_NineSlice
    local layout = NS and NS.GetLayout and NS.GetLayout(name)
    if layout then NS.ApplyLayout(f, layout) end
end

local function Tiled(f, layer, file)
    local t = f:CreateTexture(nil, layer)
    t:SetTexture(DIR .. "UI\\" .. file, "REPEAT", "REPEAT")
    t:SetHorizTile(true); t:SetVertTile(true)
    return t
end

-- opts: width, height, title, plain (sin retrato), noClose
function R.Chrome(f, opts)
    if opts.width then f:SetWidth(opts.width); f:SetHeight(opts.height) end
    local rock = Tiled(f, "BACKGROUND", "ui-background-rock")
    rock:SetPoint("TOPLEFT", 2, -21); rock:SetPoint("BOTTOMRIGHT", -2, 2)
    local streaks = f:CreateTexture(nil, "BORDER")
    streaks:SetAtlasTexture("_UI-Frame-TopTileStreaks")
    streaks:SetHorizTile(true)
    streaks:SetPoint("TOPLEFT", 6, -21); streaks:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -2, -64)
    if not opts.plain then
        f.Portrait = f:CreateTexture(nil, "ARTWORK")
        f.Portrait:SetWidth(58); f.Portrait:SetHeight(58)
        f.Portrait:SetPoint("TOPLEFT", -3, 7)
    end
    Slices(f, opts.plain and "NoPortraitFrameTemplate" or "PortraitFrameTemplate")
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", opts.plain and 8 or 58, -1); bar:SetPoint("TOPRIGHT", -24, -1)
    bar:SetHeight(20)
    f.TitleBar = bar
    f.Title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.Title:SetPoint("CENTER", 0, -1)
    f.Title:SetText(opts.title or "")
    if not opts.noClose then
        f.Close = FUI.CreateCloseButton(f, { size = 24, onClick = function() f:Hide() end })
        f.Close:SetPoint("TOPRIGHT", 1, 0)
        f.Close:SetFrameLevel(f:GetFrameLevel() + 22)
    end
    return f
end

function R.Inset(f, l, t, r, b, level)
    local i = CreateFrame("Frame", nil, f)
    i:SetPoint("TOPLEFT", f, "TOPLEFT", l, t); i:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", r, b)
    i:SetFrameLevel(level or (f:GetFrameLevel() + 1))
    local m = Tiled(i, "BACKGROUND", "ui-background-marble")
    m:SetAllPoints()
    Slices(i, "InsetFrameTemplate")
    return i
end

-- Tarjeta de filo dorado dibujada sobre f. Devuelve card:Tint(r, g, b), card:Show(), card:Hide()
local CARD = { { 12, 38, 14, 40 }, { 38, 620, 14, 40 }, { 628, 654, 301, 327 }, { 12, 38, 40, 252 }, { 38, 620, 40, 252 },
               { 628, 654, 327, 540 }, { 12, 38, 252, 278 }, { 38, 620, 252, 278 }, { 628, 654, 540, 566 } }
function R.Card(f, corner, l, t, r, b)
    corner = corner or 10
    local p = {}
    for i, q in ipairs(CARD) do
        local x = f:CreateTexture(nil, "BACKGROUND")
        x._cenOwn, x._duiOwned = true, true
        x:SetTexture(DIR .. "Professions\\Banners")
        x:SetTexCoord(q[1] / 1024, q[2] / 1024, q[3] / 1024, q[4] / 1024)
        x:SetWidth(corner); x:SetHeight(corner)
        p[i] = x
    end
    p[1]:SetPoint("TOPLEFT", f, "TOPLEFT", l or 0, t or 0); p[3]:SetPoint("TOPRIGHT", f, "TOPRIGHT", r or 0, t or 0)
    p[7]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", l or 0, b or 0); p[9]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", r or 0, b or 0)
    local function Between(x, a, pa, z, pz) x:SetPoint("TOPLEFT", p[a], pa); x:SetPoint("BOTTOMRIGHT", p[z], pz) end
    Between(p[2], 1, "TOPRIGHT", 3, "BOTTOMLEFT"); Between(p[8], 7, "TOPRIGHT", 9, "BOTTOMLEFT")
    Between(p[4], 1, "BOTTOMLEFT", 7, "TOPRIGHT"); Between(p[6], 3, "BOTTOMLEFT", 9, "TOPRIGHT")
    Between(p[5], 1, "BOTTOMRIGHT", 9, "TOPLEFT")
    local card = {}
    function card:Tint(cr, cg, cb) for _, x in ipairs(p) do x:SetVertexColor(cr, cg, cb) end end
    function card:Show() for _, x in ipairs(p) do x:Show() end end
    function card:Hide() for _, x in ipairs(p) do x:Hide() end end
    return card
end

-- Aro dorado centrado en un retrato redondo
function R.Ring(f, portrait)
    local t = f:CreateTexture(nil, "OVERLAY")
    t._cenOwn = true
    t:SetTexture(DIR .. "Professions\\ProfessionsUI")
    t:SetTexCoord(424 / 1024, 552 / 1024, 4 / 512, 132 / 512)
    local size = portrait:GetWidth() * 1.33
    t:SetWidth(size); t:SetHeight(size)
    t:SetPoint("CENTER", portrait, "CENTER")
    return t
end

-- Arrastrar por la barra del título; key = dónde se guarda el sitio en el perfil
function R.Movable(f, key, x, y)
    f:SetMovable(true); f:SetClampedToScreen(true)
    local function Save()
        if not f._moving then return end
        f._moving = nil
        f:StopMovingOrSizing(); f:SetUserPlaced(false)
        local p = addon.db and addon.db.profile
        if p and f:GetLeft() then p[key] = { f:GetLeft(), f:GetTop() } end
    end
    f.TitleBar:EnableMouse(true)
    f.TitleBar:RegisterForDrag("LeftButton")
    f.TitleBar:SetScript("OnDragStart", function() f._moving = true; f:StartMoving() end)
    f.TitleBar:SetScript("OnDragStop", Save)
    f:HookScript("OnHide", Save)
    function f:Place()
        local pos = addon.db and addon.db.profile and addon.db.profile[key]
        self:ClearAllPoints()
        if type(pos) == "table" and pos[1] and pos[2] then
            self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
        else
            self:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
        end
    end
end

-- UISpecialFrames no es solo la tecla Esc: cualquier «cerrar todas las ventanas» la recorre. Se apunta un testigo
-- vacío, y la ventana solo se cierra si de verdad se ha pulsado Esc.
local escape = 0
hooksecurefunc("ToggleGameMenu", function() escape = GetTime() end)
local count = 0
function R.Escape(f)
    count = count + 1
    local name = "CentinelaEsc" .. count
    local w = CreateFrame("Frame", name, UIParent)
    w:Hide()
    tinsert(UISpecialFrames, name)
    f:HookScript("OnShow", function() w:Show() end)
    f:HookScript("OnHide", function(self) if not self:IsShown() then w:Hide() end end)
    w:SetScript("OnHide", function(self)
        if self:IsShown() or not f:IsShown() then return end
        local t = GetTime()
        addon:After(0, function()
            if not f:IsShown() then return end
            if escape >= t then f:Hide() else self:Show() end
        end)
    end)
end

-- Pestañas de abajo (arte de Retail); fn(n) al elegir. f:SelectTab(n)
function R.Tabs(f, names, fn)
    local tabs, prev = {}, nil
    local function Piece(tab, layer, l, r, t, b, w, h)
        local x = tab:CreateTexture(nil, layer)
        x:SetTexture(TAB); x:SetTexCoord(l, r, t, b); x:SetHeight(h)
        if w then x:SetWidth(w) else x:SetHorizTile(true) end
        return x
    end
    local function Row(tab, layer, on, h)
        local a, m, z
        if on then
            a = Piece(tab, layer, 0.015625, 0.5625, 0.496094, 0.660156, 35, 42)
            z = Piece(tab, layer, 0.015625, 0.59375, 0.324219, 0.488281, 37, 42)
            m = Piece(tab, layer, 0, 0.015625, 0.00390625, 0.16796875, nil, 42)
        else
            a = Piece(tab, layer, 0.015625, 0.5625, 0.816406, h and 0.933594 or 0.957031, 35, h or 36)
            z = Piece(tab, layer, 0.015625, 0.59375, 0.667969, h and 0.785156 or 0.808594, 37, h or 36)
            m = Piece(tab, layer, 0, 0.015625, 0.175781, h and 0.292969 or 0.316406, nil, h or 36)
        end
        a:SetPoint("TOPLEFT", on and -1 or -3, 0); z:SetPoint("TOPRIGHT", on and 8 or 7, 0)
        m:SetPoint("TOPLEFT", a, "TOPRIGHT"); m:SetPoint("TOPRIGHT", z, "TOPLEFT")
        return { a, m, z }
    end
    for i, name in ipairs(names) do
        local tab = CreateFrame("Button", nil, f)
        tab:SetHeight(32)
        tab.off, tab.on = Row(tab, "BACKGROUND"), Row(tab, "BACKGROUND", true)
        for _, x in ipairs(Row(tab, "HIGHLIGHT", false, 30)) do x:SetBlendMode("ADD"); x:SetAlpha(0.4) end
        tab.text = tab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        tab.text:SetText(name)
        tab:SetWidth(math.max(72, math.floor(tab.text:GetStringWidth() + 20.5)))
        if prev then tab:SetPoint("TOPLEFT", prev, "TOPRIGHT", 3, 0) else tab:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 14, 2) end
        tab:SetScript("OnClick", function() PlaySound("igCharacterInfoTab"); f:SelectTab(i) end)
        tabs[i], prev = tab, tab
    end
    function f:SelectTab(n)
        self.tab = n
        for i, tab in ipairs(tabs) do
            local on = i == n
            for _, x in ipairs(tab.on) do if on then x:Show() else x:Hide() end end
            for _, x in ipairs(tab.off) do if on then x:Hide() else x:Show() end end
            tab.text:SetPoint("CENTER", 0, on and -3 or 2)
            tab.text:SetFontObject(on and GameFontHighlightSmall or GameFontNormalSmall)
            tab:SetFrameLevel(self:GetFrameLevel() + (on and 4 or 1))
        end
        fn(n)
    end
end

-- Casilla de objeto: b:SetItem(link, textura, calidad, textura vacía)
function R.Icon(parent, size)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(size); b:SetHeight(size)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetTexture(DIR .. "Mail\\whiteiconframe")
    b.border:SetAllPoints()
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square"); hl:SetBlendMode("ADD"); hl:SetAllPoints()
    function b:SetItem(link, texture, quality, empty)
        self.link = link
        self.icon:SetTexture(texture or empty)
        local c = link and COLORS[quality or 1]
        if c then self.border:SetVertexColor(c[1], c[2], c[3]); self.border:Show() else self.border:Hide() end
    end
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.link then GameTooltip:SetHyperlink(self.link) else GameTooltip:SetText(self.tip or EMPTY or "") end
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self) if self.link then HandleModifiedItemClick(self.link) end end)
    return b
end

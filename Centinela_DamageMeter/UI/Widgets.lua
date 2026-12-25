--[[
    Centinela Damage Meter - aspecto y piezas de interfaz propias.
    Con la Suite cargada se usan los colores y la fuente del Kit Forever; sin ella, un oscuro propio.
    Menú emergente propio (sin UIDropDownMenu: no ensucia los menús de Blizzard) y controles para las opciones.
]]
local _, NS = ...
local M = NS.M

local WHITE = "Interface\\Buttons\\WHITE8X8"
M.WHITE = WHITE

-------------------------------------------------------------------------------
-- Tema
-------------------------------------------------------------------------------
local FOREVER = { bg = { 0.06, 0.05, 0.04 }, title = { 0.12, 0.09, 0.06 }, accent = { 0.78, 0.64, 0.35 },
                  text = { 0.95, 0.9, 0.8 }, button = { 0.55, 0.08, 0.06 }, border = { 0.30, 0.24, 0.14 } }
local DARK = { bg = { 0.04, 0.04, 0.05 }, title = { 0.10, 0.10, 0.12 }, accent = { 0.35, 0.65, 1 },
               text = { 0.92, 0.92, 0.92 }, button = { 0.18, 0.18, 0.22 }, border = { 0.16, 0.16, 0.2 } }

function M:Theme() return M:Kit() and FOREVER or DARK end

-------------------------------------------------------------------------------
-- Fuentes y texturas (más las de LibSharedMedia si está)
-------------------------------------------------------------------------------
local FONTS = {
    { "Centinela", nil },
    { "Friz Quadrata", "Fonts\\FRIZQT__.TTF" },
    { "Arial Narrow", "Fonts\\ARIALN.TTF" },
    { "Skurri", "Fonts\\SKURRI.TTF" },
    { "Morpheus", "Fonts\\MORPHEUS.TTF" },
}
local TEXTURES = {
    { "Centinela", nil },
    { "Blizzard", "Interface\\TargetingFrame\\UI-StatusBar" },
    { "Plana", WHITE },
    { "Banda", "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
    { "Habilidades", "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
}

local function LSM() return LibStub and LibStub("LibSharedMedia-3.0", true) end

function M:FontPath(name)
    name = name or M.db.font
    for _, f in ipairs(FONTS) do
        if f[1] == name then
            if f[2] then return f[2] end
            local kit = M:Kit()
            return (kit and kit.FONT) or "Fonts\\ARIALN.TTF"
        end
    end
    local lsm = LSM()
    local p = lsm and lsm:Fetch("font", name, true)
    return p or "Fonts\\ARIALN.TTF"
end

function M:TexturePath(name)
    name = name or M.db.texture
    for _, t in ipairs(TEXTURES) do
        if t[1] == name then
            if t[2] then return t[2] end
            local kit = M:Kit()
            return (kit and kit.BAR) or "Interface\\TargetingFrame\\UI-StatusBar"
        end
    end
    local lsm = LSM()
    local p = lsm and lsm:Fetch("statusbar", name, true)
    return p or "Interface\\TargetingFrame\\UI-StatusBar"
end

local function MediaList(base, kind)
    local out, seen = {}, {}
    for _, f in ipairs(base) do out[#out + 1] = { value = f[1], text = f[1] }; seen[f[1]] = true end
    local lsm = LSM()
    if lsm then
        local list = lsm:List(kind)
        for _, n in ipairs(list or {}) do
            if not seen[n] then out[#out + 1] = { value = n, text = n } end
        end
    end
    return out
end
function M:FontList() return MediaList(FONTS, "font") end
function M:TextureList() return MediaList(TEXTURES, "statusbar") end

function M:StyleText(fs, size, outline)
    size, outline = size or M.db.fontSize, outline or M.db.fontOutline or ""
    -- primero una fuente segura: si la elegida no existe, el texto no se queda sin fuente
    fs:SetFont("Fonts\\ARIALN.TTF", size, outline)
    fs:SetFont(M:FontPath(), size, outline)
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
end

-- Marco con fondo y borde de 1 px
function M:Backdrop(f, alpha, border)
    local th = M:Theme()
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    f:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], alpha or 0.92)
    local b = border or th.border
    f:SetBackdropBorderColor(b[1], b[2], b[3], 1)
end

-------------------------------------------------------------------------------
-- Botón de icono pequeño (barra de título)
-------------------------------------------------------------------------------
function M:IconButton(parent, texture, tip, onClick, coords)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(14); b:SetHeight(14)
    local t = b:CreateTexture(nil, "ARTWORK")
    t:SetAllPoints()
    t:SetTexture(texture)
    if coords then t:SetTexCoord(coords[1], coords[2], coords[3], coords[4]) end
    t:SetVertexColor(0.85, 0.85, 0.85)
    b.tex = t
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(); hl:SetTexture(WHITE); hl:SetVertexColor(1, 1, 1, 0.2)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(tip, 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

-- Botón de texto
function M:TextButton(parent, text, w, h, onClick)
    local th = M:Theme()
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(w or 100); b:SetHeight(h or 20)
    M:Backdrop(b, 1)
    b:SetBackdropColor(th.button[1], th.button[2], th.button[3], 1)
    local fs = b:CreateFontString(nil, "OVERLAY")
    M:StyleText(fs, 11)
    fs:SetPoint("CENTER")
    fs:SetText(text)
    fs:SetTextColor(th.text[1], th.text[2], th.text[3])
    b.text = fs
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", 1, -1); hl:SetPoint("BOTTOMRIGHT", -1, 1)
    hl:SetTexture(WHITE); hl:SetVertexColor(1, 1, 1, 0.12)
    b:SetScript("OnClick", onClick)
    return b
end

-------------------------------------------------------------------------------
-- Menú emergente propio
-- items = { { text, func, checked, isTitle, disabled, sep, color } , ... }
-------------------------------------------------------------------------------
local menu, catcher
local ITEM_H = 16

local function MenuItem(i)
    local b = menu.items[i]
    if b then return b end
    b = CreateFrame("Button", nil, menu)
    b:SetHeight(ITEM_H)
    b.check = b:CreateTexture(nil, "ARTWORK")
    b.check:SetWidth(14); b.check:SetHeight(14)
    b.check:SetPoint("LEFT", 4, 0)
    b.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetPoint("LEFT", 20, 0)
    b.text:SetJustifyH("LEFT")
    b.sep = b:CreateTexture(nil, "ARTWORK")
    b.sep:SetHeight(1)
    b.sep:SetPoint("LEFT", 6, 0); b.sep:SetPoint("RIGHT", -6, 0)
    b.sep:SetTexture(WHITE)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints(); b.hl:SetTexture(WHITE); b.hl:SetVertexColor(1, 1, 1, 0.12)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function(self)
        local it = self.item
        if not it or it.isTitle or it.disabled or it.sep then return end
        if not it.keepOpen then M:CloseMenu() end
        if it.func then it.func() end
    end)
    menu.items[i] = b
    return b
end

function M:CloseMenu()
    if menu then menu:Hide() end
    if catcher then catcher:Hide() end
end

function M:OpenMenu(anchor, items)
    if not menu then
        catcher = CreateFrame("Button", nil, UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN_DIALOG")
        catcher:RegisterForClicks("AnyUp")
        catcher:SetScript("OnClick", function() M:CloseMenu() end)
        catcher:Hide()
        menu = CreateFrame("Frame", "CentinelaMeterMenu", UIParent)
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetFrameLevel(catcher:GetFrameLevel() + 10)
        menu:SetClampedToScreen(true)
        menu:EnableMouse(true)
        menu.items = {}
        menu:Hide()
        tinsert(UISpecialFrames, "CentinelaMeterMenu")
        menu:SetScript("OnHide", function() if catcher then catcher:Hide() end end)
    end
    local th = M:Theme()
    M:Backdrop(menu, 0.97, th.accent)
    local width = 80
    for i, it in ipairs(items) do
        local b = MenuItem(i)
        b.item = it
        M:StyleText(b.text, 11)
        b.text:SetText(it.text or "")
        if it.isTitle then
            b.text:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
        elseif it.disabled then
            b.text:SetTextColor(0.5, 0.5, 0.5)
        elseif it.color then
            b.text:SetTextColor(it.color[1], it.color[2], it.color[3])
        else
            b.text:SetTextColor(th.text[1], th.text[2], th.text[3])
        end
        if it.checked then b.check:Show() else b.check:Hide() end
        if it.sep then
            b.sep:Show(); b.sep:SetVertexColor(th.border[1] * 2, th.border[2] * 2, th.border[3] * 2, 0.8)
            b.text:SetText("")
            b:SetHeight(7)
        else
            b.sep:Hide()
            b:SetHeight(ITEM_H)
        end
        if it.isTitle or it.sep or it.disabled then b.hl:SetAlpha(0) else b.hl:SetAlpha(1) end
        width = math.max(width, b.text:GetStringWidth() + 32)
        b:Show()
    end
    for i = #items + 1, #menu.items do menu.items[i]:Hide(); menu.items[i].item = nil end
    local y = -4
    for i = 1, #items do
        local b = menu.items[i]
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", menu, "TOPLEFT", 2, y)
        b:SetWidth(width)
        y = y - b:GetHeight()
    end
    menu:SetWidth(width + 4)
    menu:SetHeight(-y + 4)
    menu:ClearAllPoints()
    if anchor == "cursor" or not anchor then
        local x, cy = GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s, cy / s)
    else
        menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    end
    catcher:Show()
    menu:Show()
end

-------------------------------------------------------------------------------
-- Controles propios para las opciones (cuando no hay Kit)
-------------------------------------------------------------------------------
local W = {}
M.Widgets = W

function W.Check(parent, text, get, set)
    local th = M:Theme()
    local c = CreateFrame("CheckButton", nil, parent)
    c:SetWidth(22); c:SetHeight(22)
    c:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
    c:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
    c:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
    c:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    local fs = c:CreateFontString(nil, "OVERLAY")
    M:StyleText(fs, 12)
    fs:SetPoint("LEFT", c, "RIGHT", 2, 0)
    fs:SetTextColor(th.text[1], th.text[2], th.text[3])
    fs:SetText(text)
    c.label = fs
    c:SetScript("OnShow", function(self) self:SetChecked(get() and true or false) end)
    c:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
    c:SetChecked(get() and true or false)
    return c
end

function W.Slider(parent, text, minV, maxV, step, get, set)
    local th = M:Theme()
    local f = CreateFrame("Frame", nil, parent)
    f:SetWidth(240); f:SetHeight(36)
    local label = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(label, 12)
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetTextColor(th.text[1], th.text[2], th.text[3])
    local value = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(value, 12)
    value:SetPoint("TOPRIGHT", 0, 0)
    value:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
    local s = CreateFrame("Slider", nil, f)
    s:SetOrientation("HORIZONTAL")
    s:SetHeight(14)
    s:SetPoint("TOPLEFT", 0, -18); s:SetPoint("TOPRIGHT", 0, -18)
    M:Backdrop(s, 0.9)
    s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    s:EnableMouseWheel(true)
    local function Show(v)
        if step < 1 then value:SetText(string.format("%.2f", v)) else value:SetText(tostring(math.floor(v + 0.5))) end
    end
    label:SetText(text)
    s:SetScript("OnValueChanged", function(_, v)
        v = math.floor(v / step + 0.5) * step
        Show(v)
        if f.ready then set(v) end
    end)
    s:SetScript("OnMouseWheel", function(self, delta)
        local v = self:GetValue() + delta * step
        if v < minV then v = minV elseif v > maxV then v = maxV end
        self:SetValue(v)
    end)
    f:SetScript("OnShow", function() f.ready = false; s:SetValue(get() or minV); Show(get() or minV); f.ready = true end)
    s:SetValue(get() or minV); Show(get() or minV)
    f.ready = true
    f.slider = s
    return f
end

function W.Dropdown(parent, text, options, get, set)
    local th = M:Theme()
    local f = CreateFrame("Frame", nil, parent)
    f:SetWidth(240); f:SetHeight(40)
    local label = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(label, 12)
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetTextColor(th.text[1], th.text[2], th.text[3])
    label:SetText(text)
    local b = M:TextButton(f, "", 240, 20)
    b:SetPoint("TOPLEFT", 0, -16)
    b.text:ClearAllPoints(); b.text:SetPoint("LEFT", 6, 0); b.text:SetPoint("RIGHT", -18, 0); b.text:SetJustifyH("LEFT")
    b:SetBackdropColor(th.title[1], th.title[2], th.title[3], 1)
    local arrow = b:CreateTexture(nil, "OVERLAY")
    arrow:SetWidth(14); arrow:SetHeight(14); arrow:SetPoint("RIGHT", -3, 0)
    arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
    local function Refresh()
        local opts = type(options) == "function" and options() or options
        local cur = get()
        for _, o in ipairs(opts) do if o.value == cur then b.text:SetText(o.text) return end end
        b.text:SetText(tostring(cur or ""))
    end
    b:SetScript("OnClick", function(self)
        local opts = type(options) == "function" and options() or options
        local items = {}
        local cur = get()
        for _, o in ipairs(opts) do
            items[#items + 1] = { text = o.text, checked = (o.value == cur), func = function() set(o.value); Refresh() end }
        end
        M:OpenMenu(self, items)
    end)
    f:SetScript("OnShow", Refresh)
    Refresh()
    return f
end

-------------------------------------------------------------------------------
-- Maquetador vertical de opciones: usa el Kit Forever si la Suite está, si no los controles propios.
-------------------------------------------------------------------------------
local Layout = {}
Layout.__index = Layout

function M:NewLayout(parent, x, y)
    return setmetatable({ parent = parent, x = x or 16, y = y or 12, kit = M:Kit() }, Layout)
end

function Layout:Place(w, h)
    w:ClearAllPoints()
    w:SetPoint("TOPLEFT", self.parent, "TOPLEFT", self.x, -self.y)
    self.y = self.y + h
    return w
end

function Layout:Header(text)
    local th = M:Theme()
    self.y = self.y + 6
    local fs = self.parent:CreateFontString(nil, "OVERLAY")
    M:StyleText(fs, 13)
    fs:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
    fs:SetText(text)
    self:Place(fs, 18)
    local line = self.parent:CreateTexture(nil, "ARTWORK")
    line:SetTexture(WHITE)
    line:SetVertexColor(th.accent[1], th.accent[2], th.accent[3], 0.35)
    line:SetHeight(1); line:SetWidth(300)
    self:Place(line, 6)
end

function Layout:Note(text)
    local fs = self.parent:CreateFontString(nil, "OVERLAY")
    M:StyleText(fs, 11)
    fs:SetTextColor(0.7, 0.7, 0.7)
    fs:SetWidth(330); fs:SetJustifyH("LEFT")
    fs:SetText(text)
    self:Place(fs, math.max(14, fs:GetStringHeight() + 4))
end

local function Getter(key) return function() return M.db[key] end end
local function Setter(key, after) return function(v) M.db[key] = v; M:ApplySettings(); if after then after(v) end end end

function Layout:Check(text, key, after)
    local get, set = Getter(key), Setter(key, after)
    local w
    if self.kit and self.kit.Check then
        local ok, res = pcall(self.kit.Check, self.kit, self.parent, text, get, set)
        if ok and res then w = res end
    end
    w = w or W.Check(self.parent, text, get, set)
    self:Place(w, 26)
    return w
end

function Layout:Slider(text, key, minV, maxV, step, after)
    local get, set = Getter(key), Setter(key, after)
    local w
    if self.kit and self.kit.Slider then
        local ok, res = pcall(self.kit.Slider, self.kit, self.parent, text, minV, maxV, step, get, set)
        if ok and res then w = res end
    end
    w = w or W.Slider(self.parent, text, minV, maxV, step, get, set)
    self:Place(w, 46)
    return w
end

function Layout:Select(text, key, options, after)
    local get, set = Getter(key), Setter(key, after)
    local w
    if self.kit and self.kit.Dropdown then
        local opts = type(options) == "function" and options() or options
        local ok, res = pcall(self.kit.Dropdown, self.kit, self.parent, text, opts, get, set)
        if ok and res then w = res end
    end
    w = w or W.Dropdown(self.parent, text, options, get, set)
    self:Place(w, 48)
    return w
end

function Layout:Button(text, fn, width)
    local w
    if self.kit and self.kit.Button then
        local ok, res = pcall(self.kit.Button, self.kit, self.parent, text, width or 180, 22, "red")
        if ok and res then w = res; w:SetScript("OnClick", fn) end
    end
    w = w or M:TextButton(self.parent, text, width or 180, 22, fn)
    self:Place(w, 28)
    return w
end

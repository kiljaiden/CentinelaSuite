--[[
    Centinela Suite 6 - Kit Forever (C.Kit)
    Piezas comunes con el aspecto Forever: riel de bronce, botones rojos de puntas recortadas y el oscuro
    de los desplegables de retail. Todo con API de 3.3.5 (nada de SetShown, SetColorTexture, C_Timer...).
      Window, Button, Check, Slider, Dropdown, Tabs, Card, ScrollList, Bar, Text, EditBox, Backdrop, Divider, Scroll
]]
local C = Centinela
local K = C.Kit
local A = K.ATLAS
local L = C.L

K.FONT = "Fonts\\FRIZQT__.TTF"
K.BAR = C.MEDIA .. "bar"
K.COLORS = {
    bronze = { 0.78, 0.64, 0.35 },
    red    = { 0.55, 0.08, 0.06 },
    bg     = { 0.06, 0.05, 0.04, 0.95 },
    text   = { 0.95, 0.9, 0.8 },
    gold   = { 1, 0.82, 0 },
    muted  = { 0.62, 0.58, 0.5 },
    good   = { 0.35, 0.85, 0.35 },
    bad    = { 0.9, 0.3, 0.25 },
    panel  = { 0.09, 0.08, 0.07, 0.92 },
}
local COL = K.COLORS
local WHITE = C.WHITE

-------------------------------------------------------------------------------
-- Ayudas
-------------------------------------------------------------------------------
local function Size(f, w, h)
    if w then f:SetWidth(w) end
    if h then f:SetHeight(h) end
end
K.Size = Size

-- Pone una pieza del atlas en una textura. Devuelve la entrada (o nil).
function K:Atlas(tex, name, f0, f1)
    local e = A[name]
    if not e or not tex then return nil end
    local l, r = e[4], e[5]
    tex:SetTexture(e[1])
    tex:SetTexCoord(l + (r - l) * (f0 or 0), l + (r - l) * (f1 or 1), e[6], e[7])
    return e
end
local Atlas = function(tex, name, f0, f1) return K:Atlas(tex, name, f0, f1) end

local function Solid(tex, c, a)
    tex:SetTexture(WHITE)
    tex:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1)
end
K.Solid = Solid

function K:Text(parent, size, color, flags)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(K.FONT, size or 12, flags or "")
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
    local c = color or COL.text
    fs:SetTextColor(c[1], c[2], c[3], c[4] or 1)
    fs:SetJustifyH("LEFT")
    return fs
end

-- Fondo plano y borde de 1 px: devuelve un objeto con :SetColors(fondo, borde)
local BD = {}
BD.__index = BD
function BD:SetColors(bg, border)
    if bg then self.bg:SetVertexColor(bg[1], bg[2], bg[3], bg[4] or 1) end
    if border then for _, e in ipairs(self.edges) do e:SetVertexColor(border[1], border[2], border[3], border[4] or 1) end end
end
function K:Backdrop(f, bg, border)
    local b = setmetatable({ edges = {} }, BD)
    b.bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    b.bg:SetTexture(WHITE)
    b.bg:SetAllPoints(f)
    local specs = {
        { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
        { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false },
    }
    for _, s in ipairs(specs) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetTexture(WHITE)
        t:SetPoint(s[1]); t:SetPoint(s[2])
        if s[3] then t:SetHeight(1) else t:SetWidth(1) end
        b.edges[#b.edges + 1] = t
    end
    b:SetColors(bg or COL.panel, border or { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.35 })
    f.cenBackdrop = b
    return b
end

function K:Divider(parent)
    local t = parent:CreateTexture(nil, "ARTWORK")
    Atlas(t, "options_horizontaldivider")
    t:SetHeight(1)
    t:SetVertexColor(1, 1, 1, 0.9)
    return t
end

function K:Tooltip(frame, title, text)
    frame:HookScript("OnEnter", function(self)
        local t = type(title) == "function" and title() or title
        local x = type(text) == "function" and text() or text
        if not t and not x then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        if t then GameTooltip:AddLine(t, 1, 0.82, 0) end
        if x then GameTooltip:AddLine(x, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function IsOn(b)
    local v = b:IsEnabled()
    return v == 1 or v == true
end

-- :SetEnabled(bool) para cualquier control
local function SetEnabled(self, on)
    if on then if self.Enable then self:Enable() end else if self.Disable then self:Disable() end end
    if self.cenOnEnabled then self:cenOnEnabled(on) end
end

-------------------------------------------------------------------------------
-- Botón: "red" (rojo de Forever, puntas recortadas) o "dark" (oscuro de los desplegables de retail)
-------------------------------------------------------------------------------
local function ButtonNames(b)
    local st = "normal"
    if not IsOn(b) then st = "disabled" elseif b._down then st = "pressed" elseif b._over then st = "hover" end
    if b._style == "red" then
        local s = st == "pressed" and "-pressed" or st == "disabled" and "-disabled" or ""
        return "128-redbutton-left" .. s, "_128-redbutton-center" .. s, "128-redbutton-right" .. s, 128, st
    end
    local p = "common-dropdown-c-button" .. (st == "hover" and "-hover-1" or st == "pressed" and "-pressed-1"
        or st == "disabled" and "-disabled" or (b._open and "-open" or "")) .. "-slice-"
    return p .. "left", p .. "middle", p .. "right", 39, st
end

local function PaintButton(b)
    local ln, cn, rn, base, st = ButtonNames(b)
    local le, re = A[ln], A[rn]
    if not (le and re) then return end
    local h, w = b:GetHeight() or 22, b:GetWidth() or 100
    if h < 1 then h = 22 end
    local lw, rw = le[2] * h / base, re[2] * h / base
    local lf, rf = 1, 1
    -- botón estrecho: se recorta el arte de las puntas en lugar de aplastarlo
    if w > 2 and lw + rw > w - 2 then
        local k = (w - 2) / (lw + rw)
        lf, rf = k, k; lw, rw = lw * k, rw * k
    end
    b._L:SetWidth(math.max(1, lw)); b._R:SetWidth(math.max(1, rw))
    Atlas(b._L, ln, 0, lf); Atlas(b._R, rn, 1 - rf, 1); Atlas(b._C, cn)
    if b._style == "red" and st == "hover" then b._HL:Show() else b._HL:Hide() end
    local fs = b._text
    if fs then
        if st == "disabled" then fs:SetTextColor(0.5, 0.5, 0.5)
        elseif st == "hover" then fs:SetTextColor(1, 1, 1)
        else fs:SetTextColor(1, 0.82, 0) end
        fs:ClearAllPoints()
        local dx, dy = 0, 0
        if st == "pressed" then dx, dy = 1, -1 end
        fs:SetPoint("LEFT", b, "LEFT", 8 + dx, dy); fs:SetPoint("RIGHT", b, "RIGHT", -8 + dx, dy)
    end
end
K.PaintButton = PaintButton

-- Viste un botón existente (lo usan también los demás addons)
function K:SkinButton(b, style)
    if not b._L then
        b._L = b:CreateTexture(nil, "BACKGROUND", nil, 3)
        b._R = b:CreateTexture(nil, "BACKGROUND", nil, 3)
        b._C = b:CreateTexture(nil, "BACKGROUND", nil, 3)
        b._L:SetPoint("TOPLEFT"); b._L:SetPoint("BOTTOMLEFT")
        b._R:SetPoint("TOPRIGHT"); b._R:SetPoint("BOTTOMRIGHT")
        b._C:SetPoint("TOPLEFT", b._L, "TOPRIGHT"); b._C:SetPoint("BOTTOMRIGHT", b._R, "BOTTOMLEFT")
        b._HL = b:CreateTexture(nil, "ARTWORK", nil, 7)
        Atlas(b._HL, "128-redbutton-highlight")
        b._HL:SetBlendMode("ADD"); b._HL:SetAllPoints(b); b._HL:Hide()
        if b.GetHighlightTexture and b:GetHighlightTexture() then b:GetHighlightTexture():SetAlpha(0) end
        b:HookScript("OnEnter", function(self) self._over = true; PaintButton(self) end)
        b:HookScript("OnLeave", function(self) self._over = nil; PaintButton(self) end)
        b:HookScript("OnMouseDown", function(self) if IsOn(self) then self._down = true; PaintButton(self) end end)
        b:HookScript("OnMouseUp", function(self) self._down = nil; PaintButton(self) end)
        b:HookScript("OnShow", function(self) self._down = nil; PaintButton(self) end)
        b:HookScript("OnSizeChanged", PaintButton)
        hooksecurefunc(b, "Enable", PaintButton)
        hooksecurefunc(b, "Disable", PaintButton)
        b.SetStyle = function(self, s) self._style = s == "red" and "red" or "dark"; PaintButton(self) end
        b.SetEnabled = SetEnabled
    end
    b._text = b._text or (b.GetFontString and b:GetFontString())
    b._style = style == "red" and "red" or "dark"
    PaintButton(b)
    return b
end

function K:Button(parent, text, w, h, style)
    local b = CreateFrame("Button", nil, parent)
    Size(b, w or 120, h or 24)
    local fs = K:Text(b, 12)
    fs:SetJustifyH("CENTER")
    b:SetFontString(fs)
    b._text = fs
    b:SetText(text or "")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    K:SkinButton(b, style or "dark")
    b:HookScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn") end)
    return b
end

-------------------------------------------------------------------------------
-- Casilla
-------------------------------------------------------------------------------
function K:Check(parent, text, get, set)
    local c = CreateFrame("Button", nil, parent)
    Size(c, 240, 24)
    c.box = c:CreateTexture(nil, "ARTWORK")
    Atlas(c.box, "checkbox-minimal")
    Size(c.box, 22, 22)
    c.box:SetPoint("LEFT", 0, 0)
    c.mark = c:CreateTexture(nil, "OVERLAY")
    Atlas(c.mark, "checkmark-minimal")
    c.mark:SetAllPoints(c.box)
    c.hl = c:CreateTexture(nil, "HIGHLIGHT")
    c.hl:SetTexture(WHITE); c.hl:SetVertexColor(1, 0.82, 0, 0.08); c.hl:SetAllPoints(c)
    c.label = K:Text(c, 12)
    c.label:SetPoint("LEFT", c.box, "RIGHT", 6, 0)
    c.label:SetPoint("RIGHT", c, "RIGHT", 0, 0)
    c.label:SetText(text or "")
    c.get, c.set = get, set
    function c:Refresh()
        local v = self.get and self.get()
        if v then self.mark:Show() else self.mark:Hide() end
        local on = IsOn(self)
        Atlas(self.mark, on and "checkmark-minimal" or "checkmark-minimal-disabled")
        local col = on and COL.text or COL.muted
        self.label:SetTextColor(col[1], col[2], col[3])
        self.box:SetDesaturated(not on)
    end
    function c:SetChecked(v)
        if self.set then self.set(v and true or false) end
        self:Refresh()
    end
    function c:GetChecked() return self.get and self.get() and true or false end
    c:SetScript("OnClick", function(self)
        PlaySound(self:GetChecked() and "igMainMenuOptionCheckBoxOff" or "igMainMenuOptionCheckBoxOn")
        self:SetChecked(not self:GetChecked())
    end)
    c.SetEnabled = SetEnabled
    c.cenOnEnabled = function(self) self:Refresh() end
    c:Refresh()
    return c
end

-------------------------------------------------------------------------------
-- Deslizador
-------------------------------------------------------------------------------
local function Round(v, step)
    if not step or step <= 0 then return v end
    local r = math.floor(v / step + 0.5) * step
    if step < 1 then
        local dec = math.max(0, math.ceil(-math.log10(step)))
        r = tonumber(string.format("%." .. dec .. "f", r))
    end
    return r
end

local function FormatValue(v, step)
    if step and step < 1 then
        local dec = math.max(1, math.ceil(-math.log10(step)))
        return string.format("%." .. dec .. "f", v)
    end
    return tostring(math.floor(v + 0.5))
end

function K:Slider(parent, text, min, max, step, get, set)
    local f = CreateFrame("Frame", nil, parent)
    Size(f, 260, 40)
    f.label = K:Text(f, 12)
    f.label:SetPoint("TOPLEFT", 0, 0)
    f.label:SetText(text or "")
    f.value = K:Text(f, 12, COL.gold)
    f.value:SetPoint("TOPRIGHT", 0, 0)
    f.value:SetJustifyH("RIGHT")

    local s = CreateFrame("Slider", nil, f)
    f.slider = s
    s:SetOrientation("HORIZONTAL")
    s:SetHeight(17)
    s:SetPoint("TOPLEFT", 0, -18); s:SetPoint("TOPRIGHT", 0, -18)
    s:SetMinMaxValues(min or 0, max or 1)
    s:SetValueStep(step or 1)
    s:EnableMouseWheel(true)
    local tl, tm, tr = s:CreateTexture(nil, "BACKGROUND"), s:CreateTexture(nil, "BACKGROUND"), s:CreateTexture(nil, "BACKGROUND")
    Atlas(tl, "minimal_sliderbar_left"); Atlas(tm, "_minimal_sliderbar_middle"); Atlas(tr, "minimal_sliderbar_right")
    Size(tl, 11, 17); Size(tr, 11, 17)
    tl:SetPoint("LEFT"); tr:SetPoint("RIGHT")
    tm:SetPoint("TOPLEFT", tl, "TOPRIGHT"); tm:SetPoint("BOTTOMRIGHT", tr, "BOTTOMLEFT")
    s:SetThumbTexture(A["minimal_sliderbar_button"][1])
    local thumb = s:GetThumbTexture()
    Atlas(thumb, "minimal_sliderbar_button")
    Size(thumb, 20, 19)

    f.min, f.max, f.step, f.get, f.set = min or 0, max or 1, step or 1, get, set
    s:SetScript("OnValueChanged", function(self, v)
        v = Round(v, f.step)
        f.value:SetText(FormatValue(v, f.step))
        if f._updating then return end
        if f.set then f.set(v) end
    end)
    s:SetScript("OnMouseWheel", function(self, delta)
        local v = (self:GetValue() or 0) + delta * f.step
        if v < f.min then v = f.min elseif v > f.max then v = f.max end
        self:SetValue(v)
    end)
    function f:Refresh()
        local v = tonumber(self.get and self.get()) or self.min
        self._updating = true
        self.slider:SetValue(v)
        self._updating = nil
        self.value:SetText(FormatValue(v, self.step))
    end
    function f:SetEnabled(on)
        if on then self.slider:Enable() else self.slider:Disable() end
        local col = on and COL.text or COL.muted
        self.label:SetTextColor(col[1], col[2], col[3])
        thumb:SetDesaturated(not on)
    end
    f:Refresh()
    return f
end

-------------------------------------------------------------------------------
-- Desplegable (oscuro de retail) con menú propio (sin UIDropDownMenu: no ensucia lo seguro)
-------------------------------------------------------------------------------
local menu, blocker
local MENU_ROW, MENU_MAX = 20, 14

local function NineSliceBG(f, prefix, corner)
    local function P(name) local t = f:CreateTexture(nil, "BACKGROUND"); Atlas(t, prefix .. name); return t end
    local tl, tr, bl, br = P("tl"), P("tr"), P("bl"), P("br")
    for _, t in ipairs({ tl, tr, bl, br }) do Size(t, corner, corner) end
    tl:SetPoint("TOPLEFT"); tr:SetPoint("TOPRIGHT"); bl:SetPoint("BOTTOMLEFT"); br:SetPoint("BOTTOMRIGHT")
    local t, b, l, r, c = P("t"), P("b"), P("l"), P("r"), P("c")
    t:SetPoint("TOPLEFT", tl, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", tr, "BOTTOMLEFT")
    b:SetPoint("TOPLEFT", bl, "TOPRIGHT"); b:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
    l:SetPoint("TOPLEFT", tl, "BOTTOMLEFT"); l:SetPoint("BOTTOMRIGHT", bl, "TOPRIGHT")
    r:SetPoint("TOPLEFT", tr, "BOTTOMLEFT"); r:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT")
    c:SetPoint("TOPLEFT", tl, "BOTTOMRIGHT"); c:SetPoint("BOTTOMRIGHT", br, "TOPLEFT")
end

local function CloseMenu()
    if menu then menu:Hide() end
    if blocker then blocker:Hide() end
end
K.CloseMenu = CloseMenu

local function BuildMenu()
    blocker = CreateFrame("Button", nil, UIParent)
    blocker:SetAllPoints(UIParent)
    blocker:SetFrameStrata("FULLSCREEN_DIALOG")
    blocker:RegisterForClicks("AnyUp")
    blocker:SetScript("OnClick", CloseMenu)
    blocker:Hide()
    menu = CreateFrame("Frame", "CentinelaKitMenu", UIParent)
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    menu:SetFrameLevel(blocker:GetFrameLevel() + 10)
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:EnableMouseWheel(true)
    NineSliceBG(menu, "common-dropdown-bg-", 20)
    menu.rows = {}
    menu.offset = 0
    for i = 1, MENU_MAX do
        local r = CreateFrame("Button", nil, menu)
        r:SetHeight(MENU_ROW)
        r:SetPoint("TOPLEFT", 12, -10 - (i - 1) * MENU_ROW)
        r:SetPoint("RIGHT", menu, "RIGHT", -12, 0)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT")
        r.hl:SetTexture(WHITE); r.hl:SetVertexColor(1, 1, 1, 0.08); r.hl:SetAllPoints(r)
        r.check = r:CreateTexture(nil, "OVERLAY")
        Atlas(r.check, "common-dropdown-icon-checkmark-yellow")
        Size(r.check, 15, 14)
        r.check:SetPoint("LEFT", 2, 0)
        r.text = K:Text(r, 12)
        r.text:SetPoint("LEFT", 22, 0); r.text:SetPoint("RIGHT", -4, 0)
        r:SetScript("OnClick", function(self)
            local dd = menu.owner
            CloseMenu()
            if dd and self.value ~= nil then dd:Choose(self.value) end
        end)
        menu.rows[i] = r
    end
    menu:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, #self.list - MENU_MAX)
        self.offset = math.max(0, math.min(max, self.offset - delta))
        self:Fill()
    end)
    function menu:Fill()
        local cur = self.owner and self.owner.get and self.owner.get()
        for i = 1, MENU_MAX do
            local r, o = self.rows[i], self.list[i + self.offset]
            if o then
                r.value = o.value
                r.text:SetText(o.text or tostring(o.value))
                if o.value == cur then r.check:Show(); r.text:SetTextColor(1, 0.82, 0) else r.check:Hide(); r.text:SetTextColor(1, 1, 1) end
                r:Show()
            else
                r:Hide()
            end
        end
    end
    menu:SetScript("OnHide", function(self)
        if self.owner then self.owner._open = nil; PaintButton(self.owner.button) end
        self.owner = nil
    end)
end

local function Options(dd)
    local o = dd.options
    if type(o) == "function" then o = o() end
    if type(o) ~= "table" then return {} end
    -- acepta {{value=, text=}} y también {{valor, texto}}
    local out = {}
    for i, e in ipairs(o) do
        if type(e) == "table" then
            local v = e.value
            if v == nil then v = e[1] end
            out[i] = { value = v, text = e.text or e[2] or tostring(v) }
        else
            out[i] = { value = e, text = tostring(e) }
        end
    end
    return out
end

function K:Dropdown(parent, text, options, get, set)
    local f = CreateFrame("Frame", nil, parent)
    Size(f, 260, 46)
    f.label = K:Text(f, 12)
    f.label:SetPoint("TOPLEFT", 0, 0)
    f.label:SetText(text or "")
    local b = CreateFrame("Button", nil, f)
    b:SetHeight(26)
    b:SetPoint("TOPLEFT", 0, -17); b:SetPoint("TOPRIGHT", 0, -17)
    local fs = K:Text(b, 12)
    b:SetFontString(fs)
    b._text = fs
    K:SkinButton(b, "dark")
    local arrow = b:CreateTexture(nil, "OVERLAY")
    Atlas(arrow, "common-dropdown-c-button-hover-arrow")
    Size(arrow, 12, 5)
    arrow:SetPoint("RIGHT", -10, 0)
    f.button, f.options, f.get, f.set = b, options, get, set
    if not text or text == "" then
        f:SetHeight(28)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT"); b:SetPoint("TOPRIGHT")
    end

    function f:Refresh()
        local cur = self.get and self.get()
        local shown
        for _, o in ipairs(Options(self)) do
            if o.value == cur then shown = o.text end
        end
        self.button:SetText(shown or (cur ~= nil and tostring(cur)) or "")
        PaintButton(self.button)
    end
    function f:Choose(v)
        if self.set then self.set(v) end
        self:Refresh()
    end
    function f:SetOptions(o) self.options = o; self:Refresh() end
    function f:SetEnabled(on)
        if on then self.button:Enable() else self.button:Disable() end
        local col = on and COL.text or COL.muted
        self.label:SetTextColor(col[1], col[2], col[3])
    end
    b:SetScript("OnClick", function()
        if menu and menu:IsShown() and menu.owner == f then CloseMenu() return end
        if not menu then BuildMenu() end
        CloseMenu()
        menu.owner = f
        menu.list = Options(f)
        menu.offset = 0
        local cur = f.get and f.get()
        for i, o in ipairs(menu.list) do
            if o.value == cur and i > MENU_MAX then menu.offset = math.min(i - 1, #menu.list - MENU_MAX) end
        end
        local n = math.min(#menu.list, MENU_MAX)
        menu:SetHeight(n * MENU_ROW + 20)
        menu:SetScale(b:GetEffectiveScale() / UIParent:GetEffectiveScale())
        menu:SetWidth(math.max(140, b:GetWidth()))
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, 2)
        menu:Fill()
        blocker:Show(); menu:Show()
        f._open = true
        PaintButton(b)
        PlaySound("igMainMenuOptionCheckBoxOn")
    end)
    f:Refresh()
    return f
end

-------------------------------------------------------------------------------
-- Pestañas
-------------------------------------------------------------------------------
local function PaintTab(t)
    local p = t.selected and "options_tab_active_" or "options_tab_"
    local l = Atlas(t.L, p .. "left"); Atlas(t.M, p .. "middle"); local r = Atlas(t.R, p .. "right")
    Size(t.L, l[2], l[3]); Size(t.R, r[2], r[3])
    t.M:SetHeight(l[3])
    t.text:ClearAllPoints()
    t.text:SetPoint("BOTTOM", t, "BOTTOM", 0, t.selected and 7 or 5)
    if t.selected or t.over then t.text:SetTextColor(1, 1, 1) else t.text:SetTextColor(1, 0.82, 0) end
end

function K:Tabs(parent, list, onSelect)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(28)
    bar.buttons = {}
    local x = 0
    for i, e in ipairs(list or {}) do
        local t = CreateFrame("Button", nil, bar)
        t.key = e.key or e[1]
        t.L, t.M, t.R = t:CreateTexture(nil, "ARTWORK"), t:CreateTexture(nil, "ARTWORK"), t:CreateTexture(nil, "ARTWORK")
        t.L:SetPoint("BOTTOMLEFT"); t.R:SetPoint("BOTTOMRIGHT")
        t.M:SetPoint("BOTTOMLEFT", t.L, "BOTTOMRIGHT"); t.M:SetPoint("BOTTOMRIGHT", t.R, "BOTTOMLEFT")
        t.text = K:Text(t, 12)
        t.text:SetText(e.text or e[2] or t.key)
        Size(t, math.max(60, t.text:GetStringWidth() + 36), 28)
        t:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", x, 0)
        x = x + t:GetWidth() + 2
        t:SetScript("OnEnter", function(self) self.over = true; PaintTab(self) end)
        t:SetScript("OnLeave", function(self) self.over = nil; PaintTab(self) end)
        t:SetScript("OnClick", function(self) PlaySound("igCharacterInfoTab"); bar:Select(self.key) end)
        PaintTab(t)
        bar.buttons[i] = t
    end
    bar:SetWidth(math.max(1, x))
    function bar:Select(key)
        self.selected = key
        for _, t in ipairs(self.buttons) do t.selected = (t.key == key); PaintTab(t) end
        if onSelect then onSelect(key) end
    end
    function bar:GetSelected() return self.selected end
    return bar
end

-------------------------------------------------------------------------------
-- Tarjeta con barra de acento
-------------------------------------------------------------------------------
function K:Card(parent, title)
    local f = CreateFrame("Frame", nil, parent)
    Size(f, 260, 120)
    K:Backdrop(f, { 0.08, 0.07, 0.06, 0.92 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.3 })
    f.accent = f:CreateTexture(nil, "ARTWORK")
    Solid(f.accent, COL.bronze, 0.9)
    f.accent:SetPoint("TOPLEFT", 1, -1); f.accent:SetPoint("BOTTOMLEFT", 1, 1)
    f.accent:SetWidth(3)
    f.title = K:Text(f, 13, COL.gold)
    f.title:SetPoint("TOPLEFT", 12, -9); f.title:SetPoint("RIGHT", f, "RIGHT", -10, 0)
    f.title:SetText(title or "")
    f.body = CreateFrame("Frame", nil, f)
    f.body:SetPoint("TOPLEFT", 12, -30); f.body:SetPoint("BOTTOMRIGHT", -10, 8)
    function f:SetTitle(t) self.title:SetText(t or "") end
    function f:SetAccent(c) self.accent:SetVertexColor(c[1], c[2], c[3], c[4] or 0.9) end
    return f
end

-------------------------------------------------------------------------------
-- Barra de desplazamiento mínima (vertical)
-------------------------------------------------------------------------------
local function ScrollBar(parent, onChange)
    local s = CreateFrame("Slider", nil, parent)
    s:SetOrientation("VERTICAL")
    s:SetWidth(8)
    s:SetMinMaxValues(0, 0)
    s:SetValueStep(1)
    local top, mid, bot = s:CreateTexture(nil, "BACKGROUND"), s:CreateTexture(nil, "BACKGROUND"), s:CreateTexture(nil, "BACKGROUND")
    Atlas(top, "minimal-scrollbar-track-top"); Atlas(mid, "!minimal-scrollbar-track-middle"); Atlas(bot, "minimal-scrollbar-track-bottom")
    Size(top, 8, 8); Size(bot, 8, 8)
    top:SetPoint("TOP"); bot:SetPoint("BOTTOM")
    mid:SetPoint("TOPLEFT", top, "BOTTOMLEFT"); mid:SetPoint("BOTTOMRIGHT", bot, "TOPRIGHT")
    s:SetThumbTexture(A["minimal-scrollbar-small-thumb-middle"][1])
    local thumb = s:GetThumbTexture()
    Atlas(thumb, "minimal-scrollbar-small-thumb-middle")
    thumb:SetVertexColor(COL.bronze[1], COL.bronze[2], COL.bronze[3], 1)
    Size(thumb, 8, 40)
    s.thumb = thumb
    s:SetScript("OnValueChanged", function(self, v) if onChange and not self._quiet then onChange(v) end end)
    function s:SetRange(max, visibleFrac)
        max = math.max(0, max or 0)
        self:SetMinMaxValues(0, max)
        if max <= 0 then self:Hide() else self:Show() end
        local h = self:GetHeight() or 100
        self.thumb:SetHeight(math.max(18, h * math.min(1, visibleFrac or 0.5)))
    end
    function s:SetQuiet(v) self._quiet = true; self:SetValue(v); self._quiet = nil end
    return s
end
K.ScrollBar = ScrollBar

-- Contenido desplazable: sf.child (ancho fijo del marco), sf:SetChildHeight(h), rueda del ratón
function K:Scroll(parent)
    local sf = CreateFrame("ScrollFrame", nil, parent)
    local child = CreateFrame("Frame", nil, sf)
    child:SetWidth(100); child:SetHeight(100)
    sf:SetScrollChild(child)
    sf.child = child
    local bar = ScrollBar(sf, function(v) sf:SetVerticalScroll(v) end)
    bar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", -2, -4)
    bar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", -2, 4)
    sf.bar = bar
    function sf:Update()
        local w = self:GetWidth() or 100
        self.child:SetWidth(math.max(1, w - 14))
        local max = math.max(0, (self.childHeight or 0) - (self:GetHeight() or 0))
        self.bar:SetRange(max, (self:GetHeight() or 1) / math.max(1, self.childHeight or 1))
        local cur = math.min(self:GetVerticalScroll() or 0, max)
        self.bar:SetQuiet(cur)
        self:SetVerticalScroll(cur)
    end
    function sf:SetChildHeight(h)
        self.childHeight = h or 0
        self.child:SetHeight(math.max(1, self.childHeight))
        self:Update()
    end
    function sf:ScrollToTop() self.bar:SetQuiet(0); self:SetVerticalScroll(0) end
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local _, max = self.bar:GetMinMaxValues()
        local v = math.max(0, math.min(max or 0, (self:GetVerticalScroll() or 0) - delta * 40))
        self.bar:SetValue(v)
    end)
    sf:SetScript("OnSizeChanged", function(self) self:Update() end)
    return sf
end

-------------------------------------------------------------------------------
-- Lista con filas reutilizadas: crearFila(fila, i), rellenarFila(fila, dato, indice)
-------------------------------------------------------------------------------
function K:ScrollList(parent, rowH, create, fill)
    local f = CreateFrame("Frame", nil, parent)
    Size(f, 200, 200)
    f.rowH, f.rows, f.data, f.offset = rowH or 20, {}, {}, 0
    f:EnableMouseWheel(true)
    local bar = ScrollBar(f, function(v) f.offset = math.floor(v + 0.5); f:Refresh() end)
    bar:SetPoint("TOPRIGHT", -2, -2); bar:SetPoint("BOTTOMRIGHT", -2, 2)
    f.bar = bar
    local function Visible() return math.max(1, math.floor((f:GetHeight() or f.rowH) / f.rowH)) end
    function f:Layout()
        local n = Visible()
        for i = #self.rows + 1, n do
            local r = CreateFrame("Button", nil, self)
            r:SetHeight(self.rowH)
            r:SetPoint("TOPLEFT", 0, -(i - 1) * self.rowH)
            r:SetPoint("RIGHT", self, "RIGHT", -12, 0)
            r.index = i
            if create then create(r, i) end
            self.rows[i] = r
        end
        self:Refresh()
    end
    function f:Refresh()
        local n = Visible()
        local max = math.max(0, #self.data - n)
        if self.offset > max then self.offset = max end
        self.bar:SetRange(max, n / math.max(1, #self.data))
        self.bar:SetQuiet(self.offset)
        for i, r in ipairs(self.rows) do
            local idx = i + self.offset
            local d = self.data[idx]
            if i <= n and d ~= nil then
                r.data, r.dataIndex = d, idx
                if fill then fill(r, d, idx) end
                r:Show()
            else
                r.data, r.dataIndex = nil, nil
                r:Hide()
            end
        end
    end
    function f:SetData(t)
        self.data = t or {}
        self:Layout()
    end
    f:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, #self.data - Visible())
        self.offset = math.max(0, math.min(max, self.offset - delta * (IsShiftKeyDown() and 5 or 1)))
        self:Refresh()
    end)
    f:SetScript("OnSizeChanged", function(self) self:Layout() end)
    return f
end

-------------------------------------------------------------------------------
-- Barra de estado con icono, texto izquierda/derecha y fondo
-------------------------------------------------------------------------------
function K:Bar(parent)
    local b = CreateFrame("StatusBar", nil, parent)
    Size(b, 200, 18)
    b:SetStatusBarTexture(K.BAR)
    b:SetStatusBarColor(COL.bronze[1], COL.bronze[2], COL.bronze[3])
    b:SetMinMaxValues(0, 1)
    b:SetValue(0)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetTexture(K.BAR)
    b.bg:SetVertexColor(0.1, 0.09, 0.08, 0.8)
    b.bg:SetAllPoints(b)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPRIGHT", b, "TOPLEFT", -2, 0)
    b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMLEFT", -2, 0)
    b.icon:SetWidth(18)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.icon:Hide()
    b.textL = K:Text(b, 11, { 1, 1, 1 })
    b.textL:SetPoint("LEFT", 4, 0); b.textL:SetPoint("RIGHT", b, "RIGHT", -50, 0)
    b.textR = K:Text(b, 11, { 1, 1, 1 })
    b.textR:SetPoint("RIGHT", -4, 0)
    b.textR:SetJustifyH("RIGHT")
    function b:SetIcon(tex)
        if tex then
            self.icon:SetTexture(C.IconPath(tex)); self.icon:SetWidth(self:GetHeight()); self.icon:Show()
        else
            self.icon:Hide()
        end
    end
    return b
end

-------------------------------------------------------------------------------
-- Caja de texto
-------------------------------------------------------------------------------
function K:EditBox(parent, w, h)
    local e = CreateFrame("EditBox", nil, parent)
    Size(e, w or 200, h or 24)
    e:SetAutoFocus(false)
    e:SetFont(K.FONT, 12, "")
    e:SetTextColor(1, 1, 1)
    e:SetTextInsets(8, 8, 0, 0)
    K:Backdrop(e, { 0.03, 0.03, 0.03, 0.9 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.35 })
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusGained", function(self) self.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.8 }) end)
    e:SetScript("OnEditFocusLost", function(self) self.cenBackdrop:SetColors(nil, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.35 }) end)
    return e
end

-- Caja de texto de varias líneas dentro de un desplazable (exportar, importar, errores)
function K:TextArea(parent)
    local holder = CreateFrame("Frame", nil, parent)
    K:Backdrop(holder, { 0.03, 0.03, 0.03, 0.9 })
    local sf = K:Scroll(holder)
    sf:SetPoint("TOPLEFT", 6, -6); sf:SetPoint("BOTTOMRIGHT", -4, 6)
    local e = CreateFrame("EditBox", nil, sf.child)
    e:SetMultiLine(true)
    e:SetAutoFocus(false)
    e:SetFont(K.FONT, 11, "")
    e:SetTextColor(1, 1, 1)
    e:SetPoint("TOPLEFT"); e:SetPoint("TOPRIGHT")
    e:SetHeight(200)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnTextChanged", function(self)
        local h = math.max(sf:GetHeight() or 100, (self:GetHeight() or 0))
        sf:SetChildHeight(h)
    end)
    e:SetScript("OnCursorChanged", function(self, _, y, _, ch)
        local h = math.max(sf:GetHeight() or 100, -y + ch + 10)
        self:SetHeight(h)
        sf:SetChildHeight(h)
        local top = sf:GetVerticalScroll()
        if -y < top then sf.bar:SetValue(-y) elseif -y + ch > top + sf:GetHeight() then sf.bar:SetValue(-y + ch - sf:GetHeight()) end
    end)
    sf:HookScript("OnSizeChanged", function() e:SetWidth(math.max(50, sf.child:GetWidth())) end)
    holder:EnableMouse(true)
    holder:SetScript("OnMouseDown", function() e:SetFocus() end)
    holder.edit, holder.scroll = e, sf
    function holder:SetText(t) self.edit:SetText(t or ""); self.scroll:ScrollToTop() end
    function holder:GetText() return self.edit:GetText() end
    return holder
end

-------------------------------------------------------------------------------
-- Ventana con marco metálico Forever (riel de bronce), título, X y arrastre. f.content = zona útil.
-------------------------------------------------------------------------------
local METAL = {
    corners = {
        { "ui-frame-metal-cornertopleft", "TOPLEFT", -8, 16 },
        { "ui-frame-metal-cornertopright", "TOPRIGHT", 2, 16 },
        { "ui-frame-metal-cornerbottomleft", "BOTTOMLEFT", -8, -8 },
        { "ui-frame-metal-cornerbottomright", "BOTTOMRIGHT", 2, -8 },
    },
}

local function MetalFrame(f, scale)
    scale = scale or 1
    local back = CreateFrame("Frame", nil, f)
    back:SetAllPoints(f)
    back:SetFrameLevel(f:GetFrameLevel())
    local c = {}
    for _, s in ipairs(METAL.corners) do
        local t = back:CreateTexture(nil, "BORDER")
        local e = Atlas(t, s[1])
        Size(t, e[2] * scale, e[3] * scale)
        t:SetPoint(s[2], f, s[2], s[3] * scale, s[4] * scale)
        c[s[2]] = t
    end
    local function Edge(name, a1, r1, p1, a2, r2, p2, horiz)
        local t = back:CreateTexture(nil, "BORDER")
        local e = Atlas(t, name)
        if horiz then t:SetHeight(e[3] * scale) else t:SetWidth(e[2] * scale) end
        t:SetPoint(a1, r1, p1); t:SetPoint(a2, r2, p2)
    end
    Edge("_ui-frame-metal-edgetop", "TOPLEFT", c.TOPLEFT, "TOPRIGHT", "TOPRIGHT", c.TOPRIGHT, "TOPLEFT", true)
    Edge("_ui-frame-metal-edgebottom", "BOTTOMLEFT", c.BOTTOMLEFT, "BOTTOMRIGHT", "BOTTOMRIGHT", c.BOTTOMRIGHT, "BOTTOMLEFT", true)
    Edge("!ui-frame-metal-edgeleft", "TOPLEFT", c.TOPLEFT, "BOTTOMLEFT", "BOTTOMLEFT", c.BOTTOMLEFT, "TOPLEFT", false)
    Edge("!ui-frame-metal-edgeright", "TOPRIGHT", c.TOPRIGHT, "BOTTOMRIGHT", "BOTTOMRIGHT", c.BOTTOMRIGHT, "TOPRIGHT", false)
    return back
end
K.MetalFrame = MetalFrame

function K:CloseButton(parent, onClick)
    local b = CreateFrame("Button", nil, parent)
    Size(b, 24, 24)
    local function Skin(setter, getter, name)
        local e = A[name]
        b[setter](b, e[1])
        b[getter](b):SetTexCoord(e[4], e[5], e[6], e[7])
    end
    Skin("SetNormalTexture", "GetNormalTexture", "redbutton-exit")
    Skin("SetPushedTexture", "GetPushedTexture", "redbutton-exit-pressed")
    Skin("SetDisabledTexture", "GetDisabledTexture", "redbutton-exit-disabled")
    local hl = A["redbutton-highlight"]
    b:SetHighlightTexture(hl[1], "ADD")
    b:GetHighlightTexture():SetTexCoord(hl[4], hl[5], hl[6], hl[7])
    b:SetScript("OnClick", function(self)
        PlaySound("igMainMenuClose")
        if onClick then onClick(self) else self:GetParent():Hide() end
    end)
    K:Tooltip(b, CLOSE or L.CLOSE)
    return b
end

function K:Window(name, w, h, title)
    local f = CreateFrame("Frame", name, UIParent)
    Size(f, w or 600, h or 400)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self:SetUserPlaced(false) end)
    f:Hide()
    local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
    Solid(bg, COL.bg)
    bg:SetPoint("TOPLEFT", 7, -18); bg:SetPoint("BOTTOMRIGHT", -3, 3)
    f.bg = bg
    f.chrome = MetalFrame(f, 1)
    f.title = K:Text(f.chrome, 13, COL.gold)
    f.title:SetJustifyH("CENTER")
    f.title:SetHeight(20)
    f.title:SetPoint("TOPLEFT", 60, 0); f.title:SetPoint("TOPRIGHT", -60, 0)
    f.title:SetText(title or "")
    f.close = K:CloseButton(f, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -2, 1)
    f.close:SetFrameLevel(f:GetFrameLevel() + 10)
    f.content = CreateFrame("Frame", nil, f)
    f.content:SetPoint("TOPLEFT", 12, -30); f.content:SetPoint("BOTTOMRIGHT", -8, 10)
    f.content:SetFrameLevel(f:GetFrameLevel() + 1)
    function f:SetTitle(t) self.title:SetText(t or "") end
    if name then tinsert(UISpecialFrames, name) end
    f:SetScript("OnHide", function() CloseMenu() end)
    return f
end

-------------------------------------------------------------------------------
-- Letra y barra de la Suite, desde fuera (Jaiden+ y cualquier addon de medios)
--   Centinela:PonerMedios(fuente, barra)  -- rutas; nil deja la de serie
-- Los marcos de combate lo toman al momento; los textos ya creados, al recargar.
-------------------------------------------------------------------------------
local FUENTE, BARRA = K.FONT, K.BAR
local prueba
function C:PonerMedios(fuente, barra)
    -- lo que elegiste en Ajustes (o en JaidenUI+) manda sobre lo que pida un addon de medios
    local e = C.db and C.db.global.estilo
    if e then
        if (e.font or "") ~= "" then fuente = e.font end
        if (e.barra or "") ~= "" then barra = e.barra end
    end
    if fuente then
        prueba = prueba or UIParent:CreateFontString(nil, "ARTWORK")
        prueba:SetFont(FUENTE, 10)
        if not prueba:SetFont(fuente, 10) then fuente = nil end   -- archivo que no existe
    end
    K.FONT, K.BAR = fuente or FUENTE, barra or BARRA
    -- la interfaz elige sus letras al cargar (Centinela_UI/core/fonts.lua): se deja apuntada para la próxima entrada
    if C.db then C.db.global.medios = fuente and { fuente = fuente, addon = fuente:match("[Aa][Dd][Dd][Oo][Nn][Ss]\\([^\\]+)\\") } or nil end
    C:Fire("CENTINELA_MEDIOS", K.FONT, K.BAR)
end
--- Letra y barra propias de Centinela. "" quita la elección. Se guarda para todos tus personajes.
function C:PonerEstilo(t)
    local e = C.db.global.estilo or {}; C.db.global.estilo = e
    if t.font then e.font = t.font end
    if t.barra then e.barra = t.barra end
    local J = _G.JaidenPlus      -- sin elección propia vuelve lo que pida Jaiden+
    if type(J) == "table" and J.VestirCentinela then J.VestirCentinela() else C:PonerMedios() end
end

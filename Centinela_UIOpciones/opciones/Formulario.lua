--[[
    Centinela UI (ajustes) - Formulario de las páginas de las piezas propias
    Pinta controles del kit Forever de Centinela (C.Kit) dentro de un marco del centro de control, de arriba abajo,
    en una o dos columnas. Lo usa opciones/Piezas.lua:
      local b = Form:New(marco)
      b:Header(t) / b:SubHeader(t) / b:Text(t | fn) / b:Space(px) / b:SetColumns(dos)
      b:Check(texto, get, set, ayuda) / b:Slider(texto, min, max, paso, get, set) / b:Dropdown(texto, opciones, get, set)
      b:Color(texto, get, set) / b:Buttons({ {texto, fn, ancho, "red"|"dark"} }) / b:Look(d, apply, opts)
      local alto = b:Finish()          -- además deja marco.Refresh (el centro de control lo llama al mostrar la página)
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C or not C.Kit then return end
local K = C.Kit
local COL = K.COLORS
local P = addon.Piezas
local L = (P and P.L) or C.L

local Form = {}
local UIO = addon.UIOpciones or {}
addon.UIOpciones = UIO
UIO.Form = Form

local WIDTH = 620          -- ancho de la zona de contenido del centro de control
local COL_W, GAP = 300, 20 -- dos columnas

local B = {}
B.__index = B

function Form:New(parent)
    local b = setmetatable({ parent = parent, y = -2, col = 0, two = false, rowH = 0, widgets = {}, looks = {} }, B)
    return b
end

-------------------------------------------------------------------------------
-- Colocación
-------------------------------------------------------------------------------
-- Cierra la fila a medias (dos columnas con un solo control)
function B:Flush()
    if self.col > 0 then
        self.y = self.y - self.rowH
        self.col, self.rowH = 0, 0
    end
end

-- Coloca un control: a lo ancho o en la siguiente columna libre
function B:Place(w, h, wide)
    if self.two and not wide then
        w:SetPoint("TOPLEFT", self.parent, "TOPLEFT", self.col * (COL_W + GAP), self.y)
        if w.SetWidth and not w.cuiKeepWidth then w:SetWidth(COL_W) end
        self.rowH = math.max(self.rowH, h)
        self.col = self.col + 1
        if self.col >= 2 then self:Flush() end
    else
        self:Flush()
        w:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
        self.y = self.y - h
    end
    if w.Refresh then self.widgets[#self.widgets + 1] = w end
    return w
end

function B:SetColumns(on)
    self:Flush()
    self.two = on and true or false
end

function B:Space(px)
    self:Flush()
    self.y = self.y - (px or 8)
end

-------------------------------------------------------------------------------
-- Textos
-------------------------------------------------------------------------------
function B:Header(text)
    self:Flush()
    local t = K:Text(self.parent, 16, COL.gold)
    t:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y - 2)
    t:SetText(text or "")
    self.y = self.y - 26
    return t
end

function B:SubHeader(text)
    self:Flush()
    self.y = self.y - 6
    local f = CreateFrame("Frame", nil, self.parent)
    f:SetWidth(WIDTH); f:SetHeight(28)
    local t = K:Text(f, 14, COL.gold)
    t:SetPoint("BOTTOMLEFT", 0, 8)
    t:SetText(text or "")
    local d = K:Divider(f)
    d:SetPoint("BOTTOMLEFT", 0, 2); d:SetPoint("BOTTOMRIGHT", 0, 2)
    f:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    self.y = self.y - 32
    return f
end

-- texto fijo o función (se vuelve a leer en cada Refresh)
function B:Text(text, r, g, bb)
    self:Flush()
    local fs = K:Text(self.parent, 12, (r and { r, g, bb }) or COL.muted)
    fs:SetWidth(WIDTH)
    fs:SetJustifyV("TOP")
    fs:SetPoint("TOPLEFT", self.parent, "TOPLEFT", 0, self.y)
    local holder = { Refresh = function() fs:SetText(type(text) == "function" and (text() or "") or (text or "")) end }
    holder.Refresh()
    if type(text) == "function" then self.widgets[#self.widgets + 1] = holder end
    self.y = self.y - math.max(14, math.ceil(fs:GetStringHeight())) - 8
    return fs
end

-------------------------------------------------------------------------------
-- Controles
-------------------------------------------------------------------------------
function B:Check(text, get, set, tip)
    local w = K:Check(self.parent, text, get, function(v) set(v) end)
    w:SetWidth(self.two and COL_W or WIDTH)
    if tip and tip ~= "" then K:Tooltip(w, text, tip) end
    return self:Place(w, 26)
end

function B:Slider(text, min, max, step, get, set)
    local w = K:Slider(self.parent, text, min, max, step, get, set)
    w:SetWidth(self.two and (COL_W - 20) or 360)
    w.cuiKeepWidth = true
    return self:Place(w, 46)
end

function B:Dropdown(text, options, get, set)
    local w = K:Dropdown(self.parent, text, options, get, set)
    w:SetWidth(self.two and (COL_W - 20) or 300)
    w.cuiKeepWidth = true
    return self:Place(w, 50)
end

local function ColorGet(v)
    if type(v) ~= "table" then return 1, 1, 1, 1 end
    if v.r then return v.r, v.g or 1, v.b or 1, v.a or 1 end
    return v[1] or 1, v[2] or 1, v[3] or 1, v[4] or 1
end

-- guarda en el mismo formato que tenía (lista {r,g,b[,a]} o tabla {r=,g=,b=})
local function ColorMake(old, r, g, b, a)
    if type(old) == "table" and old.r then return { r = r, g = g, b = b, a = a } end
    if type(old) == "table" and old[4] == nil then return { r, g, b } end
    return { r, g, b, a }
end

function B:Color(text, get, set)
    local f = CreateFrame("Button", nil, self.parent)
    f:SetHeight(26); f:SetWidth(self.two and COL_W or WIDTH)
    local sw = CreateFrame("Frame", nil, f)
    sw:SetWidth(20); sw:SetHeight(20); sw:SetPoint("LEFT", 1, 0)
    K:Backdrop(sw, { 1, 1, 1, 1 }, { 0, 0, 0, 1 })
    local label = K:Text(f, 12)
    label:SetPoint("LEFT", sw, "RIGHT", 8, 0)
    label:SetText(text or "")
    local hl = f:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.08); hl:SetAllPoints(f)
    function f:Refresh()
        local r, g, b = ColorGet(get())
        sw.cenBackdrop:SetColors({ r, g, b, 1 })
    end
    f:SetScript("OnClick", function(self)
        local old = get()
        local r, g, b, a = ColorGet(old)
        local function Apply(restore)
            local nr, ng, nb, na
            if restore then
                nr, ng, nb, na = restore.r, restore.g, restore.b, restore.a
            else
                nr, ng, nb = ColorPickerFrame:GetColorRGB()
                na = 1 - (OpacitySliderFrame:GetValue() or 0)
            end
            set(ColorMake(old, nr, ng, nb, na))
            self:Refresh()
        end
        ColorPickerFrame.hasOpacity = type(old) == "table" and (old.a ~= nil or old[4] ~= nil)
        ColorPickerFrame.opacity = 1 - (a or 1)
        ColorPickerFrame.previousValues = { r = r, g = g, b = b, a = a }
        ColorPickerFrame.func = function() Apply() end
        ColorPickerFrame.opacityFunc = function() Apply() end
        ColorPickerFrame.cancelFunc = function(prev) Apply(prev or ColorPickerFrame.previousValues) end
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Hide()
        ShowUIPanel(ColorPickerFrame)
        ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    end)
    f:Refresh()
    return self:Place(f, 28)
end

-- { {texto, fn, ancho, estilo}, ... } en una fila
function B:Buttons(list)
    self:Flush()
    local x = 0
    for _, e in ipairs(list or {}) do
        local w = K:Button(self.parent, e[1], e[3] or 140, 24, e[4] == "red" and "red" or "dark")
        if not e[3] then w:SetWidth(math.max(110, w._text:GetStringWidth() + 40)) end
        if x > 0 and x + w:GetWidth() > WIDTH then x = 0; self.y = self.y - 30 end
        w:SetPoint("TOPLEFT", self.parent, "TOPLEFT", x, self.y)
        local fn = e[2]
        w:SetScript("OnClick", function()
            local ok, err = pcall(fn)
            if not ok then geterrorhandler()(err) end
        end)
        x = x + w:GetWidth() + 8
    end
    self.y = self.y - 32
end

-------------------------------------------------------------------------------
-- Aspecto: fuente, contorno, tamaño, textura y fondo (se pinta al final, como en la Centinela UI anterior)
-------------------------------------------------------------------------------
local function FontItems(withTheme)
    local out = {}
    if withTheme then out[1] = { value = "", text = L.CUI_FONT_THEME } end
    local Media = P and P.Media
    for _, n in ipairs(Media and Media:List("font") or {}) do out[#out + 1] = { value = n, text = n } end
    return out
end
local function TextureItems()
    local out = {}
    local Media = P and P.Media
    for _, n in ipairs(Media and Media:List("statusbar") or {}) do out[#out + 1] = { value = n, text = n } end
    return out
end
local OUTLINES = function()
    return { { value = "", text = L.CUI_OUTLINE_NONE }, { value = "OUTLINE", text = L.CUI_OUTLINE_THIN },
             { value = "THICKOUTLINE", text = L.CUI_OUTLINE_THICK } }
end

function B:Look(d, apply, opts)
    self.looks[#self.looks + 1] = { d = d, apply = apply, opts = opts or {} }
end

local function DrawLook(self, lk)
    local d, o = lk.d, lk.opts
    local function G(k, def) return function() local v = d()[k]; if v == nil then return def end return v end end
    local function W(k) return function(v) d()[k] = v; lk.apply() end end
    self:SubHeader(o.title or L.CUI_LOOK)
    self:SetColumns(true)
    self:Dropdown(L.CUI_FONT, function() return FontItems(o.themeFont) end, G("font", ""), W("font"))
    self:Dropdown(L.CUI_OUTLINE, OUTLINES, G("outline", ""), W("outline"))
    if o.size then self:Slider(L.CUI_FONT_SIZE, 6, 30, 1, G("fontSize", 11), W("fontSize")) end
    if o.texture then self:Dropdown(L.CUI_TEXTURE, TextureItems, G(o.texture), W(o.texture)) end
    if o.bg then self:Slider(L.CUI_BG_ALPHA, 0, 1, 0.05, G("bgAlpha", 1), W("bgAlpha")) end
    self:SetColumns(false)
end

-------------------------------------------------------------------------------
-- Cierre
-------------------------------------------------------------------------------
function B:Refresh()
    for _, w in ipairs(self.widgets) do
        local ok, err = pcall(w.Refresh, w)
        if not ok then geterrorhandler()(err) end
    end
end

function B:Finish()
    for _, lk in ipairs(self.looks) do DrawLook(self, lk) end
    self.looks = {}
    self:Flush()
    local b = self
    self.parent.Refresh = function() b:Refresh() end
    local h = -self.y + 8
    self.parent:SetHeight(h)
    return h
end

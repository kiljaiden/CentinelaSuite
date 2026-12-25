--[[
    Centinela Suite 6 - Centro de control (/cen) con diseño Forever
      Barra lateral: logo, buscador (páginas y opciones), una entrada por addon registrado con sus páginas.
      Cabecera: ruta y título. Pie: «Modo edición», «Recargar», «Cerrar» y la dedicatoria.
    API de páginas (O, dentro de pages(O) de cada addon):
      O:Page{ key, title, icon, parent? } / O:Section / O:Toggle / O:Slider / O:Select / O:Color / O:Button / O:Custom / O:Text
    Las páginas se construyen bajo demanda: pages(O) se llama la primera vez que se abre el centro.
]]
local C = Centinela
local K = C.Kit
local L = C.L
local COL = K.COLORS

local Ctl = { pages = {}, built = false }
C.Control = Ctl

local W, H = 920, 620
local SIDEBAR_W = 212
local CONTENT_W = 620

-------------------------------------------------------------------------------
-- API de páginas
-------------------------------------------------------------------------------
local OMeta = {}
OMeta.__index = OMeta

local function PageId(def, key) return def.key .. "/" .. tostring(key) end

local function GetPage(o, key)
    local p = Ctl.pages[PageId(o.def, key)]
    if not p then
        -- página no declarada: se crea con su clave como título
        o:Page{ key = key, title = tostring(key) }
        p = Ctl.pages[PageId(o.def, key)]
    end
    return p
end

local function Add(o, pageKey, item)
    local p = GetPage(o, pageKey)
    item.page = p
    p.items[#p.items + 1] = item
    if p.frame then p.dirty = true end
    return item
end

function OMeta:Page(spec)
    spec = spec or {}
    local def = self.def
    local key = spec.key or spec[1]
    if not key then return end
    local id = PageId(def, key)
    local p = Ctl.pages[id]
    if not p then
        p = { id = id, key = key, def = def, items = {}, children = {} }
        Ctl.pages[id] = p
        def._pages = def._pages or {}
        if spec.parent then
            local parent = Ctl.pages[PageId(def, spec.parent)]
            if parent then
                p.parent = parent
                parent.children[#parent.children + 1] = p
            else
                def._pages[#def._pages + 1] = p
            end
        else
            def._pages[#def._pages + 1] = p
        end
    end
    p.title = spec.title or p.title or tostring(key)
    p.icon = spec.icon or p.icon
    p.desc = spec.desc or p.desc
    return key
end

function OMeta:Section(pageKey, title)
    return Add(self, pageKey, { kind = "section", text = title })
end

function OMeta:Text(pageKey, text)
    return Add(self, pageKey, { kind = "text", text = text })
end

function OMeta:Toggle(pageKey, text, path, help)
    return Add(self, pageKey, { kind = "toggle", text = text, path = path, help = help })
end

function OMeta:Slider(pageKey, text, path, min, max, step)
    return Add(self, pageKey, { kind = "slider", text = text, path = path, min = min or 0, max = max or 1, step = step or 1 })
end

function OMeta:Select(pageKey, text, path, options)
    return Add(self, pageKey, { kind = "select", text = text, path = path, options = options })
end

function OMeta:Color(pageKey, text, path)
    return Add(self, pageKey, { kind = "color", text = text, path = path })
end

function OMeta:Button(pageKey, text, fn)
    return Add(self, pageKey, { kind = "button", text = text, fn = fn })
end

function OMeta:Custom(pageKey, fn)
    return Add(self, pageKey, { kind = "custom", fn = fn })
end

-- Lectura y escritura de una opción
local function Accessors(item)
    local def, path = item.page.def, item.path
    if type(path) == "table" then
        local set = path.set
        return path.get, function(v)
            if set then set(v) end
            C:Fire("CENTINELA_OPTION_CHANGED", def.key, nil, v)
        end, true
    end
    local _, ok = C:GetPath(path)
    local get = function() return (C:GetPath(path)) end
    local set = function(v)
        C:SetPath(path, v)
        if def.onChange then
            local okc, err = pcall(def.onChange, path, v)
            if not okc then geterrorhandler()(err) end
        end
        C:Fire("CENTINELA_OPTION_CHANGED", def.key, path, v)
    end
    return get, set, ok
end

-------------------------------------------------------------------------------
-- Construcción de las páginas de cada addon
-------------------------------------------------------------------------------
local function BuildAddon(def)
    if def._built or type(def.pages) ~= "function" then return end
    def._built = true
    local O = setmetatable({ def = def }, OMeta)
    local ok, err = pcall(def.pages, O)
    if not ok then geterrorhandler()(err) end
end

local function EnsureBuilt()
    Ctl.built = true
    for _, def in ipairs(C.addonList) do BuildAddon(def) end
end

function Ctl:OnAddonRegistered(def)
    if not self.built then return end
    BuildAddon(def)
    if self.frame and self.frame:IsShown() then self:RefreshNav() end
end

local function FirstPage(def)
    BuildAddon(def)
    return def._pages and def._pages[1]
end

-------------------------------------------------------------------------------
-- Controles de una página
-------------------------------------------------------------------------------
local function ColorGet(v)
    if type(v) ~= "table" then return 1, 1, 1, 1 end
    if v.r then return v.r, v.g or 1, v.b or 1, v.a or 1 end
    return v[1] or 1, v[2] or 1, v[3] or 1, v[4] or 1
end

local function ColorMake(old, r, g, b, a)
    if type(old) == "table" and old[1] and not old.r then return { r, g, b, a } end
    return { r = r, g = g, b = b, a = a }
end

local function MakeColor(parent, item)
    local get, set = Accessors(item)
    local f = CreateFrame("Button", nil, parent)
    f:SetHeight(26); f:SetWidth(300)
    local sw = CreateFrame("Frame", nil, f)
    sw:SetWidth(20); sw:SetHeight(20); sw:SetPoint("LEFT", 1, 0)
    K:Backdrop(sw, { 1, 1, 1, 1 }, { 0, 0, 0, 1 })
    local label = K:Text(f, 12)
    label:SetPoint("LEFT", sw, "RIGHT", 8, 0)
    label:SetText(item.text or "")
    local hl = f:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(C.WHITE); hl:SetVertexColor(1, 0.82, 0, 0.08); hl:SetAllPoints(f)
    function f:Refresh()
        local r, g, b = ColorGet(get and get())
        sw.cenBackdrop:SetColors({ r, g, b, 1 })
    end
    function f:SetEnabled(on)
        if on then self:Enable() else self:Disable() end
        local c = on and COL.text or COL.muted
        label:SetTextColor(c[1], c[2], c[3])
    end
    f:SetScript("OnClick", function(self)
        local old = get and get()
        local r, g, b, a = ColorGet(old)
        local function Apply(restore)
            local nr, ng, nb, na
            if restore then nr, ng, nb, na = restore.r, restore.g, restore.b, restore.a
            else
                nr, ng, nb = ColorPickerFrame:GetColorRGB()
                na = 1 - (OpacitySliderFrame:GetValue() or 0)
            end
            set(ColorMake(old, nr, ng, nb, na))
            self:Refresh()
        end
        ColorPickerFrame.hasOpacity = true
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
    return f
end

local function MakeWidget(parent, item)
    local kind = item.kind
    if kind == "toggle" then
        local get, set, ok = Accessors(item)
        local w = K:Check(parent, item.text, get, set)
        w:SetWidth(CONTENT_W)
        if item.help then K:Tooltip(w, item.text, item.help) end
        if not ok then w:SetEnabled(false) end
        return w, 26
    elseif kind == "slider" then
        local get, set, ok = Accessors(item)
        local w = K:Slider(parent, item.text, item.min, item.max, item.step, get, set)
        w:SetWidth(360)
        if not ok then w:SetEnabled(false) end
        return w, 46
    elseif kind == "select" then
        local get, set, ok = Accessors(item)
        local w = K:Dropdown(parent, item.text, item.options, get, set)
        w:SetWidth(300)
        if not ok then w:SetEnabled(false) end
        return w, 50
    elseif kind == "color" then
        local w = MakeColor(parent, item)
        local _, _, ok = Accessors(item)
        if not ok then w:SetEnabled(false) end
        return w, 28
    elseif kind == "button" then
        local b = K:Button(parent, item.text, 100, 24, "dark")
        b:SetWidth(math.max(110, b._text:GetStringWidth() + 40))
        b:SetScript("OnClick", function()
            local okc, err = pcall(item.fn)
            if not okc then geterrorhandler()(err) end
        end)
        return b, 32
    elseif kind == "text" then
        local fs = K:Text(parent, 12, COL.muted)
        fs:SetWidth(CONTENT_W)
        fs:SetJustifyV("TOP")
        fs:SetText(item.text or "")
        return fs, math.ceil(fs:GetStringHeight()) + 8
    elseif kind == "section" then
        local f = CreateFrame("Frame", nil, parent)
        f:SetWidth(CONTENT_W); f:SetHeight(30)
        local t = K:Text(f, 14, COL.gold)
        t:SetPoint("BOTTOMLEFT", 0, 8)
        t:SetText(item.text or "")
        local d = K:Divider(f)
        d:SetPoint("BOTTOMLEFT", 0, 2); d:SetPoint("BOTTOMRIGHT", 0, 2)
        return f, 34
    elseif kind == "custom" then
        local f = CreateFrame("Frame", nil, parent)
        f:SetWidth(CONTENT_W); f:SetHeight(100)
        local ok, h = pcall(item.fn, f)
        if not ok then geterrorhandler()(h); h = 20 end
        h = tonumber(h) or f:GetHeight() or 100
        f:SetHeight(h)
        return f, h + 6
    end
end

local function RenderPage(p, parent)
    if p.frame and not p.dirty then return p.frame end
    if p.frame then p.frame:Hide() end
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", 0, 0)
    f:SetWidth(CONTENT_W)
    p.frame, p.dirty, p.widgets = f, nil, {}
    local y, lineX, lineH, prevKind = -4, 0, 0, nil
    for i, item in ipairs(p.items) do
        local w, h = MakeWidget(f, item)
        if w then
            item.widget = w
            if item.kind == "section" and i > 1 then y = y - 8 end
            if item.kind == "button" and prevKind == "button" and lineX + w:GetWidth() <= CONTENT_W then
                w:SetPoint("TOPLEFT", f, "TOPLEFT", lineX, y + lineH)
                lineX = lineX + w:GetWidth() + 8
            else
                w:SetPoint("TOPLEFT", f, "TOPLEFT", 0, y)
                lineX, lineH = w:GetWidth() + 8, h
                y = y - h
            end
            prevKind = item.kind
            if w.Refresh then p.widgets[#p.widgets + 1] = w end
        end
    end
    if #p.items == 0 and #p.children > 0 then
        -- página solo con subpáginas: accesos
        local t = K:Text(f, 12, COL.muted)
        t:SetPoint("TOPLEFT", 0, y)
        t:SetText(L.CC_SUBPAGES)
        y = y - 24
        for _, child in ipairs(p.children) do
            local b = K:Button(f, child.title, 220, 26, "dark")
            b:SetPoint("TOPLEFT", 0, y)
            b:SetScript("OnClick", function() Ctl:Select(child) end)
            y = y - 32
        end
    end
    p.height = -y + 10
    f:SetHeight(p.height)
    return f
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local function NavRow(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(22)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints(b)
    b.bg:Hide()
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetWidth(16); b.icon:SetHeight(16)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.text = K:Text(b, 12)
    b.text:SetPoint("RIGHT", -6, 0)
    b:SetScript("OnEnter", function(self) self.over = true; Ctl:PaintRow(self) end)
    b:SetScript("OnLeave", function(self) self.over = nil; Ctl:PaintRow(self) end)
    b:SetScript("OnClick", function(self)
        PlaySound("igMainMenuOptionCheckBoxOn")
        if self.kind == "header" then
            local def = self.def
            local first = FirstPage(def)
            if Ctl.current and Ctl.current.def == def then
                def._collapsed = not def._collapsed
                Ctl:RefreshNav()
            else
                def._collapsed = nil
                if first then Ctl:Select(first) end
            end
        elseif self.page then
            Ctl:Select(self.page)
        end
    end)
    return b
end

function Ctl:PaintRow(b)
    if b.kind == "header" then
        K:Atlas(b.bg, "options_categoryheader_1")
        b.bg:SetVertexColor(1, 1, 1, 1)
        b.bg:Show()
        local c = b.over and { 1, 1, 1 } or COL.gold
        b.text:SetTextColor(c[1], c[2], c[3])
        return
    end
    local sel = self.current == b.page
    if sel then K:Atlas(b.bg, "options_list_active"); b.bg:Show()
    elseif b.over then K:Atlas(b.bg, "options_list_hover"); b.bg:Show()
    else b.bg:Hide() end
    if sel then b.text:SetTextColor(1, 1, 1) else b.text:SetTextColor(1, 0.82, 0) end
end

local function IsOpenBranch(p)
    local cur = Ctl.current
    while cur do
        if cur == p then return true end
        cur = cur.parent
    end
    return false
end

function Ctl:RefreshNav()
    local nav = self.nav
    if not nav then return end
    self.rows = self.rows or {}
    local n, y = 0, -2
    local width = SIDEBAR_W - 24
    local function Row()
        n = n + 1
        local r = self.rows[n]
        if not r then r = NavRow(nav.child); self.rows[n] = r end
        r:ClearAllPoints()
        r:SetWidth(width)
        r:Show()
        return r
    end
    local function AddPages(list, depth)
        for _, p in ipairs(list or {}) do
            local r = Row()
            r.kind, r.page, r.def = "page", p, p.def
            r:SetHeight(21)
            r:SetPoint("TOPLEFT", nav.child, "TOPLEFT", 0, y)
            r.icon:Hide()
            r.text:SetPoint("LEFT", 14 + depth * 12, 0)
            local mark = ""
            if #p.children > 0 then mark = IsOpenBranch(p) and "  |cff8a7a5a-|r" or "  |cff8a7a5a+|r" end
            r.text:SetText(p.title .. mark)
            self:PaintRow(r)
            y = y - 21
            if #p.children > 0 and IsOpenBranch(p) then AddPages(p.children, depth + 1) end
        end
    end
    for _, def in ipairs(C.addonList) do
        if def._pages and #def._pages > 0 then
            local r = Row()
            r.kind, r.page, r.def = "header", nil, def
            r:SetHeight(30)
            r:SetPoint("TOPLEFT", nav.child, "TOPLEFT", 0, y - 2)
            r.icon:SetTexture(C.IconPath(def.icon))
            r.icon:ClearAllPoints(); r.icon:SetPoint("LEFT", 10, 0); r.icon:Show()
            r.text:SetPoint("LEFT", 32, 0)
            r.text:SetText(def.title)
            self:PaintRow(r)
            y = y - 34
            local open = not def._collapsed and (def.key == "suite" or (self.current and self.current.def == def) or def._expanded)
            if open then AddPages(def._pages, 0) end
            y = y - 4
        end
    end
    for i = n + 1, #self.rows do self.rows[i]:Hide() end
    nav:SetChildHeight(-y + 4)
end

local function Crumb(p)
    local parts = { p.title }
    local cur = p.parent
    while cur do table.insert(parts, 1, cur.title); cur = cur.parent end
    table.insert(parts, 1, p.def.title)
    return table.concat(parts, "  |cff8a7a5a»|r  ")
end

function Ctl:ShowPage(p)
    local child = self.scroll.child
    if self.results then self.results:Hide() end
    for _, other in pairs(Ctl.pages) do if other.frame and other ~= p then other.frame:Hide() end end
    local f = RenderPage(p, child)
    f:Show()
    for _, w in ipairs(p.widgets or {}) do
        local ok, err = pcall(w.Refresh, w)
        if not ok then geterrorhandler()(err) end
    end
    self.scroll:SetChildHeight(p.height or 100)
    self.scroll:ScrollToTop()
    self.crumb:SetText(Crumb(p))
    self.title:SetText(p.title)
    self.icon:SetTexture(C.IconPath(p.icon or p.def.icon))
end

function Ctl:Select(p)
    if not p then return end
    if self.search and self.search:GetText() ~= "" then
        self.search:SetText("")
        self.search:ClearFocus()
    end
    self.current = p
    p.def._collapsed = nil
    self:RefreshNav()
    self:ShowPage(p)
end

-- Vuelve a leer los valores de la página abierta (tras cambiar de perfil)
function Ctl:RefreshCurrent()
    if self.frame and self.frame:IsShown() and self.current and not (self.results and self.results:IsShown()) then
        self:ShowPage(self.current)
    end
end
C:Listen("CENTINELA_PROFILE_CHANGED", function() Ctl:RefreshCurrent() end)

-------------------------------------------------------------------------------
-- Buscador: páginas y opciones
-------------------------------------------------------------------------------
local function Plain(s)
    s = tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    return s:lower()
end

function Ctl:Search(q)
    q = Plain(strtrim(q or ""))
    if #q < 2 then
        if self.results then self.results:Hide() end
        if self.current then self:ShowPage(self.current) end
        return
    end
    EnsureBuilt()
    local found = {}
    for _, def in ipairs(C.addonList) do
        local function Walk(list)
            for _, p in ipairs(list or {}) do
                if Plain(p.title):find(q, 1, true) then found[#found + 1] = { page = p, text = p.title, isPage = true } end
                for _, item in ipairs(p.items) do
                    if item.text and item.kind ~= "section" and item.kind ~= "text" and Plain(item.text):find(q, 1, true) then
                        found[#found + 1] = { page = p, text = item.text, item = item }
                    end
                end
                Walk(p.children)
            end
        end
        Walk(def._pages)
    end
    for _, p in pairs(Ctl.pages) do if p.frame then p.frame:Hide() end end
    local r = self.results
    if not r then
        r = CreateFrame("Frame", nil, self.scroll.child)
        r:SetPoint("TOPLEFT")
        r:SetWidth(CONTENT_W)
        r.rows = {}
        r.empty = K:Text(r, 12, COL.muted)
        r.empty:SetPoint("TOPLEFT", 0, -6)
        self.results = r
    end
    for _, row in ipairs(r.rows) do row:Hide() end
    local y = -2
    for i = 1, math.min(#found, 80) do
        local e = found[i]
        local row = r.rows[i]
        if not row then
            row = CreateFrame("Button", nil, r)
            row:SetHeight(36); row:SetWidth(CONTENT_W)
            row.hl = row:CreateTexture(nil, "HIGHLIGHT")
            K:Atlas(row.hl, "options_list_hover"); row.hl:SetAllPoints(row)
            row.title = K:Text(row, 13, COL.gold)
            row.title:SetPoint("TOPLEFT", 8, -4)
            row.path = K:Text(row, 11, COL.muted)
            row.path:SetPoint("TOPLEFT", 8, -20)
            row:SetScript("OnClick", function(self)
                local target = self.entry
                Ctl:Select(target.page)
                if target.item and target.item.widget then Ctl:Flash(target.item.widget) end
            end)
            r.rows[i] = row
        end
        row.entry = e
        row:SetPoint("TOPLEFT", 0, y)
        row.title:SetText(e.text)
        row.path:SetText(e.isPage and (Crumb(e.page) .. "  (" .. L.CC_PAGE .. ")") or Crumb(e.page))
        row:Show()
        y = y - 38
    end
    if #found == 0 then r.empty:SetText(L.CC_NO_RESULTS); r.empty:Show() else r.empty:Hide() end
    r:SetHeight(-y + 10)
    r:Show()
    self.scroll:SetChildHeight(-y + 10)
    self.scroll:ScrollToTop()
    self.crumb:SetText(L.CC_SEARCH)
    self.title:SetText(string.format(L.CC_RESULTS, #found))
    self.icon:SetTexture("Interface\\Icons\\INV_Misc_Spyglass_02")
end

-- Destello sobre la opción encontrada
function Ctl:Flash(w)
    local hl = self.flash
    if not hl then
        hl = CreateFrame("Frame", nil, self.scroll.child)
        hl.t = hl:CreateTexture(nil, "OVERLAY")
        hl.t:SetTexture(C.WHITE); hl.t:SetVertexColor(1, 0.82, 0, 0.18); hl.t:SetAllPoints(hl)
        self.flash = hl
    end
    hl:ClearAllPoints()
    hl:SetPoint("TOPLEFT", w, "TOPLEFT", -4, 2)
    hl:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", 4, -2)
    hl:SetFrameLevel(w:GetFrameLevel() + 5)
    hl:SetAlpha(1); hl:Show()
    -- desplaza hasta la opción
    local top = self.scroll.child:GetTop()
    local wt = w:GetTop()
    if top and wt then
        local off = math.max(0, top - wt - 40)
        self.scroll.bar:SetValue(off)
    end
    local n = 0
    if hl.ticker then hl.ticker:Cancel() end
    hl.ticker = C:Ticker(0.05, function(h)
        n = n + 1
        hl:SetAlpha(1 - n / 30)
        if n >= 30 then hl:Hide(); h:Cancel() end
    end)
end

-------------------------------------------------------------------------------
-- Montaje de la ventana
-------------------------------------------------------------------------------
function Ctl:Build()
    if self.frame then return self.frame end
    local f = K:Window("CentinelaControlFrame", W, H, C.TITLE)
    f:SetFrameStrata("DIALOG")
    self.frame = f
    local content = f.content

    -- barra lateral
    local side = CreateFrame("Frame", nil, content)
    side:SetPoint("TOPLEFT", 0, 0)
    side:SetPoint("BOTTOMLEFT", 0, 42)
    side:SetWidth(SIDEBAR_W)
    K:Backdrop(side, { 0.03, 0.028, 0.026, 0.85 }, { COL.bronze[1], COL.bronze[2], COL.bronze[3], 0.25 })
    local logo = side:CreateTexture(nil, "ARTWORK")
    logo:SetTexture(C.LOGO)
    logo:SetWidth(52); logo:SetHeight(52)
    logo:SetPoint("TOPLEFT", 10, -8)
    local name = K:Text(side, 18, COL.gold)
    name:SetPoint("TOPLEFT", logo, "TOPRIGHT", 8, -8)
    name:SetText("Centinela")
    local ver = K:Text(side, 11, COL.muted)
    ver:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -4)
    ver:SetText("Suite " .. C.VERSION)

    local search = K:EditBox(side, SIDEBAR_W - 20, 24)
    search:SetPoint("TOPLEFT", 10, -70)
    search:SetTextInsets(24, 20, 0, 0)
    local glass = search:CreateTexture(nil, "OVERLAY")
    K:Atlas(glass, "common-search-magnifyingglass")
    glass:SetWidth(12); glass:SetHeight(12)
    glass:SetPoint("LEFT", 8, 0)
    local hint = K:Text(search, 11, COL.muted)
    hint:SetPoint("LEFT", 24, 0)
    hint:SetText(L.CC_SEARCH_HINT)
    local clear = CreateFrame("Button", nil, search)
    clear:SetWidth(14); clear:SetHeight(14); clear:SetPoint("RIGHT", -6, 0)
    local ct = clear:CreateTexture(nil, "ARTWORK"); K:Atlas(ct, "common-search-clearbutton"); ct:SetAllPoints(clear)
    clear:SetScript("OnClick", function() search:SetText(""); search:ClearFocus() end)
    clear:Hide()
    search:SetScript("OnTextChanged", function(selfBox)
        local t = selfBox:GetText() or ""
        if t == "" then hint:Show(); clear:Hide() else hint:Hide(); clear:Show() end
        Ctl:Search(t)
    end)
    search:HookScript("OnEditFocusGained", function() hint:Hide() end)
    search:HookScript("OnEditFocusLost", function(selfBox) if (selfBox:GetText() or "") == "" then hint:Show() end end)
    self.search = search

    local nav = K:Scroll(side)
    nav:SetPoint("TOPLEFT", 6, -102)
    nav:SetPoint("BOTTOMRIGHT", -2, 6)
    self.nav = nav

    -- zona principal
    local main = CreateFrame("Frame", nil, content)
    main:SetPoint("TOPLEFT", side, "TOPRIGHT", 14, 0)
    main:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -4, 42)
    local icon = main:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(36); icon:SetHeight(36)
    icon:SetPoint("TOPLEFT", 0, -6)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    self.icon = icon
    local crumb = K:Text(main, 11, COL.muted)
    crumb:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 0)
    crumb:SetPoint("RIGHT", main, "RIGHT", -4, 0)
    self.crumb = crumb
    local title = K:Text(main, 20, COL.gold)
    title:SetPoint("TOPLEFT", crumb, "BOTTOMLEFT", 0, -3)
    self.title = title
    local div = K:Divider(main)
    div:SetPoint("TOPLEFT", 0, -50); div:SetPoint("TOPRIGHT", 0, -50)
    local scroll = K:Scroll(main)
    scroll:SetPoint("TOPLEFT", 0, -58)
    scroll:SetPoint("BOTTOMRIGHT", 0, 0)
    self.scroll = scroll

    -- pie
    local foot = CreateFrame("Frame", nil, content)
    foot:SetPoint("BOTTOMLEFT", 0, 0); foot:SetPoint("BOTTOMRIGHT", -4, 0)
    foot:SetHeight(36)
    local fdiv = K:Divider(foot)
    fdiv:SetPoint("TOPLEFT", 0, -1); fdiv:SetPoint("TOPRIGHT", 0, -1)
    local ded = K:Text(foot, 11, COL.muted)
    ded:SetPoint("LEFT", 6, -2)
    ded:SetText(C.AUTHOR)
    local close = K:Button(foot, L.CC_CLOSE, 100, 26, "red")
    close:SetPoint("RIGHT", 0, -2)
    close:SetScript("OnClick", function() f:Hide() end)
    local reload = K:Button(foot, L.CC_RELOAD, 110, 26, "dark")
    reload:SetPoint("RIGHT", close, "LEFT", -8, 0)
    reload:SetScript("OnClick", function() C:Reload() end)
    local edit = K:Button(foot, L.CC_EDITMODE, 130, 26, "dark")
    edit:SetPoint("RIGHT", reload, "LEFT", -8, 0)
    edit:SetScript("OnClick", function() C.EditMode:Toggle(true) end)

    f:SetScript("OnShow", function() Ctl:ApplyScale() end)
    return f
end

function Ctl:ApplyScale()
    if not self.frame then return end
    local s = (C.db and C.db.global.controlScale) or 1
    self.frame:SetScale(math.max(0.6, math.min(1.5, s)))
end

-- C:Open(addonKey?, pagina?)
function C:Open(addonKey, pageKey)
    EnsureBuilt()
    local f = Ctl:Build()
    local p
    if addonKey then
        local def = C.addons[addonKey]
        if def then
            BuildAddon(def)
            if pageKey then p = Ctl.pages[PageId(def, pageKey)] end
            p = p or FirstPage(def)
        end
    end
    p = p or Ctl.current or Ctl.pages["suite/inicio"]
    if not p then
        for _, def in ipairs(C.addonList) do p = FirstPage(def); if p then break end end
    end
    f:Show()
    f:Raise()
    if p then Ctl:Select(p) else Ctl:RefreshNav() end
end

function C:CloseControl()
    if Ctl.frame then Ctl.frame:Hide() end
end

function C:ToggleControl()
    if Ctl.frame and Ctl.frame:IsShown() then Ctl.frame:Hide() else C:Open() end
end

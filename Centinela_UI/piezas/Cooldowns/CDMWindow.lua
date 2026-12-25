--[[
    Centinela - Ventana del gestor de reutilizaciones (/cen gestor)
      Barra lateral: TUS BARRAS (Cooldowns, Utilidad, Beneficios, Perjuicios) + Aspecto, Distribucion,
      Barra de lanzamiento y General. Guia de primeros pasos la primera vez.
      En cada fila: marcar hechizos de una lista, buscar beneficios/perjuicios o arrastrarlos desde el libro.
    Mientras la ventana esta abierta, el bloque real se ve en pantalla con datos de ejemplo.
]]
local C = Centinela_UI.Piezas
local CreateFrame, GetSpellTexture, GetSpellName = C.API.CreateFrame, C.API.GetSpellTexture, C.API.GetSpellName
local L = C.L

local W = { pages = {}, targets = {} }
C.CDMWindow = W

local WHITE = "Interface\\Buttons\\WHITE8X8"
local WIN_W, WIN_H, SIDE_W, HEADER_H, FOOTER_H = 1040, 740, 200, 52, 26
local SCALE_MIN, SCALE_MAX = 0.7, 2.0
local frame, content, sideButtons = nil, nil, {}

local function db() return C.db.cdm end
local function M() return C.CDM end
-- (2.5.1) mismo diseno que el resto del addon: acento cian de Core/Skin.lua salvo que se elija otro color
local S = C.Skin
local function Accent()
    local k = db().windowAccent
    if k == nil or k == "skin" then return S.C.accent end
    return M().ColorOf(k, S.C.accent)
end

-------------------------------------------------------------------------------
-- Piezas de la interfaz (estilo plano con color de acento)
-------------------------------------------------------------------------------
-- Los grises neutros se pasan a los tonos azulados de la consola (fondo, panel, tarjeta y bordes)
local function Tone(r, g, b)
    if math.abs(r - g) > 0.03 or math.abs(g - b) > 0.03 then return r, g, b end   -- color de verdad: se respeta
    local c
    if r < 0.065 then c = S.C.bg elseif r < 0.09 then c = S.C.panel elseif r < 0.16 then c = S.C.card2 else c = S.C.border2 end
    return c[1], c[2], c[3]
end
local function Flat(f, r, g, b, a, br, bg, bb, ba)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    r, g, b = Tone(r, g, b)
    f:SetBackdropColor(r, g, b, a)
    br, bg, bb = br or 0.2, bg or 0.21, bb or 0.24
    if br > 0.01 or bg > 0.01 or bb > 0.01 then br, bg, bb = Tone(br, bg, bb) end
    f:SetBackdropBorderColor(br, bg, bb, ba or 1)
end

local function Text(parent, text, size, r, g, b, font)
    local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    if size then C.Media:SetFont(fs, "Friz Quadrata TT", size, "") end
    fs:SetText(text or "")
    if r then fs:SetTextColor(r, g, b) end
    fs:SetJustifyH("LEFT")
    return fs
end

local function Button(parent, text, w, h, onClick, kind)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(w); b:SetHeight(h or 22)
    local a = Accent()
    if kind == "accent" then Flat(b, a[1] * 0.3, a[2] * 0.3, a[3] * 0.3, 0.9, a[1], a[2], a[3], 1)
    elseif kind == "danger" then Flat(b, 0.45, 0.1, 0.1, 0.9, 0.8, 0.25, 0.25, 1)
    else Flat(b, 0.12, 0.12, 0.14, 0.95, 0.28, 0.29, 0.32, 1) end
    b.text = Text(b, text, 11)
    b.text:SetPoint("CENTER", 0, 0)
    b.text:SetJustifyH("CENTER")
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", 1, -1); hl:SetPoint("BOTTOMRIGHT", -1, 1)
    C.SetColor(hl, 1, 1, 1, 0.08)
    b:SetScript("OnClick", onClick)
    b.SetLabel = function(self, t) self.text:SetText(t) end
    return b
end

-- Casilla plana: get() / set(v)
local function Check(parent, label, get, set, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(18)
    local box = CreateFrame("Frame", nil, b)
    box:SetWidth(14); box:SetHeight(14); box:SetPoint("LEFT", 0, 0)
    Flat(box, 0.08, 0.08, 0.1, 1, 0.4, 0.4, 0.44, 1)
    local fill = box:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 2, -2); fill:SetPoint("BOTTOMRIGHT", -2, 2)
    fill:SetTexture(WHITE)
    local fs = Text(b, label, 12)
    fs:SetPoint("LEFT", box, "RIGHT", 7, 0)
    b:SetWidth(fs:GetStringWidth() + 24)
    local function upd()
        local a = Accent()
        if get() then fill:SetVertexColor(a[1], a[2], a[3], 1); fill:Show() else fill:Hide() end
    end
    b:SetScript("OnClick", function() set(not get()); upd() end)
    if tip then
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(label, 1, 1, 1)
            GameTooltip:AddLine(tip, 0.8, 0.8, 0.8, true); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    upd()
    b.Refresh = upd
    return b
end

-- Control segmentado: items = { {value, text}, ... }
local function Segmented(parent, items, get, set, segW)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetHeight(22); holder:SetWidth(#items * segW)
    local buttons = {}
    local function upd()
        local a = Accent()
        for _, b in ipairs(buttons) do
            if get() == b.value then
                b:SetBackdropColor(a[1] * 0.85, a[2] * 0.85, a[3] * 0.85, 1); b.text:SetTextColor(1, 1, 1)
            else
                b:SetBackdropColor(0.1, 0.1, 0.12, 1); b.text:SetTextColor(0.75, 0.75, 0.78)
            end
        end
    end
    for i, it in ipairs(items) do
        local b = Button(holder, it[2], segW, 22, function() set(it[1]); upd() end)
        b.value = it[1]
        b:SetPoint("LEFT", (i - 1) * segW, 0)
        buttons[i] = b
    end
    upd()
    holder.Refresh = upd
    return holder
end

-- Muestras de color: get() -> clave o tabla o "default"; set(v)
local function Swatches(parent, get, set, allowDefault)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetHeight(22)
    local x = 0
    local boxes = {}
    local label = Text(holder, "", 11, 0.75, 0.75, 0.78)
    local function name(v)
        if v == "default" or v == nil then return L.CDMW_DEFAULT end
        if type(v) == "table" then return L.CDMW_CUSTOM end
        return L["CDMW_COLOR_" .. v] or v
    end
    local function upd()
        local cur = get()
        for _, b in ipairs(boxes) do
            local sel = (b.value == cur) or (b.value == "custom" and type(cur) == "table") or (b.value == "default" and (cur == nil or cur == "default"))
            if sel then b:SetBackdropBorderColor(1, 1, 1, 1) else b:SetBackdropBorderColor(0, 0, 0, 1) end
        end
        label:SetText(name(cur))
    end
    local function add(value, r, g, b2)
        local b = CreateFrame("Button", nil, holder)
        b:SetWidth(20); b:SetHeight(20)
        Flat(b, r, g, b2, 1, 0, 0, 0, 1)
        b:SetPoint("LEFT", x, 0)
        x = x + 24
        b.value = value
        b:SetScript("OnClick", function()
            if value == "custom" then
                local cur = get()
                local c = type(cur) == "table" and cur or M().ColorOf(cur, { 1, 1, 1 })
                local cp = ColorPickerFrame
                cp:Hide(); cp.func, cp.cancelFunc = nil, nil
                cp.hasOpacity = false
                cp.previousValues = { c[1], c[2], c[3] }
                cp:SetColorRGB(c[1], c[2], c[3])
                cp.func = function() local nr, ng, nb = cp:GetColorRGB(); set({ nr, ng, nb }); upd() end
                cp.cancelFunc = function(prev) prev = prev or cp.previousValues; set({ prev[1], prev[2], prev[3] }); upd() end
                cp:SetFrameStrata("FULLSCREEN_DIALOG")
                ShowUIPanel(cp)
            else
                set(value); upd()
            end
        end)
        boxes[#boxes + 1] = b
        return b
    end
    if allowDefault then
        local d = add("default", 0.15, 0.15, 0.17)
        local t = d:CreateTexture(nil, "OVERLAY"); t:SetPoint("TOPLEFT", 3, -3); t:SetPoint("BOTTOMRIGHT", -3, 3)
        t:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    end
    for _, key in ipairs(M().SWATCH_ORDER) do
        local c = M().SWATCHES[key]
        add(key, c[1], c[2], c[3])
    end
    local cust = add("custom", 0.2, 0.2, 0.22)
    local t = cust:CreateTexture(nil, "OVERLAY"); t:SetPoint("TOPLEFT", 2, -2); t:SetPoint("BOTTOMRIGHT", -2, 2)
    t:SetTexture("Interface\\Icons\\INV_Misc_Gem_Variety_02"); t:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    label:SetPoint("LEFT", x + 6, 0)
    holder:SetWidth(x + 120)
    upd()
    holder.Refresh = upd
    return holder
end

local sliderCount = 0
local function Slider(parent, label, minV, maxV, step, get, set, width)
    sliderCount = sliderCount + 1
    local name = "CentinelaCDMWSlider" .. sliderCount
    local s = CreateFrame("Slider", name, parent)
    s:SetOrientation("HORIZONTAL")
    s:SetWidth(width or 200); s:SetHeight(10)
    S:Backdrop(s, "card2", "border2")
    s:SetThumbTexture(WHITE)
    local thumb = s:GetThumbTexture()
    thumb:SetWidth(7); thumb:SetHeight(14)
    local a0 = Accent(); thumb:SetVertexColor(a0[1], a0[2], a0[3], 1)
    S:StyleSlider(s)
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    local textFS = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    textFS:SetPoint("BOTTOMLEFT", s, "TOPLEFT", 0, 3)
    local function Label(v) textFS:SetText(label .. ": |cffffffff" .. (step < 1 and string.format("%.2f", v) or tostring(v)) .. "|r") end
    s.ready = false
    s:SetScript("OnValueChanged", function(self, v)
        v = math.floor(v / step + 0.5) * step
        Label(v)
        if self.ready then set(v) end
    end)
    s:SetValue(get()); Label(get())
    s.ready = true
    return s
end

local function SectionTitle(parent, title, sub)
    local a = Accent()
    local fs = Text(parent, string.upper(title), 12, a[1], a[2], a[3])
    if sub then
        local s = Text(parent, sub, 11, 0.7, 0.7, 0.72)
        s:SetPoint("LEFT", fs, "RIGHT", 10, 0)
        fs.sub = s
    end
    return fs
end

local function Panel(parent)
    local p = CreateFrame("Frame", nil, parent)
    Flat(p, 0.07, 0.07, 0.08, 0.95, 0.22, 0.23, 0.26, 1)
    return p
end

-- Todo cambio de ajustes: refresca el bloque real
local function Apply()
    M():ApplySettings()
    if C.Resource then C.Resource:ApplySettings() end
end

-------------------------------------------------------------------------------
-- Pagina de una fila (Cooldowns / Utilidad / Beneficios / Perjuicios)
-------------------------------------------------------------------------------
local GROUP_TITLE = { essential = "CDMW_BAR_essential", utility = "CDMW_BAR_utility", buffs = "CDMW_BAR_buffs", debuffs = "CDMW_BAR_debuffs",
                      items = "CDMW_BAR_items", procs = "CDMW_BAR_procs" }

local function AddFromCursor(group)
    local kind, slot, book = GetCursorInfo()
    if M().ITEMS[group] then
        -- objeto arrastrado desde las bolsas o la ficha de personaje (kind, id, enlace)
        if kind ~= "item" or not slot then return false end
        ClearCursor()
        return M():AddEntry(group, { item = slot })
    end
    if kind ~= "spell" or not slot then return false end
    local name = GetSpellName(slot, book or "spell")
    ClearCursor()
    if not name then return false end
    local entry = { name = name }
    if group == "debuffs" then entry.unit, entry.harmful = "target", true end
    return M():AddEntry(group, entry)
end

local function BuildBarPage(page, group)
    local list = M():GetList(group)
    local isAura = M().AURA[group]
    local isItems = M().ITEMS[group]
    local title = SectionTitle(page, L[GROUP_TITLE[group]], #list == 0 and L.CDMW_EMPTY or string.format(L.CDMW_COUNT, #list))
    title:SetPoint("TOPLEFT", 16, -14)

    -- tira con los iconos actuales (tambien recibe hechizos arrastrados del libro)
    -- (1.6) los iconos pasan a la fila siguiente: antes solo cabian 16 y el resto no se podia seleccionar
    local perRow = math.floor((WIN_W - SIDE_W - 44) / 40)
    local stripRows = math.max(1, math.ceil(#list / perRow))
    local strip = Panel(page)
    strip:SetPoint("TOPLEFT", 12, -36); strip:SetPoint("TOPRIGHT", -12, -36); strip:SetHeight(52 + stripRows * 40)
    strip:EnableMouse(true)
    local function drop() if AddFromCursor(group) then W:Rebuild() end end
    strip:SetScript("OnReceiveDrag", drop)
    strip:SetScript("OnMouseUp", drop)
    W.targets.strip = strip
    local selected = W.selected and W.selected[group]
    if #list == 0 then
        local t = Text(strip, (isItems and L.CDMW_EMPTY_HELP_ITEMS) or (isAura and L.CDMW_EMPTY_HELP_AURA) or L.CDMW_EMPTY_HELP, 12, 0.7, 0.7, 0.72)
        t:SetPoint("TOPLEFT", 12, -12); t:SetPoint("RIGHT", -12, 0)
    end
    for i, e in ipairs(list) do
        local b = CreateFrame("Button", nil, strip)
        b:SetWidth(36); b:SetHeight(36)
        b:SetPoint("TOPLEFT", 10 + ((i - 1) % perRow) * 40, -10 - math.floor((i - 1) / perRow) * 40)
        Flat(b, 0, 0, 0, 1, 0, 0, 0, 1)
        local t = b:CreateTexture(nil, "ARTWORK")
        t:SetPoint("TOPLEFT", 1, -1); t:SetPoint("BOTTOMRIGHT", -1, 1)
        t:SetTexture(M().EntryIcon(e)); t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        if not M().IsKnown(e, group) then t:SetDesaturated(true) end
        if selected == i then local a = Accent(); b:SetBackdropBorderColor(a[1], a[2], a[3], 1) end
        b:SetScript("OnClick", function()
            W.selected = W.selected or {}
            W.selected[group] = (selected == i) and nil or i
            W:Rebuild()
        end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(M().EntryName(e) or "?", 1, 1, 1)
            if not M().IsKnown(e, group) then GameTooltip:AddLine(L.CDM_NOT_KNOWN, 0.6, 0.6, 0.6) end
            GameTooltip:AddLine(L.CDMW_ICON_TIP, 0.6, 0.6, 0.6); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    if selected and list[selected] then
        local x = 10
        for _, def in ipairs({
            { L.CDMW_MOVE_LEFT, function() M():MoveEntry(group, selected, -1); W.selected[group] = math.max(1, selected - 1) end },
            { L.CDMW_MOVE_RIGHT, function() M():MoveEntry(group, selected, 1); W.selected[group] = math.min(#list, selected + 1) end },
            { L.CDM_REMOVE, function() M():RemoveEntry(group, selected); W.selected[group] = nil end, "danger" },
        }) do
            local b = Button(strip, def[1], 92, 20, function() def[2](); W:Rebuild() end, def[3])
            b:SetPoint("BOTTOMLEFT", x, 8)
            x = x + 98
        end
    else
        local hint = Text(strip, (isItems and L.CDMW_DRAG_HINT_ITEMS) or (group == "procs" and L.CDMW_HINT_PROCS) or L.CDMW_DRAG_HINT, 11, 0.55, 0.55, 0.58)
        hint:SetPoint("BOTTOMLEFT", 12, 10)
    end

    -- anadir hechizos
    local add = Panel(page)
    add:SetPoint("TOPLEFT", strip, "BOTTOMLEFT", 0, -10); add:SetPoint("TOPRIGHT", strip, "BOTTOMRIGHT", 0, -10)
    add:SetPoint("BOTTOM", page, "BOTTOM", 0, 50)
    W.targets.add = add
    local at = SectionTitle(add, L.CDMW_ADD_TITLE, (isItems and L.CDMW_ADD_SUB_ITEMS) or (isAura and L.CDMW_ADD_SUB_AURA) or L.CDMW_ADD_SUB)
    at:SetPoint("TOPLEFT", 12, -10)
    local listTop = -62
    local searchBox, countText
    do
        -- (2.5.3) buscador plano que ademas filtra la lista mientras escribes
        local eb = CreateFrame("EditBox", "CentinelaCDMWSearch" .. group, add)
        eb:SetAutoFocus(false); eb:SetWidth(300); eb:SetHeight(20)
        eb:SetPoint("TOPLEFT", 14, -32)
        eb:SetFontObject(ChatFontNormal); eb:SetTextInsets(6, 6, 0, 0)
        C.Skin:Backdrop(eb, "card2", "border2")
        searchBox = eb
        countText = Text(add, "", 11, 0.55, 0.6, 0.69)
        countText:SetPoint("LEFT", eb, "RIGHT", 10, 0)
        local ph = Text(eb, (isItems and L.CDMW_FIND_ITEM) or (group == "procs" and L.CDMW_FIND_PROC) or (not isAura and L.CDMW_FIND_SPELL)
            or (group == "debuffs" and L.CDMW_FIND_DEBUFF or L.CDMW_FIND_BUFF), 11, 0.5, 0.5, 0.52)
        ph:SetPoint("LEFT", 4, 0)
        eb.ph = ph
        eb:SetScript("OnEditFocusGained", function(self) ph:Hide(); local a = Accent(); self:SetBackdropBorderColor(a[1], a[2], a[3], 1) end)
        eb:SetScript("OnEditFocusLost", function(self)
            if self:GetText() == "" then ph:Show() end
            local b = C.Skin.C.border2; self:SetBackdropBorderColor(b[1], b[2], b[3], 1)
        end)
        eb:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
        eb:SetScript("OnEnterPressed", function(self)
            local entry = isItems and M().ParseItem(self:GetText()) or (not isItems and M().ParseSpell(self:GetText())) or nil
            if entry then
                if group == "debuffs" then entry.unit, entry.harmful = "target", true elseif isAura then entry.unit = "player" end
                if M():AddEntry(group, entry) then W:Rebuild() return end
            end
            self:ClearFocus()
        end)
    end
    -- lista con casillas: sugeridos para la clase + (cooldowns/utilidad) libro de hechizos
    local items, seen = {}, {}
    for _, s in ipairs(M():SuggestedFor(group)) do
        seen[s.name] = true
        items[#items + 1] = { name = s.name, icon = s.icon, entry = s.entry, suggested = true }
    end
    if not isAura and not isItems then
        for _, s in ipairs(M():SpellbookItems()) do
            if not seen[s.value] then
                items[#items + 1] = { name = s.value, icon = GetSpellTexture and GetSpellTexture(s.value), entry = { name = s.value } }
            end
        end
    end
    local scroll = C.Skin:ScrollFrame("CentinelaCDMWScroll" .. group, add)
    scroll:SetPoint("TOPLEFT", 10, listTop); scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    local child = CreateFrame("Frame", nil, scroll)
    local colW = (WIN_W - SIDE_W - 90) / 2
    child:SetWidth(colW * 2); child:SetHeight(10)
    scroll:SetScrollChild(child)
    local inList = {}
    for _, e in ipairs(list) do inList[M().EntryName(e) or ""] = true end
    -- (2.5.3) orden: lo que ya esta en la fila, luego los sugeridos y el resto por nombre
    for i, it in ipairs(items) do it.order = i end
    table.sort(items, function(a, b)
        local ia, ib = inList[a.name] and 0 or 1, inList[b.name] and 0 or 1
        if ia ~= ib then return ia < ib end
        local sa, sb = a.suggested and 0 or 1, b.suggested and 0 or 1
        if sa ~= sb then return sa < sb end
        if a.suggested then return a.order < b.order end
        return (a.name or "") < (b.name or "")
    end)
    local rows = {}
    for _, it in ipairs(items) do
        local cb = Check(child, "", function() return inList[it.name] end, function(v)
            if v then
                local entry = C.CopyDefaults(it.entry, {})
                if group == "debuffs" then entry.unit, entry.harmful = "target", true end
                M():AddEntry(group, entry)
            else
                local idx = M():FindEntry(group, it.name)
                if idx then M():RemoveEntry(group, idx) end
            end
            W.scrollPos = W.scrollPos or {}
            W.scrollPos[group] = scroll:GetVerticalScroll()
            W:Rebuild()
        end)
        local ic = child:CreateTexture(nil, "ARTWORK")
        ic:SetWidth(16); ic:SetHeight(16); ic:SetPoint("LEFT", cb, "LEFT", 22, 0)
        ic:SetTexture(it.icon or "Interface\\Icons\\INV_Misc_QuestionMark"); ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local fs = Text(child, it.name .. (it.suggested and ("  |cff7f8a99" .. L.CDMW_SUGGESTED .. "|r") or ""), 12)
        fs:SetPoint("LEFT", ic, "RIGHT", 6, 0)
        fs:SetWidth(colW - 50)
        rows[#rows + 1] = { cb = cb, ic = ic, fs = fs, key = (it.name or ""):lower() }
    end
    -- coloca las filas que coinciden con lo escrito
    local function Layout(filter)
        filter = (filter or ""):lower()
        local n = 0
        for _, r in ipairs(rows) do
            if filter == "" or r.key:find(filter, 1, true) then
                local col, row = n % 2, math.floor(n / 2)
                r.cb:ClearAllPoints(); r.cb:SetPoint("TOPLEFT", col * colW + 4, -row * 22 - 2)
                r.cb:Show(); r.ic:Show(); r.fs:Show()
                n = n + 1
            else
                r.cb:Hide(); r.ic:Hide(); r.fs:Hide()
            end
        end
        child:SetHeight(math.ceil(n / 2) * 22 + 6)
        countText:SetText(filter == "" and string.format(L.CDMW_COUNT_ALL, #rows) or string.format(L.CDMW_COUNT_FILTER, n, #rows))
        scroll:SetVerticalScroll(0)
        scroll:UpdateScrollChildRect()
    end
    -- lo escrito se recuerda al reconstruir la pagina (por ejemplo al marcar una casilla)
    W.search = W.search or {}
    local saved = W.search[group] or ""
    searchBox:SetText(saved)
    if saved ~= "" then searchBox.ph:Hide() end
    searchBox:SetScript("OnTextChanged", function(self)
        W.search[group] = self:GetText()
        Layout(self:GetText())
    end)
    Layout(saved)
    local pos = W.scrollPos and W.scrollPos[group]
    if pos then scroll:SetVerticalScroll(math.min(pos, scroll:GetVerticalScrollRange() or 0)) end
    if #items == 0 then
        local t = Text(child, L.CDMW_NO_SUGGEST, 11, 0.6, 0.6, 0.62)
        t:SetPoint("TOPLEFT", 6, -6)
    end

    -- ajustes de la fila
    local s = db().groups[group]
    local x = 14
    local opts = {
        { L.OPT_CDM_SHOW, function() return s.enabled end, function(v) s.enabled = v; Apply() end },
        { L.OPT_SHOW_TIME, function() return s.showText end, function(v) s.showText = v; Apply() end },
        isAura and { L.OPT_CDM_INACTIVE, function() return s.showInactive end, function(v) s.showInactive = v; Apply() end }
            or { L.OPT_CDM_DESAT, function() return s.desaturate end, function(v) s.desaturate = v; Apply() end },
        { L.OPT_CDM_GLOW, function() return s.glow end, function(v) s.glow = v; Apply() end },
    }
    for _, o in ipairs(opts) do
        local cb = Check(page, o[1], o[2], o[3])
        cb:SetPoint("BOTTOMLEFT", x, 18)
        x = x + cb:GetWidth() + 20
    end
    -- (2.3) todo el aspecto de esta fila (borde, textos, barrido, brillo...) en su pagina de opciones
    local custom = Button(page, L.CDMW_CUSTOMIZE_ROW, 190, 22, function()
        frame:Hide()
        C.Options:Open("cdmrow:" .. group)
    end, "accent")
    custom:SetPoint("BOTTOMRIGHT", -16, 14)
end

-------------------------------------------------------------------------------
-- Aspecto
-------------------------------------------------------------------------------
local function BuildLookPage(page)
    local look = db().look
    local t = SectionTitle(page, L.CDMW_LOOK, L.CDMW_LOOK_SUB)
    t:SetPoint("TOPLEFT", 16, -14)
    -- vista previa
    local prev = Panel(page)
    prev:SetPoint("TOPLEFT", 12, -36); prev:SetPoint("TOPRIGHT", -12, -36); prev:SetHeight(56)
    local bar = CreateFrame("StatusBar", nil, prev)
    bar:SetPoint("LEFT", 52, 0); bar:SetWidth(270); bar:SetHeight(24)
    bar:SetMinMaxValues(0, 1); bar:SetValue(0.72)
    bar:SetStatusBarTexture(C.Media:Fetch("statusbar", C.db.resource.texture))
    bar.bg = bar:CreateTexture(nil, "BACKGROUND"); bar.bg:SetAllPoints()
    bar.bg:SetTexture(C.Media:Fetch("statusbar", C.db.resource.texture)); bar.bg:SetVertexColor(0, 0, 0, 0.6)
    bar.border = CreateFrame("Frame", nil, bar)
    bar.border:SetPoint("TOPLEFT", -1, 1); bar.border:SetPoint("BOTTOMRIGHT", 1, -1)
    bar.border:SetBackdrop({ edgeFile = WHITE, edgeSize = 1 })
    local bi = prev:CreateTexture(nil, "ARTWORK")
    bi:SetWidth(24); bi:SetHeight(24); bi:SetPoint("RIGHT", bar, "LEFT", -4, 0)
    bi:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01"); bi:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local bn = Text(bar, L.CDMW_SAMPLE_BAR, 12); bn:SetPoint("LEFT", 6, 0)
    local bt = Text(bar, "8:42", 13); bt:SetPoint("RIGHT", -6, 0)
    local icons = {}
    for i, tex in ipairs({ "Spell_Nature_Lightning", "Spell_Fire_Fireball02", "Spell_Holy_HolyBolt", "Spell_Fire_SelfDestruct" }) do
        local f = CreateFrame("Frame", nil, prev)
        f:SetWidth(30); f:SetHeight(30)
        f:SetPoint("RIGHT", -12 - (4 - i) * 34, 0)
        f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
        f.tex = f:CreateTexture(nil, "ARTWORK")
        f.tex:SetTexture("Interface\\Icons\\" .. tex); f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        f.sheen = f:CreateTexture(nil, "OVERLAY"); f.sheen:SetTexture(WHITE)
        f.shadow = f:CreateTexture(nil, "BACKGROUND"); f.shadow:SetTexture(C.Media.ADDON_PATH .. "glow"); f.shadow:SetVertexColor(0, 0, 0, 0.8)
        icons[i] = f
    end
    local function refreshPreview()
        local c = M().ColorOf(look.accent, M().SWATCHES.blue)
        bar:SetStatusBarColor(c[1], c[2], c[3])
        bar.border:SetBackdropBorderColor(0, 0, 0, 1)
        M().ApplyBarLook(bar)
        for _, f in ipairs(icons) do
            local inset = (look.border == "each" or look.design == "outline") and 1 or 0
            f.tex:ClearAllPoints(); f.tex:SetPoint("TOPLEFT", inset, -inset); f.tex:SetPoint("BOTTOMRIGHT", -inset, inset)
            if look.design == "outline" then f:SetBackdropColor(0, 0, 0, 0.2); f:SetBackdropBorderColor(c[1], c[2], c[3], 1)
            elseif look.border == "each" then f:SetBackdropColor(0, 0, 0, 0.6); f:SetBackdropBorderColor(0, 0, 0, 1)
            else f:SetBackdropColor(0, 0, 0, 0); f:SetBackdropBorderColor(0, 0, 0, 0) end
            f.sheen:ClearAllPoints(); f.sheen:SetPoint("TOPLEFT", f.tex); f.sheen:SetPoint("TOPRIGHT", f.tex); f.sheen:SetHeight(15)
            if C.SetGradient then C.SetGradient(f.sheen, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.22) end
            if look.design == "glass" then f.sheen:Show() else f.sheen:Hide() end
            f.shadow:ClearAllPoints(); f.shadow:SetPoint("TOPLEFT", -6, 6); f.shadow:SetPoint("BOTTOMRIGHT", 6, -6)
            if look.shadow ~= "off" then f.shadow:Show() else f.shadow:Hide() end
        end
    end
    refreshPreview()
    local function changed() refreshPreview(); Apply() end

    local y = -108
    local function Row(label, widget)
        local fs = Text(page, label, 13)
        fs:SetPoint("TOPLEFT", 18, y - 3)
        widget:SetPoint("TOPLEFT", 140, y)
        y = y - 32
        return widget
    end
    W.targets.design = Row(L.CDMW_DESIGN, Segmented(page, { { "glass", L.CDMW_GLASS }, { "split", L.CDMW_SPLIT }, { "outline", L.CDMW_OUTLINE } },
        function() return look.design end, function(v) look.design = v; changed() end, 82))
    Row(L.CDMW_COLOUR, Swatches(page, function() return look.accent end, function(v) look.accent = v; changed() end))
    Row(L.CDMW_BORDER, Segmented(page, { { "off", L.CDMW_OFF }, { "each", L.CDMW_EACH }, { "whole", L.CDMW_WHOLE } },
        function() return look.border end, function(v) look.border = v; changed() end, 96))
    Row(L.CDMW_SHADOW, Segmented(page, { { "off", L.CDMW_OFF }, { "each", L.CDMW_EACH }, { "whole", L.CDMW_WHOLE } },
        function() return look.shadow end, function(v) look.shadow = v; changed() end, 96))
    y = y - 4
    local r = C.db.resource
    for _, o in ipairs({
        { L.CDMW_APPLY_RESOURCE, function() return look.applyResource end, function(v) look.applyResource = v; changed() end },
        { L.CDMW_EXTRA_MANA, function() return r.showManaInForms end, function(v) r.showManaInForms = v; changed() end },
        { L.CDMW_COMBO_UNDER, function() return r.showClass end, function(v) r.showClass = v; changed() end },
    }) do
        local cb = Check(page, o[1], o[2], o[3])
        cb:SetPoint("TOPLEFT", 18, y)
        y = y - 24
    end
    y = y - 8
    local each = SectionTitle(page, L.CDMW_EACH_BAR, L.CDMW_EACH_BAR_SUB)
    each:SetPoint("TOPLEFT", 16, y)
    y = y - 26
    Row(L.CDMW_HEALTH, Swatches(page, function() return look.healthColor end, function(v) look.healthColor = v; changed() end, true))
    Row(L.CDMW_POWER, Swatches(page, function() return look.powerColor end, function(v) look.powerColor = v; changed() end, true))
    y = y - 4
    Row(L.CDMW_WINDOW_ACCENT, Swatches(page, function() return db().windowAccent end, function(v)
        db().windowAccent = v; W:Restyle()
    end))
end

-------------------------------------------------------------------------------
-- Distribucion
-------------------------------------------------------------------------------
local function DrawRows(parent, preset, cx, top, sq, gap, barW, labels)
    local p = type(preset) == "table" and preset or (M():GetPresetDef(preset) or M().PRESETS.pyramid)
    local y = top
    local textures = {}
    local function sqRow(n)
        local w = n * sq + (n - 1) * gap
        for i = 1, n do
            local t = parent:CreateTexture(nil, "ARTWORK")
            C.SetColor(t, 0.32, 0.33, 0.36, 1)
            t:SetWidth(sq); t:SetHeight(sq)
            t:SetPoint("TOPLEFT", parent, "TOPLEFT", cx - w / 2 + (i - 1) * (sq + gap), y)
            textures[#textures + 1] = t
        end
        y = y - sq - gap
    end
    local function bar(r, g, b, h)
        local t = parent:CreateTexture(nil, "ARTWORK")
        C.SetColor(t, r, g, b, 1)
        t:SetWidth(barW); t:SetHeight(h)
        t:SetPoint("TOPLEFT", parent, "TOPLEFT", cx - barW / 2, y)
        y = y - h - gap
    end
    local rowY = {}
    for _, g in ipairs(p.order or M().DEFAULT_ORDER) do
        if g == "bars" then
            local barsTop = y
            bar(0.1, 0.85, 0.15, sq * 0.45); bar(0.15, 0.5, 1, sq * 0.3); bar(0.85, 0.65, 0.45, sq * 0.35)
            if p.sides then
                for i = 1, 4 do
                    local side = i <= 2 and -1 or 1
                    local t = parent:CreateTexture(nil, "ARTWORK")
                    C.SetColor(t, 0.32, 0.33, 0.36, 1)
                    t:SetWidth(sq); t:SetHeight(sq)
                    t:SetPoint("TOPLEFT", parent, "TOPLEFT", cx + side * (barW / 2 + gap + sq / 2) - sq / 2, barsTop - ((i - 1) % 2) * (sq + gap))
                end
            end
        elseif not (p.sides and g == "utility") then
            rowY[g] = y
            sqRow(p.across[g])
            if preset == "twin" and g == "essential" then sqRow(p.across.essential) end
        end
    end
    if labels then
        for _, g in ipairs({ "essential", "utility", "items", "buffs", "procs", "debuffs" }) do
            if rowY[g] then
                local fs = Text(parent, L["CDMW_BAR_" .. g] .. "  |cff8a8f99" .. string.format(L.CDMW_ACROSS, p.across[g]) .. "|r", 12)
                fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, rowY[g] - sq / 2 + 6)
            end
        end
    end
end

local function BuildLayoutPage(page)
    local t = SectionTitle(page, L.CDMW_LAYOUT, L.CDMW_LAYOUT_SUB)
    t:SetPoint("TOPLEFT", 16, -14)
    local onoff = Button(page, db().enabled and L.CDMW_TURN_OFF or L.CDMW_TURN_ON, 110, 22, function()
        db().enabled = not db().enabled; Apply(); W:Rebuild()
    end)
    onoff:SetPoint("TOPRIGHT", -14, -10)
    local reset = Button(page, L.CDMW_RESET, 90, 22, function()
        db().layout = "pyramid"; db().width = C.defaults.cdm.width
        db().rowSpacing, db().iconSpacing = C.defaults.cdm.rowSpacing, C.defaults.cdm.iconSpacing
        Apply(); W:Rebuild()
    end)
    reset:SetPoint("RIGHT", onoff, "LEFT", -6, 0)
    -- (2.5.4) miniaturas en cuadricula con desplazamiento: las de serie, las tuyas y "+ Nueva"
    local area = Panel(page)
    area:SetPoint("TOPLEFT", 12, -40); area:SetPoint("TOPRIGHT", -12, -40); area:SetHeight(196)
    local scroll = C.Skin:ScrollFrame(nil, area)
    scroll:SetPoint("TOPLEFT", 6, -6); scroll:SetPoint("BOTTOMRIGHT", -16, 6)
    local grid = CreateFrame("Frame", nil, scroll)
    scroll:SetScrollChild(grid)
    W.targets.tiles = area
    local a = Accent()
    local TW, TH = 84, 88
    local perRow = math.max(1, math.floor((WIN_W - SIDE_W - 60) / (TW + 4)))
    grid:SetWidth(perRow * (TW + 4))
    local keys = M():AllPresetKeys()
    keys[#keys + 1] = "new"
    for i, key in ipairs(keys) do
        local b = CreateFrame("Button", nil, grid)
        b:SetWidth(TW); b:SetHeight(TH)
        b:SetPoint("TOPLEFT", ((i - 1) % perRow) * (TW + 4), -math.floor((i - 1) / perRow) * (TH + 4))
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        local custom = M():IsCustom(key)
        if key == "new" then
            Flat(b, 0.06, 0.06, 0.07, 1, a[1] * 0.6, a[2] * 0.6, a[3] * 0.6, 1)
            local plus = Text(b, "+", 30, a[1], a[2], a[3]); plus:SetPoint("CENTER", 0, 8); plus:SetJustifyH("CENTER")
            local fs = Text(b, L.CDMW_LAYOUT_NEW, 11); fs:SetPoint("BOTTOM", 0, 6); fs:SetJustifyH("CENTER")
            b:SetScript("OnClick", function() W:EditLayout(nil) end)
        else
            if db().layout == key then Flat(b, a[1] * 0.18, a[2] * 0.18, a[3] * 0.18, 1, a[1], a[2], a[3], 1)
            else Flat(b, 0.09, 0.09, 0.1, 1, 0.22, 0.23, 0.26, 1) end
            DrawRows(b, key, TW / 2, -6, 4, 1, 34, false)
            local fs = Text(b, M():PresetName(key), 10)
            fs:SetPoint("BOTTOMLEFT", 3, 5); fs:SetPoint("BOTTOMRIGHT", -3, 5); fs:SetJustifyH("CENTER"); fs:SetHeight(12)
            if custom then
                local tag = b:CreateTexture(nil, "OVERLAY"); tag:SetTexture(WHITE); tag:SetVertexColor(a[1], a[2], a[3], 1)
                tag:SetWidth(6); tag:SetHeight(6); tag:SetPoint("TOPRIGHT", -3, -3)
            end
            b:SetScript("OnClick", function(_, button)
                if button == "RightButton" and custom then W:EditLayout(tonumber(key:sub(8))) return end
                db().layout = key; Apply(); W:Rebuild()
            end)
            if custom then
                b:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(M():PresetName(key), 1, 0.82, 0)
                    GameTooltip:AddLine(L.CDMW_LAYOUT_CUSTOM_TIP, 1, 1, 1, true); GameTooltip:Show()
                end)
                b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
        end
        local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); C.SetColor(hl, 1, 1, 1, 0.06)
    end
    grid:SetHeight(math.ceil(#keys / perRow) * (TH + 4))
    scroll:UpdateScrollChildRect()
    -- esquema grande
    local box = Panel(page)
    box:SetPoint("TOPLEFT", 12, -244); box:SetPoint("TOPRIGHT", -12, -244); box:SetHeight(190)
    box:SetBackdropBorderColor(a[1], a[2], a[3], 0.9)
    local hint = Text(box, L.CDMW_LAYOUT_HINT, 11, 0.7, 0.7, 0.72)
    hint:SetPoint("TOPLEFT", 10, -8)
    DrawRows(box, db().layout, (WIN_W - SIDE_W - 24) / 2 + 60, -28, 13, 2, 100, true)
    local edit = Button(box, M():IsCustom(db().layout) and L.CDMW_LAYOUT_EDIT or L.CDMW_LAYOUT_COPY, 150, 22, function()
        if M():IsCustom(db().layout) then W:EditLayout(tonumber(db().layout:sub(8))) else W:EditLayout(nil, db().layout) end
    end, "accent")
    edit:SetPoint("BOTTOMRIGHT", -244, 10)
    local unlock = Button(box, L.CDMW_UNLOCK, 110, 22, function() C.EditMode:Toggle(true) end)
    unlock:SetPoint("BOTTOMRIGHT", -126, 10)
    W.targets.unlock = unlock
    local resetPos = Button(box, L.EDIT_RESET, 112, 22, function() M():ResetPositions() end)
    resetPos:SetPoint("BOTTOMRIGHT", -10, 10)
    -- opciones
    local d = db()
    local c1 = Check(page, L.CDMW_SHOW_RESOURCE, function() return d.showResource end, function(v) d.showResource = v; Apply() end)
    c1:SetPoint("TOPLEFT", 18, -444)
    local c2 = Check(page, L.CDMW_DETACH, function() return not d.attached end, function(v) M():SetAttached(not v); W:Rebuild() end, L.CDMW_DETACH_TIP)
    c2:SetPoint("TOPLEFT", 18, -468)
    local s1 = Slider(page, L.CDMW_ROW_SPACING, 0, 12, 1, function() return d.rowSpacing end, function(v) d.rowSpacing = v; Apply() end, 180)
    s1:SetPoint("TOPLEFT", 380, -446)
    local s2 = Slider(page, L.CDMW_ICON_SPACING, 0, 12, 1, function() return d.iconSpacing end, function(v) d.iconSpacing = v; Apply() end, 180)
    s2:SetPoint("TOPLEFT", 380, -484)
    local s3 = Slider(page, L.CDMW_WIDTH, 160, 640, 5, function() return d.width end, function(v) d.width = v; Apply() end, 180)
    s3:SetPoint("TOPLEFT", 380, -522)
    local s4 = Slider(page, L.OPT_BAR_SCALE, 0.5, 2, 0.05, function() return d.scale end, function(v) d.scale = v; Apply() end, 180)
    s4:SetPoint("TOPLEFT", 120, -522)
    local s5 = Slider(page, L.CDMW_EXTRA_ACROSS, 0, 6, 1, function() return d.extraAcross end, function(v) d.extraAcross = v; Apply() end, 180)
    s5:SetPoint("TOPLEFT", 120, -566)
end

-------------------------------------------------------------------------------
-- (2.5.4) Editor de distribuciones propias: nombre, iconos por fila, orden de arriba abajo (con las barras),
-- utilidad a los lados y repartir. Vista previa en vivo.
-------------------------------------------------------------------------------
local editor
local ROW_LABEL = { essential = "CDMW_BAR_essential", utility = "CDMW_BAR_utility", items = "CDMW_BAR_items",
                    buffs = "CDMW_BAR_buffs", procs = "CDMW_BAR_procs", debuffs = "CDMW_BAR_debuffs", bars = "CDMW_LAYOUT_BARS" }

local function EditorRefresh()
    local e = editor
    local data = e.data
    -- filas en su orden
    for i, g in ipairs(data.order) do
        local r = e.rows[i]
        r.key = g
        r.label:SetText(L[ROW_LABEL[g]])
        if g == "bars" then
            r.minus:Hide(); r.plus:Hide(); r.count:SetText("")
        elseif data.sides and g == "utility" then
            r.minus:Hide(); r.plus:Hide(); r.count:SetText("|cff8a8f99" .. L.CDMW_LAYOUT_ATSIDES .. "|r")
        else
            r.minus:Show(); r.plus:Show(); r.count:SetText(string.format(L.CDMW_ACROSS, data.across[g]))
        end
        if i == 1 then r.up:Disable() else r.up:Enable() end
        if i == #data.order then r.down:Disable() else r.down:Enable() end
    end
    e.sides.Refresh(); e.justify.Refresh()
    -- vista previa
    if e.preview then e.preview:Hide() end
    local pv = CreateFrame("Frame", nil, e.previewBox)
    pv:SetAllPoints()
    DrawRows(pv, data, e.previewBox:GetWidth() / 2, -12, 12, 2, 90, false)
    e.preview = pv
    if e.index then e.del:Show() else e.del:Hide() end
end

local function BuildEditor()
    editor = S:Window("CentinelaCDMLayoutEditor", 620, 430, L.CDMW_LAYOUT_EDITOR, "INV_Misc_PocketWatch_01", L.CDMW_LAYOUT_EDITOR_SUB)
    editor:SetFrameStrata("FULLSCREEN_DIALOG")
    local body = editor.body
    local nl = S:Text(body, 11, S.C.dim); nl:SetPoint("TOPLEFT", 0, -2); nl:SetText(L.CDMW_LAYOUT_NAME)
    local name = CreateFrame("EditBox", nil, body)
    name:SetAutoFocus(false); name:SetWidth(260); name:SetHeight(20)
    name:SetPoint("TOPLEFT", 0, -16)
    name:SetFontObject(ChatFontNormal); name:SetTextInsets(6, 6, 0, 0); name:SetMaxLetters(30)
    S:Backdrop(name, "card2", "border2")
    name:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    name:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    editor.name = name
    -- filas
    local ol = S:Text(body, 11, S.C.dim); ol:SetPoint("TOPLEFT", 0, -46); ol:SetText(L.CDMW_LAYOUT_ORDER)
    editor.rows = {}
    for i = 1, 7 do
        local r = CreateFrame("Frame", nil, body)
        r:SetWidth(300); r:SetHeight(26)
        r:SetPoint("TOPLEFT", 0, -62 - (i - 1) * 30)
        S:Backdrop(r, "card2", "border")
        r.up = Button(r, "^", 22, 20, function()
            local o = editor.data.order
            if i > 1 then o[i], o[i - 1] = o[i - 1], o[i]; EditorRefresh() end
        end)
        r.up:SetPoint("LEFT", 3, 0)
        r.down = Button(r, "v", 22, 20, function()
            local o = editor.data.order
            if i < #o then o[i], o[i + 1] = o[i + 1], o[i]; EditorRefresh() end
        end)
        r.down:SetPoint("LEFT", r.up, "RIGHT", 2, 0)
        r.label = Text(r, "", 12); r.label:SetPoint("LEFT", r.down, "RIGHT", 8, 0); r.label:SetWidth(120); r.label:SetHeight(14)
        r.plus = Button(r, "+", 22, 20, function()
            local g = r.key; editor.data.across[g] = math.min(14, editor.data.across[g] + 1); EditorRefresh()
        end)
        r.plus:SetPoint("RIGHT", -3, 0)
        r.count = Text(r, "", 11, 0.75, 0.75, 0.78); r.count:SetPoint("RIGHT", r.plus, "LEFT", -6, 0); r.count:SetJustifyH("RIGHT")
        r.minus = Button(r, "-", 22, 20, function()
            local g = r.key; editor.data.across[g] = math.max(1, editor.data.across[g] - 1); EditorRefresh()
        end)
        r.minus:SetPoint("RIGHT", r.count, "LEFT", -6, 0)
        editor.rows[i] = r
    end
    -- opciones
    local function Box(label, key, y)
        local cb = Check(body, label, function() return editor.data and editor.data[key] end,
            function(v) editor.data[key] = v and true or false; EditorRefresh() end)
        cb:SetPoint("TOPLEFT", 2, y)
        return cb
    end
    editor.sides = Box(L.CDMW_LAYOUT_SIDES, "sides", -276)
    editor.justify = Box(L.CDMW_LAYOUT_JUSTIFY, "justify", -300)
    -- vista previa
    local pl = S:Text(body, 11, S.C.dim); pl:SetPoint("TOPLEFT", 320, -2); pl:SetText(L.CDMW_LAYOUT_PREVIEW)
    local pb = CreateFrame("Frame", nil, body)
    pb:SetPoint("TOPLEFT", 320, -16); pb:SetPoint("BOTTOMRIGHT", 0, 40)
    S:Backdrop(pb, "card", "border")
    editor.previewBox = pb
    -- botones
    local save = Button(body, L.CDMW_LAYOUT_SAVE, 140, 24, function()
        local data = editor.data
        local n = strtrim(editor.name:GetText() or "")
        data.name = n ~= "" and n or string.format(L.CDMW_LAYOUT_DEFAULTNAME, #M():CustomLayouts() + (editor.index and 0 or 1))
        local key = M():SaveCustom(editor.index, data)
        db().layout = key
        editor:Hide()
        Apply(); W:Rebuild()
    end, "accent")
    save:SetPoint("BOTTOMRIGHT", 0, 6)
    local cancel = Button(body, L.CDMW_LAYOUT_CANCEL, 100, 24, function() editor:Hide() end)
    cancel:SetPoint("RIGHT", save, "LEFT", -6, 0)
    editor.del = Button(body, L.CDMW_LAYOUT_DELETE, 110, 24, function()
        if editor.index then M():DeleteCustom(editor.index) end
        editor:Hide()
        Apply(); W:Rebuild()
    end, "danger")
    editor.del:SetPoint("BOTTOMLEFT", 0, 6)
end

-- index = distribucion propia a editar (nil = nueva); base = clave de la que copiar al crear
function W:EditLayout(index, base)
    if not editor then BuildEditor() end
    editor.index = index
    if index then
        local c = M():CustomLayouts()[index]
        local copy = M():CopyPreset("custom:" .. index)
        editor.data = copy
        editor.name:SetText(c and c.name or "")
    else
        editor.data = M():CopyPreset(base or db().layout)
        editor.name:SetText("")
    end
    editor:Show()
    EditorRefresh()
end

-------------------------------------------------------------------------------
-- Barra de lanzamiento y General
-------------------------------------------------------------------------------
local function BuildCastPage(page)
    local cb = db().castbar
    local t = SectionTitle(page, L.CDMW_CASTBAR, L.CDMW_CASTBAR_SUB)
    t:SetPoint("TOPLEFT", 16, -14)
    local y = -44
    for _, o in ipairs({
        { L.CDMW_CAST_ENABLE, "enabled" }, { L.CDMW_CAST_RESERVE, "reserve", L.CDMW_CAST_RESERVE_TIP },
        { L.CDMW_CAST_ICON, "showIcon" }, { L.CDMW_CAST_TIME, "showTime" }, { L.CDMW_CAST_REVERSE, "reverse" },
        { L.CDMW_CAST_HIDEBLIZZ, "hideBlizzard", L.CDMW_CAST_HIDEBLIZZ_TIP },
    }) do
        local c = Check(page, o[1], function() return cb[o[2]] end, function(v) cb[o[2]] = v; Apply() end, o[3])
        c:SetPoint("TOPLEFT", 18, y)
        y = y - 26
    end
    local s = Slider(page, L.CDMW_CAST_HEIGHT, 10, 32, 1, function() return cb.height end, function(v) cb.height = v; Apply() end, 220)
    s:SetPoint("TOPLEFT", 24, y - 14)
    y = y - 56
    local fs = Text(page, L.CDMW_CAST_COLOR, 13); fs:SetPoint("TOPLEFT", 18, y - 3)
    local sw = Swatches(page, function() return cb.color end, function(v) cb.color = v; Apply() end)
    sw:SetPoint("TOPLEFT", 160, y)
    local note = Text(page, L.CDMW_CAST_NOTE, 11, 0.6, 0.6, 0.62)
    note:SetPoint("TOPLEFT", 18, y - 40); note:SetWidth(560)
end

local function BuildGeneralPage(page)
    local d = db()
    local t = SectionTitle(page, L.CDMW_GENERAL, L.CDMW_GENERAL_SUB)
    t:SetPoint("TOPLEFT", 16, -14)
    local y = -44
    for _, o in ipairs({
        { L.OPT_CDM_ENABLED, "enabled" }, { L.OPT_CDM_TARGET, "showWithTarget" }, { L.OPT_CDM_RANGE, "rangeColor" },
        { L.OPT_CDM_MANA, "manaColor" }, { L.OPT_CDM_USABLE, "usableColor" }, { L.OPT_CDM_GCD, "showGCD" },
    }) do
        local c = Check(page, o[1], function() return d[o[2]] end, function(v) d[o[2]] = v; Apply() end)
        c:SetPoint("TOPLEFT", 18, y)
        y = y - 26
    end
    local s = Slider(page, L.OPT_CDM_OOC, 0, 1, 0.05, function() return d.oocAlpha end, function(v) d.oocAlpha = v end, 220)
    s:SetPoint("TOPLEFT", 24, y - 14)
    y = y - 62
    local b1 = Button(page, L.BTN_CDM_RESET_LISTS, 230, 24, function() M():ResetLists(); W:Rebuild() end)
    b1:SetPoint("TOPLEFT", 18, y)
    local b2 = Button(page, L.BTN_CDM_COPY_SPEC, 230, 24, function() M():CopyOtherSpec(); W:Rebuild() end)
    b2:SetPoint("LEFT", b1, "RIGHT", 8, 0)
    local b3 = Button(page, L.CDMW_OPEN_CENTINELA, 230, 24, function() frame:Hide(); C.Options:Open("cdm") end)
    b3:SetPoint("TOPLEFT", b1, "BOTTOMLEFT", 0, -8)
    local b4 = Button(page, L.CDMW_TOUR, 230, 24, function() W:StartTour() end, "accent")
    b4:SetPoint("LEFT", b3, "RIGHT", 8, 0)
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local SIDE = {
    { section = "CDMW_YOUR_BARS" },
    { key = "essential" }, { key = "utility" }, { key = "items" }, { key = "buffs" }, { key = "procs" }, { key = "debuffs" },
    { sep = true },
    { key = "look", label = "CDMW_PAGE_look" }, { key = "layout", label = "CDMW_PAGE_layout" },
    { key = "castbar", label = "CDMW_PAGE_castbar" }, { key = "general", label = "CDMW_PAGE_general" },
}

function W:RefreshSide()
    local a = Accent()
    for _, b in ipairs(sideButtons) do
        if b.key then
            local sel = W.current == b.key
            if sel then
                C.SetColor(b.bg, a[1], a[2], a[3], 1)
                if C.SetGradient then C.SetGradient(b.bg, "HORIZONTAL", a[1], a[2], a[3], 0.35, a[1], a[2], a[3], 0.02) end
                C.SetColor(b.bar, a[1], a[2], a[3], 1); b.bar:Show(); b.bg:Show()
            else
                b.bar:Hide(); b.bg:Hide()
            end
            if b.count then b.count:SetText(#M():GetList(b.key)) end
        end
    end
end

function W:ShowPage(key)
    W.current = key
    for _, p in pairs(W.pages) do p:Hide() end
    local page = W.pages[key]
    if not page then
        page = CreateFrame("Frame", nil, content)
        page:SetAllPoints()
        wipe(W.targets)
        if GROUP_TITLE[key] then BuildBarPage(page, key)
        elseif key == "look" then BuildLookPage(page)
        elseif key == "layout" then BuildLayoutPage(page)
        elseif key == "castbar" then BuildCastPage(page)
        else BuildGeneralPage(page) end
        page.targets = {}
        for k, v in pairs(W.targets) do page.targets[k] = v end
        W.pages[key] = page
    end
    page:Show()
    W.targets = page.targets or {}
    W:RefreshSide()
end

-- Vuelve a construir la pagina actual (tras anadir/quitar hechizos o cambiar la distribucion)
function W:Rebuild()
    if not frame then return end
    for k, p in pairs(W.pages) do p:Hide(); W.pages[k] = nil end
    W:ShowPage(W.current or "essential")
    W:UpdateProfile()
end

function W:UpdateProfile()
    local _, cls = UnitClass("player")
    local className = (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls or ""]) or cls or ""
    frame.profile.text:SetText(string.format(L.CDMW_PROFILE, UnitName("player") or "?", className, M():Spec()))
end

-- Escala de la ventana: la elegida, sin pasarse del tamano de la pantalla
function W:ApplyScale()
    if not frame then return end
    local want = math.max(SCALE_MIN, math.min(SCALE_MAX, db().windowScale or 1))
    local pw, ph = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
    if pw > 0 and ph > 0 then want = math.min(want, pw * 0.98 / WIN_W, ph * 0.96 / WIN_H) end
    frame:SetScale(math.max(0.5, want))
end

local function Create()
    frame = CreateFrame("Frame", "CentinelaCDMWindow", UIParent)
    frame:SetWidth(WIN_W); frame:SetHeight(WIN_H)
    W:ApplyScale()
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetMovable(true); frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    Flat(frame, 0.06, 0.06, 0.07, 0.97, 0, 0, 0, 1)
    if C.Skin.ForeverStyle then C.Skin:ForeverStyle(frame, "big") end
    tinsert(UISpecialFrames, "CentinelaCDMWindow")
    M().window = frame

    -- cabecera
    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 1, -1); header:SetPoint("TOPRIGHT", -1, -1); header:SetHeight(HEADER_H)
    header.bg = header:CreateTexture(nil, "BACKGROUND"); header.bg:SetAllPoints(); header.bg:SetTexture(WHITE)
    frame.header = header
    local logo = CreateFrame("Frame", nil, header)
    logo:SetWidth(32); logo:SetHeight(32); logo:SetPoint("LEFT", 12, 0)
    logo.tex = logo:CreateTexture(nil, "ARTWORK"); logo.tex:SetPoint("TOPLEFT", 2, -2); logo.tex:SetPoint("BOTTOMRIGHT", -2, 2)
    logo.tex:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01"); logo.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.logo = logo
    frame.title = Text(header, "", 20)
    frame.title:SetPoint("LEFT", logo, "RIGHT", 12, 0)
    local close = Button(header, "X", 28, 26, function() frame:Hide() end)
    close:SetPoint("RIGHT", -12, 0)
    local profile = CreateFrame("Frame", nil, header)
    profile:SetHeight(26); profile:SetWidth(260); profile:SetPoint("RIGHT", close, "LEFT", -8, 0)
    Flat(profile, 0.1, 0.1, 0.11, 1, 0.3, 0.3, 0.33, 1)
    profile.text = Text(profile, "", 12)
    profile.text:SetPoint("CENTER", 0, 0); profile.text:SetJustifyH("CENTER")
    frame.profile = profile
    -- escala de la ventana (se aplica al soltar, para que la ventana no salte mientras arrastras)
    local sc = Slider(header, L.CDMW_WINDOW_SCALE, SCALE_MIN, SCALE_MAX, 0.05, function() return db().windowScale or 1 end,
        function(v) db().windowScale = v end, 200)
    sc:SetPoint("RIGHT", profile, "LEFT", -24, -4)
    sc:SetScript("OnMouseUp", function() W:ApplyScale() end)
    frame.scaleSlider = sc
    for i, def in ipairs({ { "-", -0.1 }, { "+", 0.1 } }) do
        local b = Button(header, def[1], 22, 22, function()
            db().windowScale = math.max(SCALE_MIN, math.min(SCALE_MAX, (db().windowScale or 1) + def[2]))
            sc:SetValue(db().windowScale)
            W:ApplyScale()
        end)
        if i == 1 then b:SetPoint("RIGHT", sc, "LEFT", -6, 0) else b:SetPoint("LEFT", sc, "RIGHT", 6, 0) end
    end

    -- barra lateral
    local side = CreateFrame("Frame", nil, frame)
    side:SetPoint("TOPLEFT", 1, -(HEADER_H + 1)); side:SetPoint("BOTTOMLEFT", 1, FOOTER_H)
    side:SetWidth(SIDE_W)
    side.bg = side:CreateTexture(nil, "BACKGROUND"); side.bg:SetAllPoints(); C.SetColor(side.bg, S.C.panel[1], S.C.panel[2], S.C.panel[3], 1)
    local y = -14
    for _, it in ipairs(SIDE) do
        if it.section then
            local fs = Text(side, string.upper(L[it.section]), 11, 0.55, 0.57, 0.62)
            fs:SetPoint("TOPLEFT", 14, y)
            W.targets.sideTitle = fs
            frame.sideTitle = fs
            y = y - 22
        elseif it.sep then
            local t = side:CreateTexture(nil, "ARTWORK"); C.SetColor(t, S.C.border2[1], S.C.border2[2], S.C.border2[3], 1); t:SetHeight(1)
            t:SetPoint("TOPLEFT", 12, y - 10); t:SetPoint("TOPRIGHT", -12, y - 10)
            y = y - 22
        else
            local b = CreateFrame("Button", nil, side)
            b:SetHeight(32); b:SetPoint("TOPLEFT", 0, y); b:SetPoint("TOPRIGHT", 0, y)
            b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); b.bg:Hide()
            b.bar = b:CreateTexture(nil, "ARTWORK"); b.bar:SetPoint("TOPLEFT"); b.bar:SetPoint("BOTTOMLEFT"); b.bar:SetWidth(3); b.bar:Hide()
            local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); C.SetColor(hl, 1, 1, 1, 0.05)
            b.text = Text(b, L[it.label or GROUP_TITLE[it.key]], 14)
            b.text:SetPoint("LEFT", 14, 0)
            if not it.label then
                b.count = Text(b, "0", 12, 0.6, 0.6, 0.62)
                b.count:SetPoint("RIGHT", -14, 0)
            end
            b.key = it.key
            b:SetScript("OnClick", function() W:ShowPage(it.key) end)
            sideButtons[#sideButtons + 1] = b
            if it.key == "essential" then frame.firstBar = b end
            y = y - 34
        end
    end
    local tourBtn = Button(side, L.CDMW_TOUR, SIDE_W - 24, 24, function() W:StartTour() end)
    tourBtn:SetPoint("BOTTOM", 0, 12)

    -- contenido
    content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", SIDE_W + 1, -(HEADER_H + 1))
    content:SetPoint("BOTTOMRIGHT", -1, FOOTER_H)

    -- pie
    local foot = CreateFrame("Frame", nil, frame)
    foot:SetPoint("BOTTOMLEFT", 1, 1); foot:SetPoint("BOTTOMRIGHT", -1, 1); foot:SetHeight(FOOTER_H - 1)
    foot.bg = foot:CreateTexture(nil, "BACKGROUND"); foot.bg:SetAllPoints(); C.SetColor(foot.bg, S.C.bg[1], S.C.bg[2], S.C.bg[3], 1)
    local f1 = Text(foot, L.CDMW_FOOT_LEFT, 11, 0.55, 0.55, 0.58); f1:SetPoint("LEFT", 12, 0)
    local f2 = Text(foot, L.CDMW_FOOT_RIGHT, 11, 0.55, 0.55, 0.58); f2:SetPoint("RIGHT", -12, 0); f2:SetJustifyH("RIGHT")

    frame:SetScript("OnShow", function() M():Update(true) end)
    frame:SetScript("OnHide", function()
        if W.tour then W.tour:Hide() end
        if ColorPickerFrame and ColorPickerFrame:IsShown() then ColorPickerFrame:Hide() end
        M():Update(true)
    end)
    W:Restyle()
    frame:Hide()
end

-- Colores de acento de la ventana
function W:Restyle()
    if not frame then return end
    local a = Accent()
    C.SetColor(frame.header.bg, S.C.panel[1], S.C.panel[2], S.C.panel[3], 1)
    if C.SetGradient then
        C.SetGradient(frame.header.bg, "HORIZONTAL", a[1] * 0.22, a[2] * 0.22, a[3] * 0.22, 1, S.C.panel[1], S.C.panel[2], S.C.panel[3], 1)
    end
    if not frame.header.line then frame.header.line = S:AccentLine(frame.header, "BOTTOM", 1) end
    C.SetColor(frame.header.line, a[1], a[2], a[3], 0.8)
    Flat(frame.logo, 0, 0, 0, 1, a[1], a[2], a[3], 1)
    local hex = string.format("%02x%02x%02x", a[1] * 255, a[2] * 255, a[3] * 255)
    frame.title:SetText(string.format(L.CDMW_TITLE, hex))
    for k, p in pairs(W.pages) do p:Hide(); W.pages[k] = nil end
    if frame:IsShown() then W:ShowPage(W.current or "essential") end
    W:RefreshSide()
end

function W:Open(key)
    if not M().stack then -- el gestor no pudo iniciarse (ver /cen y BugSack)
        C:Print("|cffff5555" .. L.MSG_INIT_FAILED .. "|r CDM")
        return
    end
    if not frame then Create() end
    if not M().ready then M().ready = true; M():Refresh() end
    frame:Show()
    W:UpdateProfile()
    W:Rebuild()
    W:ShowPage(key or W.current or "essential")
    if not db().tourDone then W:StartTour() end
end

function W:Toggle()
    if frame and frame:IsShown() then frame:Hide() else W:Open() end
end

-------------------------------------------------------------------------------
-- Guia de primeros pasos
-------------------------------------------------------------------------------
local TOUR = {
    { page = "essential", target = function() return frame.sideTitle end, key = "WELCOME" },
    { page = "essential", target = function() return frame.firstBar end, key = "BARS" },
    { page = "essential", target = function() return W.targets.add end, key = "ADD" },
    { page = "essential", target = function() return W.targets.strip end, key = "DRAG" },
    { page = "layout", target = function() return W.targets.tiles end, key = "LAYOUT" },
    { page = "look", target = function() return W.targets.design end, key = "LOOK" },
    { page = "layout", target = function() return W.targets.unlock end, key = "MOVE" },
}

function W:StartTour()
    if not frame then return end
    if not W.tour then
        local t = CreateFrame("Frame", nil, frame)
        t:SetFrameStrata("FULLSCREEN_DIALOG")
        t:SetWidth(330); t:SetHeight(140)
        t.title = Text(t, "", 13)
        t.title:SetPoint("TOPLEFT", 12, -10)
        t.step = Text(t, "", 12, 0.7, 0.7, 0.72)
        t.step:SetPoint("TOPRIGHT", -12, -10); t.step:SetJustifyH("RIGHT")
        t.body = Text(t, "", 12)
        t.body:SetPoint("TOPLEFT", 12, -32); t.body:SetWidth(306); t.body:SetJustifyV("TOP")
        t.skip = Button(t, L.CDMW_TOUR_SKIP, 96, 22, function() W:EndTour() end)
        t.skip:SetPoint("BOTTOMLEFT", 10, 10)
        t.next = Button(t, L.CDMW_TOUR_NEXT, 80, 22, function() W:TourStep(W.tourIndex + 1) end, "accent")
        t.next:SetPoint("BOTTOMRIGHT", -10, 10)
        t.back = Button(t, L.CDMW_TOUR_BACK, 80, 22, function() W:TourStep(W.tourIndex - 1) end)
        t.back:SetPoint("RIGHT", t.next, "LEFT", -6, 0)
        local hl = CreateFrame("Frame", nil, frame)
        hl:SetFrameStrata("FULLSCREEN_DIALOG")
        hl:SetBackdrop({ edgeFile = WHITE, edgeSize = 2 })
        local acc = 0
        hl:SetScript("OnUpdate", function(self, el) acc = acc + el; self:SetAlpha(0.55 + 0.45 * math.abs(math.sin(acc * 3))) end)
        t.hl = hl
        t:SetScript("OnHide", function() hl:Hide() end)
        W.tour = t
    end
    W:TourStep(1)
end

function W:TourStep(i)
    if i < 1 then return end
    if i > #TOUR then W:EndTour() return end
    W.tourIndex = i
    local step, t = TOUR[i], W.tour
    W:ShowPage(step.page)
    local a = Accent()
    Flat(t, 0.06, 0.06, 0.07, 0.98, a[1], a[2], a[3], 1)
    t.title:SetText(string.upper(L["CDMW_TOUR_" .. step.key .. "_T"])); t.title:SetTextColor(a[1], a[2], a[3])
    t.step:SetText(string.format(L.CDMW_TOUR_STEP, i, #TOUR))
    t.body:SetText(L["CDMW_TOUR_" .. step.key])
    t.next:SetLabel(i == #TOUR and L.CDMW_TOUR_DONE or L.CDMW_TOUR_NEXT)
    if i == 1 then t.back:Hide() else t.back:Show() end
    local target = step.target()
    t:ClearAllPoints()
    t.hl:ClearAllPoints()
    if target then
        t.hl:SetBackdropBorderColor(a[1], a[2], a[3], 1)
        t.hl:SetPoint("TOPLEFT", target, "TOPLEFT", -4, 4); t.hl:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 4, -4)
        t.hl:Show()
        -- dentro del objetivo si es grande; si no, debajo o encima segun el espacio
        local th, tb, fb = target:GetHeight() or 0, target:GetBottom() or 0, frame:GetBottom() or 0
        if th > 180 then
            t:SetPoint("TOPRIGHT", target, "TOPRIGHT", -10, -30)
        elseif tb - 160 > fb then
            t:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 0, -12)
        else
            t:SetPoint("BOTTOMLEFT", target, "TOPLEFT", 0, 12)
        end
    else
        t.hl:Hide()
        t:SetPoint("CENTER", frame, "CENTER")
    end
    t:Show()
end

function W:EndTour()
    db().tourDone = true
    if W.tour then W.tour:Hide() end
end

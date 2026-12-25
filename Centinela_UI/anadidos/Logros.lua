--[[
    Centinela UI - Logros (3.3.5): ventana nueva con el diseño Forever
      * Cabecera: escudo con tus puntos, «N de M logros» con barra dorada, buscador y filtro (todos / hechos / pendientes)
      * Izquierda: Resumen, categorías que se pliegan (con su barra de progreso) y Estadísticas
      * Derecha: tarjetas de logro con icono, puntos, fecha, progreso; clic = ver los criterios,
        Mayús + clic = enlazar en el chat, botón del ojo = seguir en pantalla
      * Resumen: últimos logros conseguidos y el progreso de cada categoría
    La tecla Y, los enlaces del chat y el seguimiento abren esta ventana; «Ventana clásica» abre la de Blizzard
    (la comparación con otro jugador sigue siendo la de Blizzard). Se apaga con cenAchievements = false.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI

local isES = GetLocale() == "esES" or GetLocale() == "esMX"
local T = isES and {
    TITLE = "Logros", SUMMARY = "Resumen", STATS = "Estadísticas", POINTS = "%s puntos", COUNT = "%d de %d logros",
    ALL = "Todos", DONE = "Conseguidos", TODO = "Pendientes", SEARCH = "Buscar logro", CLASSIC = "Ventana clásica",
    RECENT = "Últimos logros", PROGRESS = "Progreso por categoría", NONE = "No hay logros que mostrar.",
    TRACK = "Seguir en pantalla", UNTRACK = "Dejar de seguir", REWARD = "Recompensa: ", RESULTS = "Resultados de «%s»",
    HINT = "Clic: ver criterios · Mayús + clic: enlazar en el chat", EARNED = "%d/%d/%02d", CRITERIA = "%d / %d",
} or {
    TITLE = "Achievements", SUMMARY = "Summary", STATS = "Statistics", POINTS = "%s points", COUNT = "%d of %d achievements",
    ALL = "All", DONE = "Earned", TODO = "Incomplete", SEARCH = "Search achievement", CLASSIC = "Classic window",
    RECENT = "Recent achievements", PROGRESS = "Progress by category", NONE = "No achievements to show.",
    TRACK = "Track on screen", UNTRACK = "Stop tracking", REWARD = "Reward: ", RESULTS = "Results for \"%s\"",
    HINT = "Click: show criteria · Shift-click: link in chat", EARNED = "%d/%d/%02d", CRITERIA = "%d / %d",
}

local W8 = "Interface\\Buttons\\WHITE8X8"
local SHIELD = "Interface\\AchievementFrame\\UI-Achievement-Shields"
local RING = "Interface\\AddOns\\Centinela_UI\\Media\\forever_ring"
local W, H, NAV_W = 980, 640, 240
local CARD_H, CRIT_H = 70, 16

local function cfg() return (addon.db and addon.db.profile) or {} end
local function enabled() return cfg().cenAchievements ~= false end
local function Shown(f, v) if v then f:Show() else f:Hide() end end
local function Grad(t, o, r1, g1, b1, a1, r2, g2, b2, a2)
    t:SetTexture(W8)
    if t.SetGradientAlpha then t:SetGradientAlpha(o, r1, g1, b1, a1, r2, g2, b2, a2) else t:SetVertexColor(r1, g1, b1, (a1 + a2) / 2) end
end
local function Num(n)
    local s = tostring(n or 0)
    while true do local k; s, k = s:gsub("^(%d+)(%d%d%d)", "%1.%2"); if k == 0 then break end end
    return s
end

-------------------------------------------------------------------------------
-- Datos
-------------------------------------------------------------------------------
local A = {}
addon.Achievements = A
local frame, nav, list, summary
local current = "summary"      -- "summary", id de categoría o "search"
local filter = "all"
local expanded, open = {}, {}  -- categorías abiertas en la lista; logros con los criterios a la vista
local statsMode = false
local pendingAch

local function Children(parentID, stats)
    local out = {}
    for _, id in ipairs((stats and GetStatisticsCategoryList or GetCategoryList)() or {}) do
        local _, parent = GetCategoryInfo(id)
        if parent == parentID then out[#out + 1] = id end
    end
    return out
end

-- total y conseguidos de una categoría y sus hijas
local function CatProgress(id)
    local total, done = GetCategoryNumAchievements(id)
    total, done = total or 0, done or 0
    for _, c in ipairs(Children(id)) do
        local t, d = GetCategoryNumAchievements(c)
        total, done = total + (t or 0), done + (d or 0)
    end
    return total, done
end

local function Info(cat, i)
    local id, name, points, completed, month, day, year, desc, flags, icon, reward
    if i then id, name, points, completed, month, day, year, desc, flags, icon, reward = GetAchievementInfo(cat, i)
    else id, name, points, completed, month, day, year, desc, flags, icon, reward = GetAchievementInfo(cat) end
    if not id then return nil end
    return { id = id, name = name, points = points, done = completed, month = month, day = day, year = year,
             desc = desc, flags = flags, icon = icon, reward = reward }
end

local function Passes(a)
    if filter == "done" then return a.done end
    if filter == "todo" then return not a.done end
    return true
end

local function CategoryItems(cat)
    local out = {}
    local n = GetCategoryNumAchievements(cat) or 0
    for i = 1, n do
        local a = Info(cat, i)
        if a and (statsMode or Passes(a)) then out[#out + 1] = a end
    end
    return out
end

local function SearchItems(text)
    local out, seen = {}, {}
    text = text:lower()
    for _, cat in ipairs(GetCategoryList() or {}) do
        for i = 1, (GetCategoryNumAchievements(cat) or 0) do
            local a = Info(cat, i)
            if a and not seen[a.id] and Passes(a) and ((a.name or ""):lower():find(text, 1, true) or (a.desc or ""):lower():find(text, 1, true)) then
                seen[a.id] = true
                out[#out + 1] = a
                if #out >= 120 then return out end
            end
        end
    end
    return out
end

-- progreso: barra si el logro es de cantidad, «n de m» si tiene varios criterios
local function Progress(id)
    local n = GetAchievementNumCriteria(id) or 0
    if n == 0 then return nil end
    if n == 1 then
        local _, _, _, quantity, req, _, flags, _, qstr = GetAchievementCriteriaInfo(id, 1)
        if req and req > 1 then return quantity or 0, req, qstr end
        return nil
    end
    local done = 0
    for i = 1, n do local _, _, c = GetAchievementCriteriaInfo(id, i); if c then done = done + 1 end end
    return done, n
end

-------------------------------------------------------------------------------
-- Piezas
-------------------------------------------------------------------------------
local function MakeScroll(parent, name, step)
    local sf = CreateFrame("ScrollFrame", name, parent)
    sf.child = CreateFrame("Frame", nil, sf)
    sf.child:SetHeight(1)
    sf:SetScrollChild(sf.child)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnSizeChanged", function(self, w) self.child:SetWidth(math.max(1, w)) end)
    FUI.CreateScrollBar(parent, { scrollFrame = sf, step = step or 40 })
    return sf
end

local function Bar(parent, h)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(h or 8)
    b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetTexture(W8); b.bg:SetVertexColor(0, 0, 0, 0.75); b.bg:SetAllPoints()
    b.fill = b:CreateTexture(nil, "ARTWORK"); Grad(b.fill, "HORIZONTAL", 0.72, 0.48, 0.10, 1, 1, 0.84, 0.36, 1)
    b.fill:SetPoint("TOPLEFT", 1, -1); b.fill:SetPoint("BOTTOMLEFT", 1, 1)
    b.shine = b:CreateTexture(nil, "OVERLAY"); Grad(b.shine, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.2)
    b.shine:SetPoint("TOPLEFT", b.fill, "TOPLEFT"); b.shine:SetPoint("TOPRIGHT", b.fill, "TOPRIGHT"); b.shine:SetHeight(math.max(1, (h or 8) / 2))
    b.edge = b:CreateTexture(nil, "BORDER"); b.edge:SetTexture(W8); b.edge:SetVertexColor(0.55, 0.43, 0.2, 0.8)
    b.edge:SetPoint("TOPLEFT", -1, 1); b.edge:SetPoint("BOTTOMRIGHT", 1, -1)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.text:SetPoint("CENTER", 0, 1)
    function b:Set(v, max, txt)
        local w = (self:GetWidth() or 0) - 2
        local f = (max and max > 0) and math.min(1, v / max) or 0
        self.fill:SetWidth(math.max(0.01, w * f)); Shown(self.fill, f > 0); Shown(self.shine, f > 0)
        self.text:SetText(txt or "")
    end
    return b
end

-------------------------------------------------------------------------------
-- Tarjetas
-------------------------------------------------------------------------------
local cards = {}
local Refresh

local function Card(i)
    if cards[i] then return cards[i] end
    local c = CreateFrame("Button", nil, list.child)
    c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    c.bg = c:CreateTexture(nil, "BACKGROUND", nil, -6); c.bg:SetPoint("TOPLEFT", 2, -2); c.bg:SetPoint("BOTTOMRIGHT", -2, 2)
    c.water = c:CreateTexture(nil, "BACKGROUND", nil, -5); c.water:SetWidth(90); c.water:SetHeight(90)
    c.water:SetPoint("TOPRIGHT", -80, 10); c.water:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    c.band = c:CreateTexture(nil, "BACKGROUND", nil, -4); c.band:SetPoint("TOPLEFT", 2, -2); c.band:SetPoint("TOPRIGHT", -2, -2); c.band:SetHeight(24)
    c.edge = c:CreateTexture(nil, "BORDER"); c.edge:SetTexture(W8); c.edge:SetWidth(3)
    c.edge:SetPoint("TOPLEFT", 2, -2); c.edge:SetPoint("BOTTOMLEFT", 2, 2)
    c.line = c:CreateTexture(nil, "BORDER"); c.line:SetTexture(W8); c.line:SetHeight(1)
    c.line:SetPoint("BOTTOMLEFT", 2, 2); c.line:SetPoint("BOTTOMRIGHT", -2, 2)
    c.icon = c:CreateTexture(nil, "ARTWORK"); c.icon:SetWidth(46); c.icon:SetHeight(46)
    c.icon:SetPoint("TOPLEFT", 14, -12); c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    c.ring = c:CreateTexture(nil, "OVERLAY"); c.ring:SetTexture(RING)
    c.ring:SetPoint("TOPLEFT", c.icon, "TOPLEFT", -7, 7); c.ring:SetPoint("BOTTOMRIGHT", c.icon, "BOTTOMRIGHT", 7, -7)
    c.name = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    c.name:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 14, 2); c.name:SetPoint("RIGHT", -96, 0); c.name:SetJustifyH("LEFT")
    c.desc = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.desc:SetPoint("TOPLEFT", c.name, "BOTTOMLEFT", 0, -4); c.desc:SetPoint("RIGHT", -96, 0); c.desc:SetJustifyH("LEFT")
    c.reward = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    c.reward:SetPoint("TOPLEFT", c.desc, "BOTTOMLEFT", 0, -3); c.reward:SetJustifyH("LEFT"); c.reward:SetTextColor(0.4, 0.85, 1)
    c.bar = Bar(c, 12); c.bar:SetWidth(240)
    c.shield = c:CreateTexture(nil, "ARTWORK"); c.shield:SetTexture(SHIELD); c.shield:SetWidth(46); c.shield:SetHeight(42)
    c.shield:SetPoint("TOPRIGHT", -20, -8)
    c.points = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); c.points:SetPoint("CENTER", c.shield, "CENTER", 0, 2)
    c.date = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); c.date:SetPoint("TOP", c.shield, "BOTTOM", 0, -2)
    c.date:SetTextColor(0.85, 0.85, 0.85)
    c.track = CreateFrame("Button", nil, c)
    c.track:SetWidth(18); c.track:SetHeight(18); c.track:SetPoint("TOPRIGHT", -4, -6)
    c.track.t = c.track:CreateTexture(nil, "ARTWORK"); c.track.t:SetAllPoints()
    c.track.t:SetTexture("Interface\\Minimap\\Tracking\\None")
    c.track:SetScript("OnClick", function(self)
        local id = self:GetParent().id
        if IsTrackedAchievement(id) then RemoveTrackedAchievement(id)
        elseif GetNumTrackedAchievements() < (WATCHFRAME_MAXACHIEVEMENTS or 10) then AddTrackedAchievement(id) end
        Refresh()
    end)
    c.track:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(IsTrackedAchievement(self:GetParent().id) and T.UNTRACK or T.TRACK, 1, 1, 1); GameTooltip:Show()
    end)
    c.track:SetScript("OnLeave", function() GameTooltip:Hide() end)
    c.crit = {}
    c:SetHighlightTexture(W8)
    c:GetHighlightTexture():SetVertexColor(1, 0.82, 0.3, 0.06)
    c:SetScript("OnClick", function(self)
        if IsModifiedClick("CHATLINK") and ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then
            ChatEdit_InsertLink(GetAchievementLink(self.id)) return
        elseif IsShiftKeyDown() and ChatFrame1EditBox then
            ChatEdit_ActivateChat(ChatFrame1EditBox); ChatEdit_InsertLink(GetAchievementLink(self.id)) return
        end
        if statsMode then return end
        open[self.id] = not open[self.id] or nil
        PlaySound(open[self.id] and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff")
        Refresh()
    end)
    c:SetScript("OnEnter", function(self)
        if statsMode then return end
        GameTooltip:SetOwner(self, "ANCHOR_NONE"); GameTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT", 4, 0)
        GameTooltip:AddLine(self.aname or "", 1, 0.82, 0); GameTooltip:AddLine(T.HINT, 0.8, 0.8, 0.8); GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    cards[i] = c
    return c
end

local function CritLine(c, j)
    local l = c.crit[j]
    if l then return l end
    l = CreateFrame("Frame", nil, c)
    l:SetHeight(CRIT_H)
    l.mark = l:CreateTexture(nil, "ARTWORK"); l.mark:SetWidth(14); l.mark:SetHeight(14); l.mark:SetPoint("LEFT")
    l.text = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l.text:SetPoint("LEFT", l.mark, "RIGHT", 4, 0)
    l.text:SetPoint("RIGHT"); l.text:SetJustifyH("LEFT")
    c.crit[j] = l
    return l
end

local function PaintCard(c, a, y, width)
    c.id, c.aname = a.id, a.name
    c:ClearAllPoints(); c:SetPoint("TOPLEFT", 0, -y); c:SetWidth(width)
    c.icon:SetTexture(a.icon); c.water:SetTexture(a.icon)
    c.name:SetText(a.name); c.desc:SetText(a.desc or "")
    c.icon:SetDesaturated(not a.done and not statsMode); c.water:SetDesaturated(not a.done)
    if statsMode then
        c.shield:Hide(); c.date:Hide(); c.track:Hide(); c.reward:SetText(""); c.bar:Hide()
        c.points:ClearAllPoints(); c.points:SetPoint("RIGHT", -18, 0)
        c.points:SetFontObject(GameFontHighlightLarge)
        c.points:SetText(GetStatistic(a.id) or "--")
        Grad(c.bg, "VERTICAL", 0.05, 0.05, 0.055, 0.94, 0.09, 0.085, 0.08, 0.94)
        Grad(c.band, "HORIZONTAL", 1, 0.78, 0.25, 0.08, 1, 0.78, 0.25, 0)
        c.edge:SetVertexColor(0.6, 0.48, 0.22, 1); c.line:SetVertexColor(0.6, 0.48, 0.22, 0.3); c.water:SetAlpha(0)
        c.name:SetTextColor(1, 0.82, 0)
        for _, l in ipairs(c.crit) do l:Hide() end
        c:SetHeight(44); c.icon:SetWidth(30); c.icon:SetHeight(30); c.icon:SetPoint("TOPLEFT", 12, -7)
        c.ring:Hide()
        return 44
    end
    c.icon:SetWidth(46); c.icon:SetHeight(46); c.icon:SetPoint("TOPLEFT", 14, -12); c.ring:Show()
    c.points:ClearAllPoints(); c.points:SetPoint("CENTER", c.shield, "CENTER", 0, 2); c.points:SetFontObject(GameFontHighlight)
    c.shield:Show(); c.track:Show()
    c.points:SetText(a.points and a.points > 0 and a.points or "")
    c.shield:SetTexCoord(0, 0.5, a.done and 0 or 0.5, a.done and 0.5 or 1)
    c.shield:SetAlpha(a.points and a.points > 0 and 1 or 0)
    c.track.t:SetVertexColor(1, 1, 1, IsTrackedAchievement(a.id) and 1 or 0.3)
    Shown(c.track, not a.done)
    if a.done then
        c.date:Show(); c.date:SetFormattedText(T.EARNED, a.day or 0, a.month or 0, a.year or 0)
        Grad(c.bg, "VERTICAL", 0.07, 0.055, 0.03, 0.96, 0.15, 0.11, 0.05, 0.96)
        Grad(c.band, "HORIZONTAL", 1, 0.78, 0.25, 0.24, 1, 0.78, 0.25, 0)
        c.edge:SetVertexColor(1, 0.78, 0.25, 1); c.line:SetVertexColor(1, 0.78, 0.25, 0.4); c.water:SetAlpha(0.16)
        c.name:SetTextColor(1, 0.9, 0.6); c.desc:SetTextColor(0.9, 0.85, 0.72)
    else
        c.date:Hide()
        Grad(c.bg, "VERTICAL", 0.04, 0.04, 0.045, 0.94, 0.08, 0.08, 0.09, 0.94)
        Grad(c.band, "HORIZONTAL", 0.6, 0.62, 0.7, 0.10, 0.6, 0.62, 0.7, 0)
        c.edge:SetVertexColor(0.42, 0.44, 0.5, 1); c.line:SetVertexColor(0.42, 0.44, 0.5, 0.3); c.water:SetAlpha(0.07)
        c.name:SetTextColor(0.85, 0.85, 0.88); c.desc:SetTextColor(0.75, 0.75, 0.78)
    end
    c.reward:SetText(a.reward and a.reward ~= "" and a.reward or "")
    local h = CARD_H
    -- progreso
    local v, max, qstr = Progress(a.id)
    if v and not a.done then
        c.bar:Show(); c.bar:ClearAllPoints()
        c.bar:SetPoint("TOPLEFT", c.reward:GetText() ~= "" and c.reward or c.desc, "BOTTOMLEFT", 0, -5)
        c.bar:Set(v, max, qstr or string.format(T.CRITERIA, v, max))
        h = h + 14
    else
        c.bar:Hide()
    end
    if c.reward:GetText() ~= "" then h = h + 10 end
    -- criterios abiertos, en dos columnas
    local n = (open[a.id] and GetAchievementNumCriteria(a.id)) or 0
    local colW = (width - 100) / 2
    for j = 1, n do
        local text, _, done = GetAchievementCriteriaInfo(a.id, j)
        local l = CritLine(c, j)
        l:ClearAllPoints()
        local col, row = (j - 1) % 2, math.floor((j - 1) / 2)
        l:SetPoint("TOPLEFT", c, "TOPLEFT", 74 + col * colW, -(h - 4) - row * CRIT_H)
        l:SetWidth(colW - 8)
        l.text:SetText(text or "")
        if done or a.done then
            l.mark:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready"); l.text:SetTextColor(0.55, 1, 0.55)
        else
            l.mark:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady"); l.text:SetTextColor(0.7, 0.7, 0.7)
        end
        l:Show()
    end
    for j = n + 1, #c.crit do c.crit[j]:Hide() end
    if n > 0 then h = h + math.ceil(n / 2) * CRIT_H + 6 end
    c:SetHeight(h)
    return h
end

local function ShowList(items)
    local width = list:GetWidth() - 4
    local y = 0
    for i, a in ipairs(items) do
        local c = Card(i)
        y = y + PaintCard(c, a, y, width) + 4
        c:Show()
        if pendingAch and a.id == pendingAch then
            pendingAch = nil
            local target = y
            addon:After(0.05, function() list:SetVerticalScroll(math.max(0, math.min(list:GetVerticalScrollRange(), target - 140))) end)
        end
    end
    for i = #items + 1, #cards do cards[i]:Hide() end
    list.child:SetHeight(math.max(1, y))
    Shown(list.empty, #items == 0)
end

-------------------------------------------------------------------------------
-- Resumen
-------------------------------------------------------------------------------
local function ShowSummary()
    local s = summary
    local ids = { GetLatestCompletedAchievements() }
    for i, row in ipairs(s.recent) do
        local id = ids[i]
        if id then
            local a = Info(id)
            row.icon:SetTexture(a.icon); row.name:SetText(a.name)
            row.date:SetFormattedText(T.EARNED, a.day or 0, a.month or 0, a.year or 0)
            row.points:SetText(a.points or ""); row.id = id
            row:Show()
        else row:Hide() end
    end
    local cats = Children(-1)
    for i, cb in ipairs(s.cats) do
        local id = cats[i]
        if id then
            local title = GetCategoryInfo(id)
            local t, d = CatProgress(id)
            cb.label:SetText(title)
            cb.bar:Set(d, t, d .. " / " .. t)
            cb.id = id
            cb:Show()
        else cb:Hide() end
    end
end

-------------------------------------------------------------------------------
-- Navegación
-------------------------------------------------------------------------------
local navRows = {}
local function NavRow(i)
    if navRows[i] then return navRows[i] end
    local b = CreateFrame("Button", nil, nav.child)
    b:SetHeight(26)
    b.sel = b:CreateTexture(nil, "BACKGROUND"); b.sel:SetAllPoints()
    b.bar = b:CreateTexture(nil, "BORDER"); b.bar:SetTexture(W8); b.bar:SetWidth(3)
    b.bar:SetPoint("TOPLEFT", 0, -1); b.bar:SetPoint("BOTTOMLEFT", 0, 1)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal"); b.text:SetJustifyH("LEFT")
    b.arrow = b:CreateFontString(nil, "OVERLAY", "GameFontNormal"); b.arrow:SetPoint("RIGHT", -6, 0)
    b.prog = Bar(b, 3); b.prog.text:Hide()
    b:SetHighlightTexture(W8); b:GetHighlightTexture():SetVertexColor(1, 0.82, 0.3, 0.08)
    b:SetScript("OnClick", function(self)
        local e = self.entry
        if e.toggle then expanded[e.toggle] = not expanded[e.toggle] end
        if e.stats ~= nil then statsMode = e.stats end
        current = e.key
        if frame.search then frame.search:SetText(""); frame.search:ClearFocus() end
        if list then list:SetVerticalScroll(0) end
        PlaySound("igMainMenuOptionCheckBoxOn")
        Refresh()
    end)
    navRows[i] = b
    return b
end

local function NavEntries()
    local out = { { key = "summary", text = T.SUMMARY, level = 0, stats = false } }
    for _, id in ipairs(Children(-1)) do
        local kids = Children(id)
        local t, d = CatProgress(id)
        out[#out + 1] = { key = id, text = GetCategoryInfo(id), level = 0, toggle = #kids > 0 and id or nil, stats = false, total = t, done = d }
        if expanded[id] then
            for _, k in ipairs(kids) do
                local kt, kd = GetCategoryNumAchievements(k)
                out[#out + 1] = { key = k, text = GetCategoryInfo(k), level = 1, stats = false, total = kt, done = kd }
            end
        end
    end
    out[#out + 1] = { header = T.STATS }
    for _, id in ipairs(Children(-1, true)) do
        local kids = Children(id, true)
        out[#out + 1] = { key = id, text = GetCategoryInfo(id), level = 0, toggle = #kids > 0 and ("s" .. id) or nil, stats = true }
        if expanded["s" .. id] then
            for _, k in ipairs(kids) do out[#out + 1] = { key = k, text = GetCategoryInfo(k), level = 1, stats = true } end
        end
    end
    return out
end

local function ShowNav()
    local y, w = 0, nav:GetWidth() - 4
    for i, e in ipairs(NavEntries()) do
        local b = NavRow(i)
        b.entry = e
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 0, -y); b:SetWidth(w)
        if e.header then
            b:EnableMouse(false); b:SetHeight(30)
            b.sel:SetTexture(W8); b.sel:SetVertexColor(0, 0, 0, 0)
            b.bar:Hide(); b.arrow:SetText(""); b.prog:Hide()
            b.text:SetFontObject(GameFontHighlight); b.text:ClearAllPoints(); b.text:SetPoint("BOTTOMLEFT", 6, 4)
            b.text:SetText(e.header); b.text:SetTextColor(1, 0.82, 0)
            y = y + 32
        else
            b:EnableMouse(true)
            local on = e.key == current and (e.stats == statsMode or e.key == "summary")
            local sub = e.level == 1
            b:SetHeight(sub and 22 or 28)
            b.text:SetFontObject(sub and GameFontHighlightSmall or GameFontNormal)
            b.text:ClearAllPoints(); b.text:SetPoint("LEFT", sub and 20 or 10, e.total and 2 or 0); b.text:SetPoint("RIGHT", -22, 0)
            b.text:SetText(e.text)
            if on then
                Grad(b.sel, "HORIZONTAL", 0.55, 0.40, 0.10, 0.6, 0.20, 0.14, 0.04, 0.25)
                b.bar:SetVertexColor(1, 0.78, 0.25, 1); b.text:SetTextColor(1, 1, 1)
            else
                Grad(b.sel, "HORIZONTAL", 0.10, 0.09, 0.08, sub and 0.5 or 0.85, 0.05, 0.05, 0.05, sub and 0.25 or 0.5)
                b.bar:SetVertexColor(sub and 0.35 or 0.6, sub and 0.3 or 0.46, 0.2, 1)
                if sub then b.text:SetTextColor(0.85, 0.85, 0.85) else b.text:SetTextColor(1, 0.82, 0.25) end
            end
            b.bar:Show()
            b.arrow:SetText(e.toggle and (expanded[e.toggle] and "–" or "+") or "")
            if e.total and e.total > 0 and not sub then
                b.prog:Show(); b.prog:ClearAllPoints()
                b.prog:SetPoint("BOTTOMLEFT", 10, 4); b.prog:SetPoint("BOTTOMRIGHT", -22, 4)
                b.prog:Set(e.done, e.total)
            else b.prog:Hide() end
            y = y + (sub and 23 or 30)
        end
        b:Show()
    end
    for i = #NavEntries() + 1, #navRows do navRows[i]:Hide() end
    nav.child:SetHeight(math.max(1, y))
end

-------------------------------------------------------------------------------
-- Pintar todo
-------------------------------------------------------------------------------
function Refresh()
    if not frame or not frame:IsShown() then return end
    local total, done = GetNumCompletedAchievements()
    frame.points:SetFormattedText(T.POINTS, Num(GetTotalAchievementPoints()))
    frame.count:SetFormattedText(T.COUNT, done or 0, total or 0)
    frame.bar:Set(done or 0, total or 0)
    for k, t in pairs(frame.filters) do t:SetSelected(k == filter) end
    ShowNav()
    local text = frame.search and frame.search:GetText() or ""
    if text:len() >= 3 then
        statsMode = false
        Shown(summary, false); Shown(list:GetParent(), true)
        frame.pageTitle:SetFormattedText(T.RESULTS, text)
        ShowList(SearchItems(text))
        return
    end
    if current == "summary" and filter ~= "all" then
        -- (4.3b) en el Resumen los filtros listan los logros de todas las categorías
        statsMode = false
        Shown(summary, false); Shown(list:GetParent(), true)
        local out = {}
        for _, cat in ipairs(GetCategoryList() or {}) do
            for _, a in ipairs(CategoryItems(cat)) do out[#out + 1] = a end
        end
        if filter == "done" then
            table.sort(out, function(a, b)
                local ka, kb = (a.year or 0) * 10000 + (a.month or 0) * 100 + (a.day or 0), (b.year or 0) * 10000 + (b.month or 0) * 100 + (b.day or 0)
                if ka ~= kb then return ka > kb end
                return (a.name or "") < (b.name or "")
            end)
        end
        while #out > 200 do table.remove(out) end
        frame.pageTitle:SetText(T.SUMMARY .. "  |cff888888›|r  " .. (filter == "done" and T.DONE or T.TODO) .. (#out >= 200 and "  |cff888888(200)|r" or ""))
        ShowList(out)
    elseif current == "summary" then
        Shown(summary, true); Shown(list:GetParent(), false)
        frame.pageTitle:SetText(T.SUMMARY)
        ShowSummary()
    else
        Shown(summary, false); Shown(list:GetParent(), true)
        local title, parent = GetCategoryInfo(current)
        local ptitle = parent and parent > 0 and GetCategoryInfo(parent)
        frame.pageTitle:SetText((ptitle and (ptitle .. "  |cff888888›|r  ") or "") .. (title or ""))
        ShowList(CategoryItems(current))
    end
end
A.Refresh = Refresh

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local function Create()
    frame = FUI.CreateWindow("CentinelaUIAchievements", UIParent, { title = T.TITLE, width = W, height = H })
    frame:SetWidth(W); frame:SetHeight(H)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetFrameStrata("HIGH"); frame:SetToplevel(true)
    tinsert(UISpecialFrames, "CentinelaUIAchievements")
    local content = frame.Content

    -- cabecera
    local head = CreateFrame("Frame", nil, content)
    head:SetPoint("TOPLEFT", 6, -4); head:SetPoint("TOPRIGHT", -6, -4); head:SetHeight(62)
    FUI.AttachBoxBorder(head, { 0.05, 0.045, 0.04, 0.9 })
    local shield = head:CreateTexture(nil, "ARTWORK"); shield:SetTexture(SHIELD); shield:SetTexCoord(0, 0.5, 0, 0.5)
    shield:SetWidth(56); shield:SetHeight(50); shield:SetPoint("LEFT", 10, 0)
    frame.points = head:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.points:SetPoint("TOPLEFT", shield, "TOPRIGHT", 8, -6); frame.points:SetTextColor(1, 0.82, 0)
    frame.count = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.count:SetPoint("TOPLEFT", frame.points, "BOTTOMLEFT", 0, -4)
    frame.bar = Bar(head, 10); frame.bar:SetWidth(220)
    frame.bar:SetPoint("LEFT", frame.count, "RIGHT", 12, 0)
    frame.search = FUI.CreateSearchBox(head, 230, T.SEARCH)
    frame.search:SetHeight(22); frame.search:SetPoint("TOPRIGHT", -12, -8)
    frame.search:HookScript("OnTextChanged", function()
        frame.searchAt = GetTime()
        addon:After(0.35, function() if frame.searchAt and GetTime() - frame.searchAt >= 0.3 then Refresh() end end)
    end)
    frame.filters = {}
    local prev
    for _, f in ipairs({ { "all", T.ALL }, { "done", T.DONE }, { "todo", T.TODO } }) do
        local t = FUI.CreateTab(head)
        t:SetTabText(f[2])
        if prev then t:SetPoint("LEFT", prev, "RIGHT", 2, 0) else t:SetPoint("BOTTOMRIGHT", head, "BOTTOMRIGHT", -250, -2) end
        t:SetScript("OnClick", function() filter = f[1]; PlaySound("igMainMenuOptionCheckBoxOn"); if list then list:SetVerticalScroll(0) end; Refresh() end)
        frame.filters[f[1]] = t
        prev = t
    end
    -- las pestañas se colocan de derecha a izquierda: la primera queda a la izquierda de las otras
    frame.filters.all:ClearAllPoints(); frame.filters.all:SetPoint("BOTTOMLEFT", frame.bar, "BOTTOMRIGHT", 30, -14)
    local classic = FUI.CreateButton(head, T.CLASSIC, 130, 22)
    classic:SetPoint("TOPRIGHT", frame.search, "BOTTOMRIGHT", 0, -6)
    classic:SetScript("OnClick", function() A.OpenClassic() end)

    -- navegación
    local navBox = FUI.CenInset(content)
    navBox:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -8); navBox:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", 6, 6)
    navBox:SetWidth(NAV_W)
    nav = MakeScroll(navBox, "CentinelaUIAchNav", 60)
    nav:SetPoint("TOPLEFT", 8, -8); nav:SetPoint("BOTTOMRIGHT", -24, 8)

    -- página
    local main = CreateFrame("Frame", nil, content)
    main:SetPoint("TOPLEFT", navBox, "TOPRIGHT", 10, 0); main:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -6, 6)
    frame.pageTitle = main:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.pageTitle:SetPoint("TOPLEFT", 6, -4); frame.pageTitle:SetJustifyH("LEFT")
    local div = FUI.CreateDivider(main); div:SetPoint("TOPLEFT", 0, -26); div:SetPoint("TOPRIGHT", 0, -26)

    local listBox = FUI.CenInset(main)
    listBox:SetPoint("TOPLEFT", 0, -32); listBox:SetPoint("BOTTOMRIGHT", 0, 0)
    list = MakeScroll(listBox, "CentinelaUIAchList", CARD_H * 2)
    list:SetPoint("TOPLEFT", 8, -8); list:SetPoint("BOTTOMRIGHT", -26, 8)
    list.empty = listBox:CreateFontString(nil, "OVERLAY", "GameFontDisable"); list.empty:SetPoint("CENTER"); list.empty:SetText(T.NONE)

    -- resumen
    summary = CreateFrame("Frame", nil, main)
    summary:SetPoint("TOPLEFT", 0, -32); summary:SetPoint("BOTTOMRIGHT", 0, 0)
    local rbox = CreateFrame("Frame", nil, summary)
    rbox:SetPoint("TOPLEFT", 14, -14); rbox:SetPoint("TOPRIGHT", -14, -14); rbox:SetHeight(220)
    FUI.AttachBoxBorder(rbox, { 0.05, 0.045, 0.04, 0.9 })
    local rt = rbox:CreateFontString(nil, "OVERLAY", "GameFontNormal"); rt:SetPoint("TOPLEFT", 10, -8); rt:SetText(T.RECENT)
    summary.recent = {}
    for i = 1, 5 do
        local r = CreateFrame("Button", nil, rbox)
        r:SetHeight(36); r:SetPoint("TOPLEFT", 8, -28 - (i - 1) * 38); r:SetPoint("RIGHT", -8, 0)
        r.bg = r:CreateTexture(nil, "BACKGROUND"); Grad(r.bg, "HORIZONTAL", 0.3, 0.22, 0.08, 0.5, 0.05, 0.05, 0.05, 0.2); r.bg:SetAllPoints()
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetWidth(30); r.icon:SetHeight(30); r.icon:SetPoint("LEFT", 4, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); r.name:SetPoint("LEFT", r.icon, "RIGHT", 10, 0)
        r.points = r:CreateFontString(nil, "OVERLAY", "GameFontNormal"); r.points:SetPoint("RIGHT", -10, 0)
        r.date = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.date:SetPoint("RIGHT", r.points, "LEFT", -16, 0)
        r.date:SetTextColor(0.7, 0.7, 0.7)
        r:SetScript("OnClick", function(self) A.Open(self.id) end)
        summary.recent[i] = r
    end
    local cbox = CreateFrame("Frame", nil, summary)
    cbox:SetPoint("TOPLEFT", rbox, "BOTTOMLEFT", 0, -26); cbox:SetPoint("BOTTOMRIGHT", -14, 14)
    FUI.AttachBoxBorder(cbox, { 0.05, 0.045, 0.04, 0.9 })
    local ct = cbox:CreateFontString(nil, "OVERLAY", "GameFontNormal"); ct:SetPoint("TOPLEFT", 10, -8); ct:SetText(T.PROGRESS)
    summary.cats = {}
    for i = 1, 12 do
        local b = CreateFrame("Button", nil, cbox)
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        b:SetHeight(34); b:SetWidth(200)
        b:SetPoint("TOPLEFT", 12 + col * 215, -30 - row * 40)
        b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.label:SetPoint("TOPLEFT", 0, 0)
        b.bar = Bar(b, 14); b.bar:SetPoint("BOTTOMLEFT", 0, 2); b.bar:SetPoint("BOTTOMRIGHT", 0, 2)
        b:SetScript("OnClick", function(self) current = self.id; statsMode = false; Refresh() end)
        summary.cats[i] = b
    end

    frame:SetScript("OnShow", function() PlaySound("AchievementMenuOpen"); Refresh() end)
    frame:SetScript("OnHide", function() PlaySound("AchievementMenuClose") end)
    local ev = CreateFrame("Frame", nil, frame)
    ev:RegisterEvent("ACHIEVEMENT_EARNED"); ev:RegisterEvent("CRITERIA_UPDATE"); ev:RegisterEvent("TRACKED_ACHIEVEMENT_UPDATE")
    ev:SetScript("OnEvent", function()
        ev.at = GetTime()
        addon:After(0.5, function() if ev.at and GetTime() - ev.at >= 0.45 then Refresh() end end)
    end)
    FUI.EnforceLayering(frame)
end

-- abrir en un logro concreto (enlaces del chat, seguimiento)
function A.Open(id)
    if not frame then Create() end
    if id then
        local cat = GetAchievementCategory and GetAchievementCategory(id)
        if cat then
            current = cat; statsMode = false
            local _, parent = GetCategoryInfo(cat)
            if parent and parent > 0 then expanded[parent] = true end
            local a = Info(id)
            if a and not Passes(a) then filter = "all" end
            open[id] = true
            pendingAch = id
            if frame.search then frame.search:SetText("") end
        end
    end
    if frame:IsShown() then Refresh() else frame:Show() end
end
function A.Toggle()
    if not frame then Create() end
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

-- la de Blizzard, a propósito
local classicOnce = false
function A.OpenClassic()
    if frame then frame:Hide() end
    if not IsAddOnLoaded("Blizzard_AchievementUI") then LoadAddOn("Blizzard_AchievementUI") end
    classicOnce = true
    ShowUIPanel(AchievementFrame)
end

-------------------------------------------------------------------------------
-- Sustituir la ventana de Blizzard (tecla Y, enlaces y seguimiento); la comparación sigue en la de Blizzard
-------------------------------------------------------------------------------
local hooked = false
local function Hook()
    if hooked or not AchievementFrame then return end
    hooked = true
    if AchievementFrame_SelectAchievement then
        hooksecurefunc("AchievementFrame_SelectAchievement", function(id) if not classicOnce then pendingAch = id end end)
    end
    AchievementFrame:HookScript("OnShow", function(f)
        if classicOnce then classicOnce = false return end
        if not enabled() then return end
        addon:After(0, function()
            if not AchievementFrame:IsShown() or InCombatLockdown() then return end
            if AchievementFrameComparison and AchievementFrameComparison:IsShown() then return end
            local id = pendingAch
            HideUIPanel(AchievementFrame)
            if id then A.Open(id) else A.Toggle() end
        end)
    end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        if IsAddOnLoaded("Blizzard_AchievementUI") then Hook() end
    elseif name == "Blizzard_AchievementUI" then
        Hook()
    end
end)

SLASH_CENTINELALOGROS1 = "/logros"
SlashCmdList.CENTINELALOGROS = function(msg)
    if (msg or ""):lower():find("clas") then A.OpenClassic() else A.Toggle() end
end

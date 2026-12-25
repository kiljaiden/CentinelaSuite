--[[
    Centinela Damage Meter - ventanas del medidor.
      * Varias ventanas independientes, cada una con su modo y su segmento.
      * Barra de título: modo y segmento, duración del combate y botones (modo, segmentos, informe, borrar, ajustes).
      * Barras con icono de clase o de especialización, color de clase, puesto, % del total y DPS en vivo.
      * Clic: desglose por hechizo. Ctrl+clic: por objetivo. Alt+clic (o clic central): ficha del jugador.
        Mayús+clic: informar al chat. Clic derecho: volver (o elegir modo). Rueda: desplazar.
      * Se mueven por el título, cambian de tamaño por la esquina, se bloquean y encajan con las demás.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local MW = { wins = {} }
M.Windows = MW
local MAX_WINDOWS = 5
local floor, max, min = math.floor, math.max, math.min

local function db() return M.db end

-------------------------------------------------------------------------------
-- Posición (en unidades de UIParent: no cambia con la escala de la ventana)
-------------------------------------------------------------------------------
local function SavePos(w)
    local f = w.frame
    local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if not f:GetLeft() then return end
    w.cfg.x, w.cfg.y = f:GetLeft() * s, f:GetTop() * s
end

local function ApplyPos(w)
    local f, cfg = w.frame, w.cfg
    f:ClearAllPoints()
    if cfg.x and cfg.y then
        local s = UIParent:GetEffectiveScale() / f:GetEffectiveScale()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cfg.x * s, cfg.y * s)
    else
        f:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -30 - (w.index - 1) * ((cfg.w or 230) + 6), 210)
    end
end

-- Encajar: si un borde queda a menos de 12 px de otra ventana, se pega a ella
local SNAP = 12
local function Snap(w)
    if not db().snap then return end
    local f = w.frame
    local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not l then return end
    local nl, nt
    for _, o in ipairs(MW.wins) do
        if o ~= w and o.cfg and o.frame:IsShown() and o.frame:GetLeft() then
            local of = o.frame
            local ol, orr, ot, ob = of:GetLeft(), of:GetRight(), of:GetTop(), of:GetBottom()
            local vOverlap = t > ob and b < ot
            local hOverlap = r > ol and l < orr
            if vOverlap and math.abs(l - orr) < SNAP then nl = orr + 1
            elseif vOverlap and math.abs(r - ol) < SNAP then nl = ol - (r - l) - 1 end
            if hOverlap and math.abs(b - ot) < SNAP then nt = ot + (t - b) + 1
            elseif hOverlap and math.abs(t - ob) < SNAP then nt = ob - 1 end
            if nl and not nt and math.abs(t - ot) < SNAP then nt = ot end
            if nt and not nl and math.abs(l - ol) < SNAP then nl = ol end
            if nl or nt then break end
        end
    end
    if nl or nt then
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", nl or l, nt or t)
    end
end

-------------------------------------------------------------------------------
-- Menús
-------------------------------------------------------------------------------
function MW:ModeMenu(w)
    local items = { { text = L["Mode"], isTitle = true } }
    local group
    for _, m in ipairs(M.MODES) do
        if m.group ~= group then
            group = m.group
            items[#items + 1] = { text = "|cff888888" .. L[group] .. "|r", isTitle = true }
        end
        local key = m.key
        items[#items + 1] = { text = M:ModeName(key), checked = (w.view.mode == key), func = function() MW:SetMode(w, key) end }
    end
    return items
end

function MW:SegmentMenu(w)
    local items = { { text = L["Segment"], isTitle = true } }
    local seg = w.view.segment
    items[#items + 1] = { text = L["Current"] .. (M:IsActive() and " |cff55ff55(" .. L["in combat"] .. ")|r" or ""),
                          checked = seg == "current", func = function() MW:SetSegment(w, "current") end }
    items[#items + 1] = { text = L["Overall"], checked = seg == "total", func = function() MW:SetSegment(w, "total") end }
    local hist = M:History()
    if #hist > 0 then items[#items + 1] = { sep = true } end
    for i, s in ipairs(hist) do
        local res = s.result == "kill" and (" |cff55ff55" .. L["kill"] .. "|r") or (s.result == "wipe" and (" |cffff5555" .. L["wipe"] .. "|r") or "")
        local name = s.boss and ("|cffffd100" .. M:SegmentName(s) .. "|r") or M:SegmentName(s)
        items[#items + 1] = { text = string.format("%d. %s%s  |cff999999%s - %s|r", i, name, res, M.Time(s.dur or 0), s.date or ""),
                              checked = seg == i, func = function() MW:SetSegment(w, i) end }
    end
    return items
end

function MW:MainMenu(w)
    local d = db()
    return {
        { text = "|cffc8a45aCentinela|r Damage Meter", isTitle = true },
        { text = L["Mode"] .. "...", func = function() M:OpenMenu("cursor", MW:ModeMenu(w)) end },
        { text = L["Segment"] .. "...", func = function() M:OpenMenu("cursor", MW:SegmentMenu(w)) end },
        { text = L["Report"] .. "...", func = function() M:OpenReport(w.view) end },
        { text = L["Combat graph"], func = function() M:OpenGraph(w.view.segment) end },
        { text = L["Player details"], func = function() M:OpenDetail(w.view.segment, UnitGUID("player"), w.view.mode) end },
        { sep = true },
        { text = L["New window"], disabled = #d.windows >= MAX_WINDOWS, func = function() MW:AddWindow() end },
        { text = L["Close this window"], disabled = #d.windows <= 1, func = function() MW:RemoveWindow(w.index) end },
        { text = L["Lock windows"], checked = d.locked, func = function() d.locked = not d.locked; MW:ApplySettings() end },
        { text = L["Hide out of combat"], checked = d.hideOOC, func = function() d.hideOOC = not d.hideOOC; MW:UpdateAll() end },
        { sep = true },
        { text = L["Reset data"], func = function() M:AskReset() end },
        { text = L["Options"], func = function() M:OpenOptions() end },
    }
end

function MW:SetMode(w, mode)
    w.cfg.mode, w.view.mode, w.view.drill, w.offset = mode, mode, nil, 0
    w:Update()
end

function MW:SetSegment(w, key)
    w.cfg.segment, w.view.segment, w.view.drill, w.offset = key, key, nil, 0
    w:Update()
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local Win = {}
Win.__index = Win

local function BarClick(bar, button)
    local w = bar.win
    w:Click(bar.row, button)
end

local function BarEnter(bar) bar.win:ShowTooltip(bar) end
local function BarLeave() GameTooltip:Hide() end

function Win:NewBar()
    local f = self.frame
    local b = CreateFrame("StatusBar", nil, f)
    b.win = self
    b:SetMinMaxValues(0, 1)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.icon = b:CreateTexture(nil, "OVERLAY")
    b.left = b:CreateFontString(nil, "OVERLAY")
    b.left:SetJustifyH("LEFT")
    b.right = b:CreateFontString(nil, "OVERLAY")
    b.right:SetJustifyH("RIGHT")
    b.right:SetPoint("RIGHT", b, "RIGHT", -3, 0)
    b.left:SetPoint("LEFT", b, "LEFT", 3, 0)
    b.left:SetPoint("RIGHT", b.right, "LEFT", -4, 0)
    b:EnableMouse(true)
    b:SetScript("OnMouseUp", BarClick)
    b:SetScript("OnEnter", BarEnter)
    b:SetScript("OnLeave", BarLeave)
    b:Hide()
    self:StyleBar(b)
    return b
end

function Win:StyleBar(b)
    local d = db()
    local tex = M:TexturePath()
    b:SetStatusBarTexture(tex)
    b.bg:SetTexture(tex)
    M:StyleText(b.left, d.fontSize)
    M:StyleText(b.right, d.fontSize)
end

local function NewWindow(index)
    local w = setmetatable({ index = index, bars = {}, rows = {}, offset = 0 }, Win)
    local C = M:Suite()
    local parent = (C and C.Holder and select(2, pcall(C.Holder, C, "meter"))) or UIParent
    if type(parent) ~= "table" or not parent.GetObjectType then parent = UIParent end
    local f = CreateFrame("Frame", "CentinelaMeterWindow" .. index, parent)
    w.frame = f
    f:SetFrameStrata("LOW")
    f:SetMovable(true); f:SetResizable(true); f:SetClampedToScreen(true)
    f:SetMinResize(120, 50)
    f:EnableMouse(true); f:EnableMouseWheel(true)

    local t = CreateFrame("Button", nil, f)
    w.title = t
    t:SetPoint("TOPLEFT", 1, -1); t:SetPoint("TOPRIGHT", -1, -1)
    t.bg = t:CreateTexture(nil, "BACKGROUND")
    t.bg:SetAllPoints(); t.bg:SetTexture(M.WHITE)
    t.line = t:CreateTexture(nil, "ARTWORK")
    t.line:SetHeight(1); t.line:SetPoint("BOTTOMLEFT"); t.line:SetPoint("BOTTOMRIGHT")
    t.line:SetTexture(M.WHITE)
    t.text = t:CreateFontString(nil, "OVERLAY")
    t.text:SetJustifyH("LEFT")
    t.time = t:CreateFontString(nil, "OVERLAY")
    t.time:SetJustifyH("RIGHT")
    t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    t:RegisterForDrag("LeftButton")
    t:SetScript("OnDragStart", function() if not db().locked then f:StartMoving() end end)
    t:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        Snap(w)
        SavePos(w)
    end)
    t:SetScript("OnClick", function(_, button)
        if button == "RightButton" then M:OpenMenu("cursor", MW:MainMenu(w))
        elseif w.view.drill then w:Back()
        else M:OpenMenu("cursor", MW:ModeMenu(w)) end
    end)
    t:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("|cffc8a45aCentinela|r Damage Meter")
        GameTooltip:AddLine(L["Click: mode (or back). Right click: menu. Drag: move."], 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine(L["Bars: click = spells, Ctrl+click = targets, Alt+click = player details, Shift+click = report, right click = back."], 0.6, 0.75, 1, true)
        GameTooltip:Show()
    end)
    t:SetScript("OnLeave", function() GameTooltip:Hide() end)

    w.buttons = {
        M:IconButton(t, "Interface\\Icons\\INV_Misc_Gear_01", L["Menu"], function() M:OpenMenu("cursor", MW:MainMenu(w)) end, { 0.08, 0.92, 0.08, 0.92 }),
        M:IconButton(t, "Interface\\Buttons\\UI-GroupLoot-Pass-Up", L["Reset data"], function() M:AskReset() end),
        M:IconButton(t, "Interface\\Buttons\\UI-GuildButton-MOTD-Up", L["Report"], function() M:OpenReport(w.view) end),
        M:IconButton(t, "Interface\\Buttons\\UI-GuildButton-OfficerNote-Up", L["Segment"], function() M:OpenMenu("cursor", MW:SegmentMenu(w)) end),
        M:IconButton(t, "Interface\\Buttons\\UI-GuildButton-PublicNote-Up", L["Mode"], function() M:OpenMenu("cursor", MW:ModeMenu(w)) end),
    }

    local grip = CreateFrame("Button", nil, f)
    w.grip = grip
    grip:SetWidth(12); grip:SetHeight(12)
    grip:SetPoint("BOTTOMRIGHT", -1, 1)
    grip:SetFrameLevel(f:GetFrameLevel() + 10)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function() if not db().locked then f:StartSizing("BOTTOMRIGHT") end end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        w.cfg.w, w.cfg.h = floor(f:GetWidth() + 0.5), floor(f:GetHeight() + 0.5)
        SavePos(w)
        w:Update()
    end)
    f:SetScript("OnSizeChanged", function() if w.styled then w:Update() end end)
    f:SetScript("OnMouseWheel", function(_, delta)
        w.offset = max(0, w.offset - delta * (IsShiftKeyDown() and 5 or 1))
        w:Update()
    end)
    f:SetScript("OnMouseUp", function(_, button) if button == "RightButton" then w:Back(true) end end)

    -- registrar en el modo edición común de la Suite (si está)
    if C and C.EditMode and C.EditMode.Register then
        pcall(C.EditMode.Register, C.EditMode, f, "Damage Meter " .. index, "meter" .. index)
    end
    f:Hide()
    return w
end

function Win:Style()
    local d, f, cfg = db(), self.frame, self.cfg
    local th = M:Theme()
    f:SetScale(d.scale or 1)
    f:SetAlpha(d.alpha or 1)
    f:SetWidth(cfg.w or 230); f:SetHeight(cfg.h or 170)
    ApplyPos(self)
    M:Backdrop(f, d.bgAlpha)
    local t = self.title
    t:SetHeight(d.titleHeight)
    t.bg:SetVertexColor(th.title[1], th.title[2], th.title[3], 0.95)
    t.line:SetVertexColor(th.accent[1], th.accent[2], th.accent[3], 0.8)
    M:StyleText(t.text, d.fontSize)
    M:StyleText(t.time, d.fontSize)
    t.text:SetTextColor(th.text[1], th.text[2], th.text[3])
    t.time:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
    local x = -3
    for _, b in ipairs(self.buttons) do
        b:ClearAllPoints()
        b:SetPoint("RIGHT", t, "RIGHT", x, 0)
        x = x - 16
    end
    t.time:ClearAllPoints(); t.time:SetPoint("RIGHT", t, "RIGHT", x - 2, 0)
    t.text:ClearAllPoints(); t.text:SetPoint("LEFT", t, "LEFT", 4, 0); t.text:SetPoint("RIGHT", t.time, "LEFT", -4, 0)
    if d.locked then self.grip:Hide() else self.grip:Show() end
    for _, b in ipairs(self.bars) do self:StyleBar(b) end
    self.styled = true
end

function Win:Bar(i)
    local b = self.bars[i]
    if not b then b = self:NewBar(); self.bars[i] = b end
    return b
end

function Win:Back(menuIfTop)
    local drill = self.view.drill
    if drill then
        self.view.drill, self.offset = drill.parent, 0
        self:Update()
    elseif menuIfTop then
        M:OpenMenu("cursor", MW:ModeMenu(self))
    end
end

function Win:Click(row, button)
    if button == "RightButton" then self:Back(true) return end
    if not row then return end
    if button == "MiddleButton" or IsAltKeyDown() then
        if row.guid then M:OpenDetail(self.view.segment, row.guid, self.view.mode) end
        return
    end
    if IsShiftKeyDown() then
        local drill = M:DrillFor(self.view, row, IsControlKeyDown())
        local view = drill and { mode = self.view.mode, segment = self.view.segment, drill = drill } or self.view
        M:Report(view, db().reportChannel, db().reportLines)
        return
    end
    local drill = M:DrillFor(self.view, row, IsControlKeyDown())
    if drill then
        drill.parent = self.view.drill
        self.view.drill, self.offset = drill, 0
        GameTooltip:Hide()
        self:Update()
    end
end

function Win:ShowTooltip(bar)
    local row = bar.row
    if not row or not db().tooltips then return end
    GameTooltip:SetOwner(bar, "ANCHOR_NONE")
    local f = self.frame
    if f:GetLeft() and f:GetLeft() > UIParent:GetWidth() / 2 then
        GameTooltip:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0)
    else
        GameTooltip:SetPoint("TOPLEFT", f, "TOPRIGHT", 4, 0)
    end
    local cc = row.class and M.ClassColor(row.class)
    if cc then GameTooltip:AddLine(M.Strip(row.label or "?"), cc.r, cc.g, cc.b) else GameTooltip:AddLine(M.Strip(row.label or "?"), 1, 1, 1) end
    M:Tooltip(self.view, row, function(left, right)
        if right then GameTooltip:AddDoubleLine(left, right, 0.85, 0.85, 0.85, 1, 1, 1)
        else GameTooltip:AddLine(left, 0.85, 0.85, 0.85) end
    end)
    local hint = M:DrillFor(self.view, row, false)
    GameTooltip:AddLine(" ")
    if hint then GameTooltip:AddLine(L["Click: breakdown. Ctrl+click: targets."], 0.5, 0.75, 1) end
    if row.guid then GameTooltip:AddLine(L["Alt+click: player details. Shift+click: report."], 0.5, 0.75, 1) end
    GameTooltip:Show()
end

local function Hidden()
    local d = db()
    if not d.enabled or d.hidden then return true end
    if MW.editMode then return false end
    if d.hideSolo and not M:InGroup() then return true end
    if d.hideOOC and not M:IsActive() and not UnitAffectingCombat("player") then return true end
    return false
end
MW.Hidden = Hidden

local CLASS_TEX = M.CLASS_TEX
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"

function Win:Update()
    local f = self.frame
    if Hidden() then f:Hide() return end
    if not self.styled then self:Style() end
    f:Show()
    local d, view = db(), self.view
    local th = M:Theme()
    local rows = self.rows
    local n, _, top, seg = M:GetRows(view, rows)
    local segLabel = M:SegmentLabel(view.segment)
    self.title.text:SetText(M:ViewTitle(view) .. "  |cff9aa0a8" .. segLabel .. "|r")
    self.title.time:SetText(seg and M.Time(M:Duration(seg)) or "")

    local barH, sp = d.barHeight, d.barSpacing
    local avail = f:GetHeight() - d.titleHeight - 2
    local slots = max(1, floor((avail + sp) / (barH + sp)))
    if self.offset > max(0, n - slots) then self.offset = max(0, n - slots) end
    -- tu barra siempre a la vista: ocupa el último hueco si quedaba fuera
    local pinned
    if d.showSelf and not view.drill and n > slots then
        local me = UnitGUID("player")
        for i = 1, n do
            if rows[i].guid == me then
                if i > self.offset + slots then pinned = i end
                break
            end
        end
    end
    local width = f:GetWidth() - 2
    local iconW = d.showIcons and barH or 0
    for i = 1, max(slots, #self.bars) do
        local index = self.offset + i
        if pinned and i == slots then index = pinned end
        local row = (i <= slots) and rows[index] or nil
        if row then
            local b = self:Bar(i)
            b.row = row
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", f, "TOPLEFT", 1 + iconW, -(d.titleHeight + 1 + (i - 1) * (barH + sp) + sp))
            b:SetWidth(max(10, width - iconW)); b:SetHeight(barH)
            local maxV = row.fixedMax or top
            b:SetValue(maxV > 0 and min(1, row.value / maxV) or 0)
            local r, g, bl = th.accent[1], th.accent[2], th.accent[3]
            local cc = row.class and d.classColors and M.ClassColor(row.class)
            if row.color then r, g, bl = row.color[1], row.color[2], row.color[3]
            elseif cc then r, g, bl = cc.r, cc.g, cc.b
            elseif row.enemy then r, g, bl = 0.72, 0.28, 0.22
            elseif row.rec then r, g, bl = th.accent[1] * 0.8, th.accent[2] * 0.8, th.accent[3] * 0.8 end
            b:SetStatusBarColor(r, g, bl, 0.9)
            b.bg:SetVertexColor(r * 0.2, g * 0.2, bl * 0.2, 0.55)
            local label = row.label or "?"
            if d.showRank and row.rank and not row.fixedMax then label = row.rank .. ". " .. label end
            b.left:SetText(label)
            b.right:SetText(M:RowText(view, row, seg))
            if d.showIcons then
                b.icon:ClearAllPoints()
                b.icon:SetPoint("RIGHT", b, "LEFT", 0, 0)
                b.icon:SetWidth(barH); b.icon:SetHeight(barH)
                local coords = row.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[row.class]
                if row.spec then
                    b.icon:SetTexture(row.spec); b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); b.icon:Show()
                elseif row.icon then
                    b.icon:SetTexture(row.icon); b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); b.icon:Show()
                elseif coords then
                    b.icon:SetTexture(CLASS_TEX); b.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4]); b.icon:Show()
                elseif row.enemy then
                    b.icon:SetTexture(SKULL); b.icon:SetTexCoord(0, 1, 0, 1); b.icon:Show()
                else
                    b.icon:Hide()
                end
            else
                b.icon:Hide()
            end
            b:Show()
        elseif self.bars[i] then
            self.bars[i].row = nil
            self.bars[i]:Hide()
        end
    end
    if n == 0 then
        if not self.empty then
            self.empty = f:CreateFontString(nil, "OVERLAY")
            self.empty:SetPoint("CENTER", f, "CENTER", 0, -d.titleHeight / 2)
        end
        M:StyleText(self.empty, d.fontSize)
        self.empty:SetTextColor(0.6, 0.6, 0.6)
        self.empty:SetText(L["No data"])
        self.empty:Show()
    elseif self.empty then
        self.empty:Hide()
    end
end

-------------------------------------------------------------------------------
-- Gestión de ventanas
-------------------------------------------------------------------------------
function MW:Rebuild()
    local list = db().windows
    if #list == 0 then list[1] = M.CopyDefaults(M.defaults.windows[1], {}) end
    for i, cfg in ipairs(list) do
        local w = MW.wins[i]
        if not w then w = NewWindow(i); MW.wins[i] = w end
        w.cfg = cfg
        if type(cfg.segment) == "number" and not M:History()[cfg.segment] then cfg.segment = "current" end
        w.view = { mode = (M.MODE[cfg.mode] and cfg.mode) or "damage", segment = cfg.segment or "current" }
        w.offset = 0
        w:Style()
        w:Update()
    end
    for i = #list + 1, #MW.wins do MW.wins[i].frame:Hide(); MW.wins[i].cfg = nil end
end

function MW:Each(fn)
    for i = 1, #db().windows do
        local w = MW.wins[i]
        if w and w.cfg then fn(w) end
    end
end

function MW:ApplySettings()
    if not MW.ready then return end
    MW:Each(function(w) w:Style(); w:Update() end)
end

function MW:UpdateAll()
    if not MW.ready then return end
    MW:Each(function(w) w:Update() end)
end

function MW:ResetViews()
    if not MW.ready then return end
    MW:Each(function(w)
        w.view.drill, w.offset = nil, 0
        if type(w.view.segment) == "number" and not M:History()[w.view.segment] then
            w.view.segment, w.cfg.segment = "current", "current"
        end
        w:Update()
    end)
end

local NEXT_MODE = { "healing", "taken", "dps", "deaths" }
function MW:AddWindow()
    local list = db().windows
    if #list >= MAX_WINDOWS then return end
    local cfg = M.CopyDefaults(M.defaults.windows[1], {})
    cfg.mode = NEXT_MODE[#list] or "damage"
    local prev = MW.wins[#list]
    if prev and prev.cfg and prev.cfg.x then cfg.x, cfg.y = prev.cfg.x - (prev.cfg.w or 230) - 4, prev.cfg.y end
    list[#list + 1] = cfg
    MW:Rebuild()
end

function MW:RemoveWindow(index)
    local list = db().windows
    if #list <= 1 or not list[index] then return end
    table.remove(list, index)
    MW:Rebuild()
end

function MW:ResetPositions()
    for _, cfg in ipairs(db().windows) do cfg.x, cfg.y, cfg.w, cfg.h = nil, nil, 230, 170 end
    MW:ApplySettings()
end

function MW:SaveAllPositions()
    MW:Each(function(w) SavePos(w) end)
end

function MW:Toggle()
    db().hidden = not db().hidden
    MW:UpdateAll()
    return not db().hidden
end

function MW:Init()
    MW.ready = true
    MW:Rebuild()
    M:Listen("RESET", function() MW:ResetViews() end)
    -- un combate nuevo entra arriba en la lista: las ventanas que miran uno guardado siguen en el mismo
    M:Listen("SEGMENT_END", function(_, kept)
        MW:Each(function(w)
            if kept and type(w.view.segment) == "number" then
                w.view.segment = w.view.segment + 1
                if not M:History()[w.view.segment] then w.view.segment, w.view.drill = "current", nil end
                w.cfg.segment = w.view.segment
            end
            w:Update()
        end)
    end)
end

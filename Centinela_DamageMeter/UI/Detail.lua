--[[
    Centinela Damage Meter - ficha del jugador (idea de Details) y comparación de dos jugadores.
      * Fichas: Daño, Sanación, Absorciones, Recibido.
      * Por hechizo: total, %, golpes, críticos %, promedio, máximo y fallos. Abajo: objetivos principales y resumen.
      * «Comparar con»: otro jugador del mismo combate; cada hechizo muestra el total del otro y la diferencia.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local format, max, min = string.format, math.max, math.min
local Short = M.Short

local TABS = {
    { key = "damage",  text = "Damage Done",  sp = "sp", tg = "tg",  field = "dmg" },
    { key = "healing", text = "Healing",      sp = "hs", tg = "ht",  field = "heal" },
    { key = "absorbs", text = "Absorbs",      sp = "as", tg = "at",  field = "abs" },
    { key = "taken",   text = "Damage Taken", sp = "tk", tg = "tkf", field = "taken" },
}
local TAB_FOR_MODE = { damage = "damage", dps = "damage", enemies = "damage", friendlyfire = "damage",
                       healing = "healing", hps = "healing", overheal = "healing", absorbs = "absorbs",
                       taken = "taken", deaths = "taken" }

local ROWS = 14
local ROW_H = 18
local COLS = {   -- x, ancho, justificación
    { 26, 170, "LEFT" },   -- hechizo
    { 198, 62, "RIGHT" },  -- total
    { 262, 44, "RIGHT" },  -- %
    { 308, 44, "RIGHT" },  -- golpes
    { 354, 52, "RIGHT" },  -- crít
    { 408, 56, "RIGHT" },  -- media / otro
    { 466, 56, "RIGHT" },  -- máx / dif
    { 524, 40, "RIGHT" },  -- fallos
}

local D = { list = {} }
M.Detail = D


local function Build()
    if D.frame then return end
    local th = M:Theme()
    local f = CreateFrame("Frame", "CentinelaMeterDetail", UIParent)
    D.frame = f
    f:SetWidth(580); f:SetHeight(470)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta)
        D.offset = max(0, min(max(0, #D.list - ROWS), D.offset - delta))
        D:Draw()
    end)
    M:Backdrop(f, 0.96, th.accent)
    tinsert(UISpecialFrames, "CentinelaMeterDetail")

    local title = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(title, 14)
    title:SetPoint("TOPLEFT", 12, -10)
    D.title = title
    local sub = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(sub, 11)
    sub:SetPoint("TOPLEFT", 12, -28)
    sub:SetTextColor(0.7, 0.7, 0.7)
    D.sub = sub

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)

    -- fichas
    D.tabs = {}
    local x = 12
    for i, t in ipairs(TABS) do
        local b = M:TextButton(f, L[t.text], 110, 20, function() D.tab = t.key; D.offset = 0; D:Refresh() end)
        b:SetPoint("TOPLEFT", x, -46)
        x = x + 114
        D.tabs[i] = b
        b.key = t.key
    end
    -- comparar
    D.compareBtn = M:TextButton(f, L["Compare with..."], 120, 20, function(self) D:CompareMenu(self) end)
    D.compareBtn:SetPoint("TOPRIGHT", -12, -46)

    -- cabecera de columnas
    D.head = {}
    for i, c in ipairs(COLS) do
        local fs = f:CreateFontString(nil, "OVERLAY")
        M:StyleText(fs, 11)
        fs:SetPoint("TOPLEFT", c[1], -74)
        fs:SetWidth(c[2]); fs:SetJustifyH(c[3])
        fs:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
        D.head[i] = fs
    end
    -- filas
    D.rows = {}
    for r = 1, ROWS do
        local row = CreateFrame("Frame", nil, f)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", 8, -90 - (r - 1) * ROW_H)
        row:SetPoint("RIGHT", f, "RIGHT", -8, 0)
        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints(); row.bg:SetTexture(M.WHITE)
        row.bar = row:CreateTexture(nil, "BORDER")
        row.bar:SetPoint("TOPLEFT"); row.bar:SetPoint("BOTTOMLEFT")
        row.bar:SetTexture(M.WHITE)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetWidth(ROW_H - 2); row.icon:SetHeight(ROW_H - 2)
        row.icon:SetPoint("LEFT", 2, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.cells = {}
        for i, c in ipairs(COLS) do
            local fs = row:CreateFontString(nil, "OVERLAY")
            M:StyleText(fs, 11)
            fs:SetPoint("LEFT", row, "LEFT", c[1] - 8, 0)
            fs:SetWidth(c[2]); fs:SetJustifyH(c[3])
            row.cells[i] = fs
        end
        D.rows[r] = row
    end
    -- pie: objetivos y resumen
    local foot = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(foot, 11)
    foot:SetPoint("TOPLEFT", 12, -96 - ROWS * ROW_H)
    foot:SetWidth(270); foot:SetJustifyH("LEFT"); foot:SetJustifyV("TOP")
    D.targets = foot
    local sum = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(sum, 11)
    sum:SetPoint("TOPLEFT", 300, -96 - ROWS * ROW_H)
    sum:SetWidth(270); sum:SetJustifyH("LEFT"); sum:SetJustifyV("TOP")
    D.summary = sum

    local elapsed = 0
    f:SetScript("OnUpdate", function(_, el)
        elapsed = elapsed + el
        if elapsed < 1 then return end
        elapsed = 0
        if D.segKey == "current" and M:IsActive() then D:Refresh() end
    end)
    f:Hide()
end

local function TabDef()
    for _, t in ipairs(TABS) do if t.key == D.tab then return t end end
    return TABS[1]
end

function D:CompareMenu(anchor)
    local seg = M:GetSegment(D.segKey)
    if not seg then return end
    local items = { { text = L["Compare with..."], isTitle = true },
                    { text = L["Nobody"], checked = D.other == nil, func = function() D.other = nil; D:Refresh() end } }
    local t = TabDef()
    local list = {}
    for guid, a in pairs(seg.actors) do
        if guid ~= D.guid and (a[t.field] or 0) > 0 then list[#list + 1] = { guid = guid, a = a } end
    end
    table.sort(list, function(x, y) return (x.a[t.field] or 0) > (y.a[t.field] or 0) end)
    for i = 1, min(25, #list) do
        local it = list[i]
        local cc = M.ClassColor(it.a.c)
        items[#items + 1] = { text = it.a.n, checked = D.other == it.guid, color = cc and { cc.r, cc.g, cc.b } or nil,
                              func = function() D.other = it.guid; D:Refresh() end }
    end
    M:OpenMenu(anchor, items)
end

function D:Refresh()
    local seg = M:GetSegment(D.segKey)
    local a = seg and seg.actors[D.guid]
    local th = M:Theme()
    for _, b in ipairs(D.tabs) do
        if b.key == D.tab then b:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 1)
        else b:SetBackdropBorderColor(th.border[1], th.border[2], th.border[3], 1) end
    end
    local list = D.list
    for i = #list, 1, -1 do list[i] = nil end
    if not a then
        D.title:SetText(L["No data"])
        D.sub:SetText("")
        D:Draw()
        return
    end
    local cc = M.ClassColor(a.c)
    D.title:SetText(a.n or "?")
    if cc then D.title:SetTextColor(cc.r, cc.g, cc.b) else D.title:SetTextColor(1, 1, 1) end
    D.sub:SetText(format("%s  -  %s", M:SegmentLabel(D.segKey), M.Time(M:Duration(seg))))
    local t = TabDef()
    local other = D.other and seg.actors[D.other]
    local spells = a[t.sp]
    local total = 0
    if spells then
        for key, rec in pairs(spells) do
            list[#list + 1] = { key = key, rec = rec }
            total = total + (rec.t or 0)
        end
    end
    -- hechizos que solo tiene el otro
    if other and other[t.sp] then
        for key, rec in pairs(other[t.sp]) do
            if not (spells and spells[key]) then list[#list + 1] = { key = key, rec = nil, orec = rec } end
        end
    end
    for _, it in ipairs(list) do
        it.orec = it.orec or (other and other[t.sp] and other[t.sp][it.key]) or nil
        it.v = it.rec and it.rec.t or 0
    end
    table.sort(list, function(x, y)
        if x.v ~= y.v then return x.v > y.v end
        return ((x.orec and x.orec.t) or 0) > ((y.orec and y.orec.t) or 0)
    end)
    D.total = total
    D.otherActor = other
    -- cabecera
    local heads = other
        and { L["Spell"], L["Total"], "%", L["Hits"], L["Crit"], other.n or "?", L["Diff."], L["Miss"] }
        or { L["Spell"], L["Total"], "%", L["Hits"], L["Crit"], L["Average"], L["Max"], L["Miss"] }
    for i, fs in ipairs(D.head) do fs:SetText(heads[i]) end
    D.compareBtn.text:SetText(other and (L["Compare"] .. ": " .. (other.n or "?")) or L["Compare with..."])
    -- objetivos
    local tg = a[t.tg]
    local tl = {}
    if tg then for name, v in pairs(tg) do tl[#tl + 1] = { name, v } end end
    table.sort(tl, function(x, y) return x[2] > y[2] end)
    local lines = { "|cffc8a45a" .. (t.key == "taken" and L["Top sources"] or L["Top targets"]) .. "|r" }
    for i = 1, min(6, #tl) do
        lines[#lines + 1] = format("%s  |cffffffff%s|r  (%.0f%%)", tl[i][1], Short(tl[i][2]), total > 0 and tl[i][2] / total * 100 or 0)
    end
    D.targets:SetText(table.concat(lines, "\n"))
    -- resumen
    local tm = M:ActorTime(seg, a)
    local s = { "|cffc8a45a" .. L["Summary"] .. "|r",
                format("%s: |cffffffff%s|r", L["Total"], Short(total)),
                format("%s: |cffffffff%s|r", L["Per second"], Short(total / tm)),
                format("%s: |cffffffff%s (%.0f%%)|r", L["Active time"], M.Time(a.act or 0), min(100, (a.act or 0) / max(1, M:Duration(seg)) * 100)) }
    if t.key == "healing" and a.over then s[#s + 1] = format("%s: |cffffffff%s|r", L["Overhealing"], Short(a.over)) end
    if a.death then s[#s + 1] = format("%s: |cffffffff%d|r", L["Deaths"], a.death) end
    if other then
        local ot = other[t.field] or 0
        s[#s + 1] = format("%s: |cffffffff%s|r (%s)", other.n or "?", Short(ot), D.Diff(total, ot))
    end
    D.summary:SetText(table.concat(s, "\n"))
    D:Draw()
end

function D.Diff(mine, theirs)
    if theirs <= 0 and mine <= 0 then return "-" end
    if theirs <= 0 then return "|cff55ff55+100%|r" end
    local p = (mine - theirs) / theirs * 100
    return (p >= 0 and "|cff55ff55+" or "|cffff5555") .. format("%.0f%%", p) .. "|r"
end

function D:Draw()
    local list, total = D.list, D.total or 0
    local other = D.otherActor
    local th = M:Theme()
    local top = list[1] and list[1].v or 0
    for r = 1, ROWS do
        local row = D.rows[r]
        local it = list[D.offset + r]
        if it then
            local rec, orec = it.rec, it.orec
            local name, icon = M:SpellInfo(it.key, rec or orec)
            row.icon:SetTexture(icon)
            local c = row.cells
            c[1]:SetText(name)
            local hits = rec and rec.h or 0
            c[2]:SetText(rec and Short(rec.t) or "-")
            c[3]:SetText(total > 0 and rec and format("%.1f%%", rec.t / total * 100) or "-")
            c[4]:SetText(rec and tostring(hits) or "-")
            c[5]:SetText(hits > 0 and format("%.0f%%", (rec.c or 0) / hits * 100) or "-")
            if other then
                c[6]:SetText(orec and Short(orec.t) or "-")
                c[7]:SetText(D.Diff(rec and rec.t or 0, orec and orec.t or 0))
            else
                c[6]:SetText(hits > 0 and Short(rec.t / hits) or "-")
                c[7]:SetText(rec and rec.mx and Short(rec.mx) or "-")
            end
            c[8]:SetText(rec and rec.m and tostring(rec.m) or "")
            for i = 1, #c do c[i]:SetTextColor(0.92, 0.92, 0.92) end
            row.bg:SetVertexColor(1, 1, 1, (r % 2 == 0) and 0.04 or 0)
            local w = (row:GetWidth() or 500) * (top > 0 and it.v / top or 0)
            row.bar:SetWidth(max(1, w))
            row.bar:SetVertexColor(th.accent[1], th.accent[2], th.accent[3], 0.18)
            row:Show()
        else
            row:Hide()
        end
    end
end

-- Abre la ficha de un jugador. mode: modo de la ventana (elige la ficha inicial)
function M:OpenDetail(segKey, guid, mode)
    if not guid then return end
    Build()
    D.segKey, D.guid, D.offset = segKey or "current", guid, 0
    D.tab = TAB_FOR_MODE[mode or ""] or D.tab or "damage"
    if D.other == guid then D.other = nil end
    D.frame:Show()
    D:Refresh()
end

-- Comparar directamente a dos jugadores
function M:OpenCompare(segKey, guidA, guidB, mode)
    M:OpenDetail(segKey, guidA, mode)
    D.other = guidB
    D:Refresh()
end


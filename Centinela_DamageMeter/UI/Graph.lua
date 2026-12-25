--[[
    Centinela Damage Meter - gráfico del combate (idea de Details).
    Línea de DPS del grupo (con área sombreada), línea de HPS del grupo y tu DPS, dibujadas con texturas.
    Las líneas usan la textura de las rutas de vuelo de Blizzard, girada con SetTexCoord.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local max, min, sqrt, format = math.max, math.min, math.sqrt, string.format
local LINE_TEX = "Interface\\TaxiFrame\\UI-Taxi-Line"
local FACTOR = 32 / 30 / 2      -- la textura de la línea deja un borde: se compensa
local W, H = 520, 220

local G = { lines = {}, cols = {}, used = 0, usedCols = 0 }
M.Graph = G

-------------------------------------------------------------------------------
-- Una línea de (sx,sy) a (ex,ey) dentro del lienzo, con grosor w
-------------------------------------------------------------------------------
local function DrawLine(T, canvas, sx, sy, ex, ey, w)
    local dx, dy = ex - sx, ey - sy
    local cx, cy = (sx + ex) / 2, (sy + ey) / 2
    if dx < 0 then dx, dy = -dx, -dy end
    local len = sqrt(dx * dx + dy * dy)
    if len < 0.01 then T:Hide() return end
    local s, c = -dy / len, dx / len
    local sc = s * c
    local bw, bh, BLx, BLy, TLx, TLy, TRx, TRy, BRx, BRy
    if dy >= 0 then
        bw = ((len * c) - (w * s)) * FACTOR
        bh = ((w * c) - (len * s)) * FACTOR
        BLx, BLy, BRy = (w / len) * sc, s * s, (len / w) * sc
        BRx, TLx, TLy, TRx = 1 - BLy, BLy, 1 - BRy, 1 - BLx
        TRy = BRx
    else
        bw = ((len * c) + (w * s)) * FACTOR
        bh = ((w * c) + (len * s)) * FACTOR
        BLx, BLy, BRx = s * s, -(len / w) * sc, 1 + (w / len) * sc
        BRy, TLx, TLy, TRy = BLx, 1 - BRx, 1 - BLx, 1 - BLy
        TRx = TLy
    end
    T:ClearAllPoints()
    T:SetTexCoord(TLx, TLy, BLx, BLy, TRx, TRy, BRx, BRy)
    T:SetPoint("BOTTOMLEFT", canvas, "BOTTOMLEFT", cx - bw, cy - bh)
    T:SetPoint("TOPRIGHT", canvas, "BOTTOMLEFT", cx + bw, cy + bh)
    T:Show()
end

local function Line()
    G.used = G.used + 1
    local t = G.lines[G.used]
    if not t then
        t = G.canvas:CreateTexture(nil, "ARTWORK")
        t:SetTexture(LINE_TEX)
        G.lines[G.used] = t
    end
    return t
end

local function Column()
    G.usedCols = G.usedCols + 1
    local t = G.cols[G.usedCols]
    if not t then
        t = G.canvas:CreateTexture(nil, "BORDER")
        t:SetTexture(M.WHITE)
        G.cols[G.usedCols] = t
    end
    return t
end

local function Build()
    if G.frame then return end
    local th = M:Theme()
    local f = CreateFrame("Frame", "CentinelaMeterGraph", UIParent)
    G.frame = f
    f:SetWidth(W + 70); f:SetHeight(H + 80)
    f:SetPoint("CENTER", 0, 120)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    M:Backdrop(f, 0.96, th.accent)
    tinsert(UISpecialFrames, "CentinelaMeterGraph")
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    G.title = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(G.title, 13)
    G.title:SetPoint("TOPLEFT", 12, -10)
    G.title:SetTextColor(th.accent[1], th.accent[2], th.accent[3])

    local canvas = CreateFrame("Frame", nil, f)
    canvas:SetWidth(W); canvas:SetHeight(H)
    canvas:SetPoint("TOPLEFT", 56, -34)
    G.canvas = canvas
    local bg = canvas:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(); bg:SetTexture(M.WHITE); bg:SetVertexColor(0, 0, 0, 0.35)
    -- rejilla
    G.grid, G.yLabels = {}, {}
    for i = 0, 4 do
        local g = canvas:CreateTexture(nil, "BORDER")
        g:SetTexture(M.WHITE); g:SetVertexColor(1, 1, 1, 0.07); g:SetHeight(1)
        g:SetPoint("BOTTOMLEFT", canvas, "BOTTOMLEFT", 0, H * i / 4)
        g:SetPoint("BOTTOMRIGHT", canvas, "BOTTOMRIGHT", 0, H * i / 4)
        local fs = f:CreateFontString(nil, "OVERLAY")
        M:StyleText(fs, 10)
        fs:SetPoint("RIGHT", canvas, "BOTTOMLEFT", -4, H * i / 4)
        fs:SetTextColor(0.7, 0.7, 0.7)
        G.yLabels[i] = fs
    end
    G.xLabels = {}
    for i = 0, 4 do
        local fs = f:CreateFontString(nil, "OVERLAY")
        M:StyleText(fs, 10)
        fs:SetPoint("TOP", canvas, "BOTTOMLEFT", W * i / 4, -3)
        fs:SetTextColor(0.7, 0.7, 0.7)
        G.xLabels[i] = fs
    end
    G.legend = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(G.legend, 11)
    G.legend:SetPoint("BOTTOMLEFT", 12, 10)
    G.empty = canvas:CreateFontString(nil, "OVERLAY")
    M:StyleText(G.empty, 12)
    G.empty:SetPoint("CENTER")
    G.empty:SetTextColor(0.6, 0.6, 0.6)
    G.empty:SetText(L["No graph data for this segment."])

    local acc = 0
    f:SetScript("OnUpdate", function(_, el)
        acc = acc + el
        if acc < 2 then return end
        acc = 0
        if G.segKey == "current" and M:IsActive() then G:Draw() end
    end)
    f:Hide()
end

local function Series(t, step, color, width, maxV, area)
    local n = #t
    if n < 2 then return end
    local px = W / (n - 1)
    local prevX, prevY
    for i = 1, n do
        local x = (i - 1) * px
        local y = min(H, (t[i] / step) / maxV * H)
        if area then
            local col = Column()
            col:ClearAllPoints()
            col:SetPoint("BOTTOMLEFT", G.canvas, "BOTTOMLEFT", max(0, x - px / 2), 0)
            col:SetWidth(max(1, px)); col:SetHeight(max(1, y))
            col:SetVertexColor(color[1], color[2], color[3], 0.18)
            col:Show()
        end
        if prevX then
            local l = Line()
            l:SetVertexColor(color[1], color[2], color[3], 1)
            DrawLine(l, G.canvas, prevX, prevY, x, y, width)
        end
        prevX, prevY = x, y
    end
end

function G:Draw()
    local seg = M:GetSegment(G.segKey)
    G.used, G.usedCols = 0, 0
    local gr = seg and seg.gr
    local ok = gr and #gr >= 2
    if ok then
        local step = seg.grStep or 1
        local maxV = 1
        for i = 1, #gr do maxV = max(maxV, gr[i] / step, (seg.grh[i] or 0) / step) end
        maxV = maxV * 1.1
        local _, cls = UnitClass("player")
        local cc = M.ClassColor(cls) or { r = 1, g = 1, b = 1 }
        Series(gr, step, { 0.9, 0.3, 0.25 }, 24, maxV, true)
        Series(seg.grh, step, { 0.3, 0.85, 0.35 }, 20, maxV, false)
        Series(seg.grm, step, { cc.r, cc.g, cc.b }, 20, maxV, false)
        local dur = #gr * step
        for i = 0, 4 do
            G.yLabels[i]:SetText(M.Short(maxV * i / 4))
            G.xLabels[i]:SetText(M.Time(dur * i / 4))
        end
        G.legend:SetText(format("|cffe64d40%s|r   |cff4dd959%s|r   |cff%02x%02x%02x%s|r",
            L["Group DPS"], L["Group HPS"], cc.r * 255, cc.g * 255, cc.b * 255, L["Your DPS"]))
        G.empty:Hide()
    else
        for i = 0, 4 do G.yLabels[i]:SetText(""); G.xLabels[i]:SetText("") end
        G.legend:SetText("")
        G.empty:Show()
    end
    for i = G.used + 1, #G.lines do G.lines[i]:Hide() end
    for i = G.usedCols + 1, #G.cols do G.cols[i]:Hide() end
    G.title:SetText(L["Combat graph"] .. ": " .. M:SegmentLabel(G.segKey) ..
        (seg and ("  |cff999999" .. M.Time(M:Duration(seg)) .. "|r") or ""))
end

function M:OpenGraph(segKey)
    Build()
    if segKey == "total" then segKey = "current" end
    G.segKey = segKey or "current"
    G.frame:Show()
    G:Draw()
end

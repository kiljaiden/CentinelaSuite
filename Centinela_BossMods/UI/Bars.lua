--[[
    Centinela Boss Mods - barras de tiempo
    Dos estilos: "normal" (barra plana Forever) y "bun" (capsula redondeada con icono circular, idea de exBoss).
    Dos grupos: el normal y el grande; una barra que vence pronto (ajuste enlargeTime) salta al grande.
    Clic derecho: ocultar; Mayus+clic: compartir en el chat del grupo (si las barras son pulsables).
    API: Start, Stop, StopPrefix, StopOwner, StopAll, Get, Each, ListOwner, GetRemaining, AddTime, ApplySettings, Test.
]]
local _, NS = ...
local C = Centinela
local BM = C.BM
local L = NS.L

local Bars = {}
BM.Bars = Bars
if C.Bars == nil then C.Bars = Bars end

Bars.colors = {
    cd = { 0.25, 0.55, 1 }, next = { 0.25, 0.55, 1 }, cast = { 1, 0.55, 0.1 }, active = { 1, 0.8, 0.2 },
    target = { 0.75, 0.35, 1 }, adds = { 0.3, 0.85, 0.3 }, phase = { 0.2, 0.9, 0.55 }, berserk = { 0.9, 0.1, 0.1 },
    pull = { 1, 0.3, 0.1 }, ["break"] = { 0.3, 0.9, 0.3 }, custom = { 0.78, 0.64, 0.35 },
}
local function db() return BM.db.bars end
function Bars:GetColor(key)
    if not db().typeColors then return BM.COLORS.bronze end
    return Bars.colors[key] or Bars.colors.custom
end

-------------------------------------------------------------------------------
-- Marcos de barra
-------------------------------------------------------------------------------
local pool = {}
local function NewBar()
    local f = CreateFrame("Frame", nil, BM:Holder("bossmods"))
    f:SetFrameStrata("MEDIUM")
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.capL = f:CreateTexture(nil, "BACKGROUND")
    f.capR = f:CreateTexture(nil, "BACKGROUND")
    f.sb = CreateFrame("StatusBar", nil, f)
    f.sb:SetMinMaxValues(0, 1)
    f.sbBg = f.sb:CreateTexture(nil, "BACKGROUND")
    f.sbBg:SetAllPoints()
    f.iconFrame = CreateFrame("Frame", nil, f)
    f.iconBack = f.iconFrame:CreateTexture(nil, "BACKGROUND")
    f.icon = f.iconFrame:CreateTexture(nil, "ARTWORK")
    f.iconRing = f.iconFrame:CreateTexture(nil, "OVERLAY")
    f.text = f.sb:CreateFontString(nil, "OVERLAY")
    f.text:SetJustifyH("LEFT")
    f.timer = f.sb:CreateFontString(nil, "OVERLAY")
    f.timer:SetJustifyH("RIGHT")
    f.spark = f.sb:CreateTexture(nil, "OVERLAY")
    f.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
    f.spark:SetBlendMode("ADD")
    f.spark:SetWidth(14)
    f:SetScript("OnMouseUp", function(self, button)
        local bar = self.bar
        if not bar or not db().clickable then return end
        if button == "RightButton" then Bars:Stop(bar.id)
        elseif button == "LeftButton" and IsShiftKeyDown() then
            local chan = C:GetGroupChannel()
            if chan then SendChatMessage(string.format(L.BAR_SHARE, C.StripCodes(bar.text), C.FormatTime(bar.endTime - GetTime())), chan) end
        end
    end)
    return f
end

local function Style(f, bar, big)
    local d = db()
    local h = d.style == "bun" and d.bunHeight or d.height
    local c = Bars:GetColor(bar.color)
    local tex = BM:BarTexture()
    f:SetScale((d.scale or 1) * (big and d.bigScale or 1))
    f:SetWidth(d.width); f:SetHeight(h)
    f.sb:SetStatusBarTexture(tex)
    f.sb:SetStatusBarColor(c[1], c[2], c[3])
    f.sbBg:SetTexture(tex)
    f.sbBg:SetVertexColor(c[1] * 0.2, c[2] * 0.2, c[3] * 0.2, d.bgAlpha)
    BM:SetFont(f.text, d.fontSize, "OUTLINE")
    BM:SetFont(f.timer, d.fontSize, "OUTLINE")
    f.text:SetTextColor(BM.COLORS.text[1], BM.COLORS.text[2], BM.COLORS.text[3])
    f.timer:SetTextColor(1, 1, 1)
    f.text:SetText(bar.text)
    f.icon:SetTexture(bar.icon or "Interface\\Icons\\INV_Misc_PocketWatch_01")
    f.spark:SetHeight(h * 2)
    f.iconFrame:ClearAllPoints(); f.sb:ClearAllPoints(); f.text:ClearAllPoints(); f.timer:ClearAllPoints()
    f.bg:ClearAllPoints(); f.capL:ClearAllPoints(); f.capR:ClearAllPoints()
    if d.style == "bun" then
        -- capsula: fondo con extremos redondos, icono redondo con anillo de su color a la izquierda
        local r = h / 2
        f:SetBackdrop(nil)
        for _, t in ipairs({ f.bg, f.capL, f.capR }) do t:Show(); t:SetVertexColor(0.05, 0.04, 0.03, 0.92) end
        f.capL:SetTexture(BM.MEDIA .. "circle"); f.capL:SetTexCoord(0, 0.5, 0, 1)
        f.capR:SetTexture(BM.MEDIA .. "circle"); f.capR:SetTexCoord(0.5, 1, 0, 1)
        f.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
        f.capL:SetWidth(r); f.capL:SetHeight(h); f.capL:SetPoint("LEFT", f, "LEFT", 0, 0)
        f.capR:SetWidth(r); f.capR:SetHeight(h); f.capR:SetPoint("RIGHT", f, "RIGHT", 0, 0)
        f.bg:SetPoint("TOPLEFT", f.capL, "TOPRIGHT"); f.bg:SetPoint("BOTTOMRIGHT", f.capR, "BOTTOMLEFT")
        local s = h + 6
        f.iconFrame:SetWidth(s); f.iconFrame:SetHeight(s)
        f.iconFrame:SetPoint("CENTER", f, "LEFT", r, 0)
        f.iconFrame:SetFrameLevel(f:GetFrameLevel() + 3)
        f.iconBack:SetTexture(BM.MEDIA .. "circle"); f.iconBack:SetAllPoints(); f.iconBack:SetVertexColor(0, 0, 0, 1)
        f.icon:ClearAllPoints(); f.icon:SetPoint("CENTER"); f.icon:SetWidth(s * 0.84); f.icon:SetHeight(s * 0.84)
        if bar.icon and SetPortraitToTexture and not pcall(SetPortraitToTexture, f.icon, bar.icon) then f.icon:SetTexture(bar.icon) end
        f.icon:SetTexCoord(0, 1, 0, 1)
        f.iconRing:SetTexture(BM.MEDIA .. "ring"); f.iconRing:SetAllPoints(); f.iconRing:SetVertexColor(c[1], c[2], c[3], 1)
        f.iconRing:Show(); f.iconBack:Show()
        if d.icon then f.iconFrame:Show() else f.iconFrame:Hide() end
        local inset = 3
        f.sb:SetPoint("TOPLEFT", f, "TOPLEFT", (d.icon and (s + d.bunIconGap - 4) or r), -inset)
        f.sb:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -r, inset)
    else
        for _, t in ipairs({ f.bg, f.capL, f.capR }) do t:Hide() end
        if d.border then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
            f:SetBackdropColor(0, 0, 0, d.bgAlpha)
            local b = BM.COLORS.bronze
            f:SetBackdropBorderColor(b[1] * 0.6, b[2] * 0.6, b[3] * 0.6, 1)
            f.sb:SetPoint("TOPLEFT", 1, -1); f.sb:SetPoint("BOTTOMRIGHT", -1, 1)
        else
            f:SetBackdrop(nil)
            f.sb:SetAllPoints()
        end
        f.iconFrame:SetWidth(h); f.iconFrame:SetHeight(h)
        f.iconFrame:SetPoint("RIGHT", f, "LEFT", -2, 0)
        f.icon:ClearAllPoints(); f.icon:SetAllPoints(); f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        f.iconRing:Hide(); f.iconBack:Hide()
        if d.icon then f.iconFrame:Show() else f.iconFrame:Hide() end
    end
    f.timer:SetPoint("RIGHT", f.sb, "RIGHT", -4, 0)
    f.text:SetPoint("LEFT", f.sb, "LEFT", 4, 0)
    f.text:SetPoint("RIGHT", d.showTime and f.timer or f.sb, d.showTime and "LEFT" or "RIGHT", -4, 0)
    if d.showTime then f.timer:Show() else f.timer:Hide() end
    if d.spark then f.spark:Show() else f.spark:Hide() end
    f:EnableMouse(d.clickable and true or false)
end

-------------------------------------------------------------------------------
-- Grupos
-------------------------------------------------------------------------------
local anchor, bigAnchor
local active = {}     -- id -> bar
local driver = CreateFrame("Frame")
driver:Hide()

local function Acquire(bar)
    local f = table.remove(pool) or NewBar()
    f.bar = bar
    bar.frame = f
    return f
end
local function Release(bar)
    local f = bar.frame
    if not f then return end
    f:Hide(); f:ClearAllPoints(); f.bar = nil
    pool[#pool + 1] = f
    bar.frame = nil
end

local sortedN, sortedB = {}, {}
local function SortByEnd(a, b) return a.endTime < b.endTime end
function Bars:Layout()
    if not anchor then return end
    local d = db()
    wipe(sortedN); wipe(sortedB)
    for _, bar in pairs(active) do
        if bar.big then sortedB[#sortedB + 1] = bar else sortedN[#sortedN + 1] = bar end
    end
    table.sort(sortedN, SortByEnd); table.sort(sortedB, SortByEnd)
    for g, list in ipairs({ sortedN, sortedB }) do
        local anc = g == 1 and anchor or bigAnchor
        local prev
        for i, bar in ipairs(list) do
            local f = bar.frame
            f:ClearAllPoints()
            if g == 1 and i > d.maxBars then f:Hide()
            else
                f:Show()
                local gap = (d.style == "bun" and 6 or d.spacing)
                if not prev then
                    if d.growUp then f:SetPoint("BOTTOM", anc, "TOP", 0, 2) else f:SetPoint("TOP", anc, "BOTTOM", 0, -2) end
                else
                    if d.growUp then f:SetPoint("BOTTOM", prev, "TOP", 0, gap) else f:SetPoint("TOP", prev, "BOTTOM", 0, -gap) end
                end
                prev = f
            end
        end
    end
    if BM.Panels then BM.Panels:Reanchor() end
end

-- El ultimo marco visible de las barras normales (el panel de jefe se pega debajo)
function Bars:Tail()
    local last = anchor
    for _, bar in ipairs(sortedN) do if bar.frame and bar.frame:IsShown() then last = bar.frame end end
    return last, anchor
end

function Bars:Start(id, text, duration, icon, colorKey, owner, elapsedOffset)
    if not anchor or not BM.db.enabled then return end
    elapsedOffset = elapsedOffset or 0
    if not duration or duration - elapsedOffset <= 0 then return end
    local bar = active[id]
    if not bar then bar = { id = id }; active[id] = bar end
    local now = GetTime()
    bar.text, bar.duration, bar.icon, bar.color, bar.owner = text, duration, icon, colorKey or "custom", owner
    bar.startTime = now - elapsedOffset
    bar.endTime = bar.startTime + duration
    bar.big = false
    bar.preDone, bar.lastCount = nil, nil
    if not bar.frame then Acquire(bar) end
    Style(bar.frame, bar, false)
    bar.frame:SetAlpha(1)
    Bars:Layout()
    driver:Show()
    return bar
end

function Bars:Stop(id, noLayout)
    local bar = active[id]
    if not bar then return end
    active[id] = nil
    Release(bar)
    if not noLayout then Bars:Layout() end
end
function Bars:StopPrefix(prefix)
    local n = #prefix
    for id in pairs(active) do if id:sub(1, n) == prefix then Bars:Stop(id, true) end end
    Bars:Layout()
end
function Bars:StopOwner(owner)
    for id, bar in pairs(active) do if bar.owner == owner then Bars:Stop(id, true) end end
    Bars:Layout()
end
function Bars:StopAll() for id in pairs(active) do Bars:Stop(id, true) end Bars:Layout() end
function Bars:Get(id) return active[id] end
function Bars:Each(fn) for _, bar in pairs(active) do fn(bar) end end
function Bars:ListOwner(owner, max)
    local list = {}
    for _, bar in pairs(active) do if bar.owner == owner then list[#list + 1] = bar end end
    table.sort(list, SortByEnd)
    if max then for i = #list, max + 1, -1 do list[i] = nil end end
    return list
end
function Bars:GetRemaining(id)
    local bar = active[id]
    return bar and math.max(0, bar.endTime - GetTime()) or 0
end
function Bars:AddTime(id, sec)
    local bar = active[id]
    if not bar then return end
    bar.endTime = bar.endTime + sec
    bar.duration = bar.duration + sec
    Bars:Layout()
end

-------------------------------------------------------------------------------
-- Pasada por fotograma
-------------------------------------------------------------------------------
local acc = 0
driver:SetScript("OnUpdate", function(self, el)
    acc = acc + el
    if acc < 0.03 then return end
    acc = 0
    local d = db()
    local now = GetTime()
    local relayout, any = false, false
    for id, bar in pairs(active) do
        any = true
        local rem = bar.endTime - now
        if rem <= 0 then
            Bars:Stop(id, true)
            relayout = true
        else
            local f = bar.frame
            local v = rem / bar.duration
            if d.fill then v = 1 - v end
            f.sb:SetValue(v)
            f.timer:SetText(C.FormatRemaining(rem))
            if d.spark then
                f.spark:ClearAllPoints()
                f.spark:SetPoint("CENTER", f.sb, "LEFT", f.sb:GetWidth() * v, 0)
            end
            -- las que vencen pronto se agrandan
            if d.enlarge and not bar.big and rem <= d.enlargeTime and bar.duration > d.enlargeTime + 2 then
                bar.big = true
                Style(f, bar, true)
                relayout = true
            end
            if d.flashEnd and rem < 4 then f:SetAlpha(0.55 + 0.45 * math.abs(math.sin(now * 5)))
            else f:SetAlpha(1) end
            -- aviso previo de la habilidad (ajuste «Aviso previo» de su ficha)
            if bar.pre and bar.pre > 0 and not bar.preDone and rem <= bar.pre and bar.duration > bar.pre + 1 then
                bar.preDone = true
                BM.Warnings:Show(string.format(L.PRE_WARN, bar.preText or bar.text, math.floor(bar.pre + 0.5)),
                    bar.icon, { 1, 0.85, 0.3 }, BM.db.bossSounds.pre)
            end
            if BM.Voice then BM.Voice:Tick(bar, rem) end
        end
    end
    if relayout then Bars:Layout() end
    if not any then self:Hide() end
end)

-------------------------------------------------------------------------------
-- Anclas, ajustes y prueba
-------------------------------------------------------------------------------
local function MakeAnchor(name, label, key, point)
    local f = CreateFrame("Frame", name, BM:Holder("bossmods"))
    f:SetWidth(db().width); f:SetHeight(8)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(); f.bg:SetTexture(0.78, 0.64, 0.35, 0.4)
    f.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.label:SetPoint("BOTTOM", f, "TOP", 0, 2); f.label:SetText(label)
    f.bg:Hide(); f.label:Hide()
    BM:Movable(f, label, key, point)
    return f
end

function Bars:ShowAnchors(on)
    for _, a in ipairs({ anchor, bigAnchor }) do
        if a then
            if on then a.bg:Show(); a.label:Show() else a.bg:Hide(); a.label:Hide() end
            if not a.cenEdit then a:EnableMouse(on) end
        end
    end
end

function Bars:ApplySettings()
    if not anchor then return end
    anchor:SetWidth(db().width); bigAnchor:SetWidth(db().width)
    for _, bar in pairs(active) do if bar.frame then Style(bar.frame, bar, bar.big) end end
    Bars:Layout()
end

Bars.testTimers = {
    { 9, "Interface\\Icons\\Spell_Shadow_DeathAndDecay", "cd" },
    { 16, "Interface\\Icons\\Spell_Frost_FrostNova", "cast" },
    { 24, "Interface\\Icons\\Ability_Creature_Disease_02", "target" },
    { 38, "Interface\\Icons\\Spell_Fire_Fireball02", "adds" },
    { 60, "Interface\\Icons\\Spell_Shadow_UnholyFrenzy", "berserk" },
}
function Bars:Test()
    for i, t in ipairs(Bars.testTimers) do
        local text = (t[3] == "berserk") and L.TIMER_berserk or (L.TEST_BAR .. " " .. i)
        Bars:Start("test:" .. i, text, t[1], t[2], t[3], "test")
    end
end

function Bars:Init()
    anchor = MakeAnchor("CentinelaBMBarAnchor", L.ANCHOR_BARS, "bars", { "CENTER", "CENTER", -380, 120 })
    bigAnchor = MakeAnchor("CentinelaBMBigBarAnchor", L.ANCHOR_BIGBARS, "bigbars", { "CENTER", "CENTER", 0, -150 })
    Bars.anchor, Bars.bigAnchor = anchor, bigAnchor
    BM:OnApply(function() Bars:ApplySettings() end)
end

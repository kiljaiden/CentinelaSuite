--[[
    Centinela Damage Meter - opciones.
    Con la Suite: páginas en el centro de control (C:RegisterAddon, key = "meter").
    Sin ella: ventana propia (/cdm opciones) con fichas General, Barras, Datos y Ventanas.
]]
local _, NS = ...
local M = NS.M
local L = NS.L

local S = {}
M.OptionSections = S

local OUTLINES = { { value = "", text = "None" }, { value = "OUTLINE", text = "Outline" }, { value = "THICKOUTLINE", text = "Thick outline" } }
local RESET_OPTS = { { value = "ask", text = "Ask" }, { value = "yes", text = "Always" }, { value = "no", text = "Never" } }
local function Localized(list)
    local out = {}
    for i, o in ipairs(list) do out[i] = { value = o.value, text = L[o.text] } end
    return out
end

function S.general(lay)
    lay:Header(L["General"])
    lay:Check(L["Collect data"], "enabled", function(v) if not v then M:EndSegment() end end)
    lay:Check(L["Hide out of combat"], "hideOOC")
    lay:Check(L["Hide when not in a group"], "hideSolo")
    lay:Check(L["Lock windows"], "locked")
    lay:Check(L["Snap windows together"], "snap")
    lay:Check(L["Show tooltips"], "tooltips")
    lay:Check(L["Always show your own bar"], "showSelf")
    lay:Slider(L["Refresh interval (s)"], "updateInterval", 0.2, 2, 0.1)
    lay:Slider(L["Scale"], "scale", 0.5, 2, 0.05)
    lay:Slider(L["Opacity"], "alpha", 0.2, 1, 0.05)
    return lay.y
end

function S.bars(lay)
    lay:Header(L["Bars"])
    lay:Slider(L["Bar height"], "barHeight", 10, 32, 1)
    lay:Slider(L["Bar spacing"], "barSpacing", 0, 6, 1)
    lay:Slider(L["Title height"], "titleHeight", 14, 28, 1)
    lay:Slider(L["Font size"], "fontSize", 8, 18, 1)
    lay:Select(L["Bar texture"], "texture", function() return M:TextureList() end)
    lay:Select(L["Font"], "font", function() return M:FontList() end)
    lay:Select(L["Font outline"], "fontOutline", Localized(OUTLINES))
    lay:Slider(L["Background opacity"], "bgAlpha", 0, 1, 0.05)
    lay:Check(L["Class colors"], "classColors")
    lay:Check(L["Class / specialization icons"], "showIcons")
    lay:Check(L["Show rank"], "showRank")
    lay:Check(L["Show amount"], "showNumber")
    lay:Check(L["Show percent"], "showPercent")
    lay:Check(L["Show per second"], "showRate")
    return lay.y
end

function S.data(lay)
    lay:Header(L["Data"])
    lay:Slider(L["Segments kept this session"], "maxSegments", 3, 40, 1)
    lay:Slider(L["Segments saved on logout"], "savedSegments", 0, 20, 1)
    lay:Note(L["On logout only the last segments are saved (boss fights first), without work fields, so the meter does not fill the memory."])
    lay:Check(L["Save the overall segment"], "saveTotal")
    lay:Check(L["Keep trash fights"], "keepTrash")
    lay:Check(L["DPS/HPS by active time"], "activeTime")
    lay:Check(L["Healing includes absorbs"], "healAbsorbs")
    lay:Select(L["Reset when entering an instance"], "resetOnInstance", Localized(RESET_OPTS))
    lay:Slider(L["Events kept before each death"], "deathEvents", 5, 30, 1)
    return lay.y
end

function S.windows(lay)
    lay:Header(L["Windows"])
    lay:Note(L["Click a bar: spells. Ctrl+click: targets. Alt+click or middle click: player details (with compare). Shift+click: report. Right click: back. Mouse wheel: scroll."])
    lay:Button(L["New window"], function() M.Windows:AddWindow() end)
    lay:Button(L["Show / hide windows"], function() M.Windows:Toggle() end)
    lay:Button(L["Reset positions"], function() M.Windows:ResetPositions() end)
    lay:Button(L["Combat graph"], function() M:OpenGraph("current") end)
    lay:Button(L["Player details"], function() M:OpenDetail("current", UnitGUID("player"), "damage") end)
    lay:Button(L["Reset data"], function() M:AskReset() end)
    lay:Note(L["Lives alongside Details, Skada and the Wargames Raid Tools meter: it never turns them off."])
    lay:Note("|cff888888" .. M.AUTHOR .. "|r")
    return lay.y
end

-------------------------------------------------------------------------------
-- Ventana propia (sin la Suite)
-------------------------------------------------------------------------------
local O = {}
local TABS = { { "general", "General" }, { "bars", "Bars" }, { "data", "Data" }, { "windows", "Windows" } }

local function Build()
    if O.frame then return end
    local th = M:Theme()
    local f = CreateFrame("Frame", "CentinelaMeterOptions", UIParent)
    O.frame = f
    f:SetWidth(400); f:SetHeight(640)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    M:Backdrop(f, 0.97, th.accent)
    tinsert(UISpecialFrames, "CentinelaMeterOptions")
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    local title = f:CreateFontString(nil, "OVERLAY")
    M:StyleText(title, 14)
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("|cffc8a45aCentinela|r Damage Meter  |cff888888" .. M.VERSION .. "|r")
    O.pages, O.tabs = {}, {}
    local x = 12
    for i, t in ipairs(TABS) do
        local key = t[1]
        local b = M:TextButton(f, L[t[2]], 90, 20, function() O:Select(key) end)
        b:SetPoint("TOPLEFT", x, -32)
        x = x + 94
        b.key = key
        O.tabs[i] = b
        local page = CreateFrame("Frame", nil, f)
        page:SetPoint("TOPLEFT", 0, -56); page:SetPoint("BOTTOMRIGHT", 0, 0)
        S[key](M:NewLayout(page, 18, 4))
        page:Hide()
        O.pages[key] = page
    end
    f:Hide()
end

function O:Select(key)
    local th = M:Theme()
    for k, p in pairs(O.pages) do if k == key then p:Show() else p:Hide() end end
    for _, b in ipairs(O.tabs) do
        if b.key == key then b:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 1)
        else b:SetBackdropBorderColor(th.border[1], th.border[2], th.border[3], 1) end
    end
end

function M:OpenOwnOptions()
    Build()
    O.frame:Show()
    O:Select(O.current or "general")
end

function M:OpenOptions()
    local C = M:Suite()
    if C and type(C.Open) == "function" and M.suitePages then
        local ok = pcall(C.Open, C, "meter")
        if ok then return end
    end
    M:OpenOwnOptions()
end

-------------------------------------------------------------------------------
-- Páginas en el centro de control de la Suite
-------------------------------------------------------------------------------
-- (6.0.1) con Wargames Medidor cargado, las páginas solo dicen que este medidor está apartado
local function Ceded(parent)
    local t = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    t:SetPoint("TOPLEFT", 16, -16); t:SetWidth(520); t:SetJustifyH("LEFT")
    t:SetText("El medidor de daño de la comunidad es |cffd4a017Wargames Medidor|r (/wmed). Mientras esté cargado, este medidor queda apagado y sin ventanas. Para volver a usarlo, apaga «Medidor único» en las opciones de Wargames Medidor y recarga (/reload).")
    return 80
end

function M:RegisterSuite()
    local C = M:Suite()
    if not C then return end
    local ok, err = pcall(C.RegisterAddon, C, {
        key = "meter",
        title = "Damage Meter",
        icon = "Interface\\Icons\\Ability_Warrior_BattleShout",
        order = 40,
        pages = function(P)
            P:Page({ key = "meter", title = "Damage Meter", icon = "Interface\\Icons\\Ability_Warrior_BattleShout" })
            P:Custom("meter", function(parent) if M.ceded then return Ceded(parent) end return S.windows(M:NewLayout(parent, 16, 8)) + 10 end)
            P:Page({ key = "meter_general", title = L["General"], parent = "meter" })
            P:Custom("meter_general", function(parent) if M.ceded then return Ceded(parent) end return S.general(M:NewLayout(parent, 16, 8)) + 10 end)
            P:Page({ key = "meter_bars", title = L["Bars"], parent = "meter" })
            P:Custom("meter_bars", function(parent) if M.ceded then return Ceded(parent) end return S.bars(M:NewLayout(parent, 16, 8)) + 10 end)
            P:Page({ key = "meter_data", title = L["Data"], parent = "meter" })
            P:Custom("meter_data", function(parent) if M.ceded then return Ceded(parent) end return S.data(M:NewLayout(parent, 16, 8)) + 10 end)
            P:Button("meter", L["Open the meter's own options window"], function() M:OpenOwnOptions() end)
        end,
        onInit = function() end,
    })
    if ok then M.suitePages = true elseif err then geterrorhandler()(err) end
end

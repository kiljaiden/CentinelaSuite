-- Panel de ajustes adaptado de la interfaz Forever (MIT, ver LICENSE.txt). Adaptado para Centinela.
--[[
    Centinela UI (ajustes) - Las pestañas de la interfaz Forever dentro del centro de control de Centinela
    Sustituye a la ventana propia de ajustes: cada pestaña se pinta en su página del centro de control
    (Nucleo/Paginas.lua la crea y llama a Panel:Render al mostrarse). Mantiene la API que usan las pestañas:
    RegisterTab, SelectTab, currentTab, scrollWidget, subTabSetters, indexing, frame, escala...
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
if not addon then return end
local C = Centinela
local CUI = addon.CUI or {}

local LO = addon.LO or setmetatable({}, { __index = function(_, k) return k end })
local AceGUI = LibStub("AceGUI-3.0")
local FUI = addon.ForeverUI

local Panel = {}
addon.OptionsPanel = Panel

Panel.tabs, Panel.tabOrder = {}, {}
Panel.currentTab = nil
Panel.scrollWidget = nil
Panel.subTabSetters = Panel.subTabSetters or {}
Panel.indexing = false        -- el buscador es el del centro de control: nunca se indexa aquí

local SCROLL_MARGIN = 4
local SCROLL_CONTENT_OFFSET = 28
local CONTENT_W = 620

function Panel:RegisterTab(key, text, builder, order)
    self.tabs[key] = { text = text, value = key, builder = builder, order = order or 999 }
    self.tabOrder = {}
    for k in pairs(self.tabs) do self.tabOrder[#self.tabOrder + 1] = k end
    table.sort(self.tabOrder, function(a, b) return (self.tabs[a].order or 999) < (self.tabs[b].order or 999) end)
end

-- Marco del centro de control donde se pinta la pestaña (lo crea Nucleo/Paginas.lua)
local function HostPage(key)
    return CUI.hosts and CUI.hosts[key]
end

function Panel:GetScrollContentWidth()
    local page = HostPage(self.currentTab)
    local w = page and page:GetWidth() or 0
    if w <= 0 then w = CONTENT_W end
    return w - SCROLL_CONTENT_OFFSET
end

function Panel:RefreshContentSize()
    if self.scrollWidget then
        self.scrollWidget.content:SetWidth(self:GetScrollContentWidth())
        self.scrollWidget:DoLayout()
    end
end

function Panel:EnforceLayers()
    local page = HostPage(self.currentTab)
    if page and FUI and FUI.EnforceLayering then FUI.EnforceLayering(page) end
end

function Panel:SetHeaderTitle() end

local function Release()
    local sw = Panel.scrollWidget
    if not sw then return end
    local PC = addon.PanelControls
    if PC and PC.ClearSearchFontTags then pcall(PC.ClearSearchFontTags, PC, sw) end
    sw:ReleaseChildren()
    AceGUI:Release(sw)
    Panel.scrollWidget = nil
end
Panel.Release = Release

-- Nota de la página de módulos: cuáles cedió la interfaz a una pieza propia o a ElvUI
local function ModulesNote(scroll)
    local prof = addon.db and addon.db.profile
    if not (prof and type(prof.cenOff) == "table" and next(prof.cenOff)) then return end
    local names = {}
    for m in pairs(prof.cenOff) do names[#names + 1] = m end
    table.sort(names)
    local es = GetLocale() == "esES" or GetLocale() == "esMX"
    local note = AceGUI:Create("Label")
    note:SetFullWidth(true)
    note:SetText((es and "|cffc8a45aCentinela|r tiene en pausa estos módulos porque ya los hace una pieza propia que está encendida, ElvUI o un accesorio especialista (ver Convivencia). Se aplica al recargar: "
        or "|cffc8a45aCentinela|r paused these modules because an own piece that is on (or ElvUI) already does the same. Turn the piece off to use them again; applies on reload: ")
        .. "|cffffd100" .. table.concat(names, ", ") .. "|r")
    scroll:AddChild(note)
end

-- Dibuja la pestaña dentro de su página (la llama la página al mostrarse)
function Panel:Render(key)
    local page = HostPage(key)
    local tab = self.tabs[key]
    if not page or not tab then return end

    local savedOffset
    if self.currentTab == key and self.scrollWidget then
        local st = self.scrollWidget.status or self.scrollWidget.localstatus
        savedOffset = st and st.offset
    end
    Release()
    self.currentTab = key

    local scroll = AceGUI:Create("ScrollFrame")
    scroll:SetLayout("Flow")
    local sf = scroll.frame
    sf:SetParent(page)
    sf:ClearAllPoints()
    sf:SetPoint("TOPLEFT", page, "TOPLEFT", SCROLL_MARGIN, -SCROLL_MARGIN)
    sf:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -SCROLL_MARGIN, SCROLL_MARGIN)
    sf:SetFrameStrata(page:GetFrameStrata())
    sf:SetFrameLevel(page:GetFrameLevel() + 2)
    sf:Show()
    if FUI and FUI.SkinScrollBar then pcall(FUI.SkinScrollBar, scroll) end
    scroll.content:SetWidth(self:GetScrollContentWidth())
    self.scrollWidget = scroll

    if key == "modules" then ModulesNote(scroll) end
    local ok, err = pcall(tab.builder, scroll)
    if not ok then
        local lbl = AceGUI:Create("Label")
        lbl:SetText("|cFFFF0000" .. (LO["Error:"] or "Error:") .. "|r " .. tostring(err))
        lbl:SetFullWidth(true)
        scroll:AddChild(lbl)
        geterrorhandler()(err)
    end
    scroll:DoLayout()
    self:EnforceLayers()
    if savedOffset and savedOffset ~= 0 then
        local st = scroll.status or scroll.localstatus
        if st then st.offset = savedOffset; scroll:FixScroll() end
    end

    -- AceGUI recicla los controles: se vuelven a vestir cuando el diseño se asienta
    if not Panel.reskinFrame then
        Panel.reskinFrame = CreateFrame("Frame")
        Panel.reskinFrame:Hide()
        Panel.reskinFrame:SetScript("OnUpdate", function(f, e)
            f.elapsed = (f.elapsed or 0) + e
            if f.elapsed < 0.15 then return end
            f:Hide()
            local PC = addon.PanelControls
            if Panel.scrollWidget and PC and PC.ReskinAll then pcall(PC.ReskinAll, PC, Panel.scrollWidget) end
        end)
    end
    Panel.reskinFrame.elapsed = 0
    Panel.reskinFrame:Show()
end

-- Las pestañas la llaman para redibujarse o para saltar a otra
function Panel:SelectTab(key, highlight)
    if not self.tabs[key] then return end
    if highlight and highlight.subTab and self.subTabSetters[key] then self.subTabSetters[key](highlight.subTab) end
    local page = HostPage(key)
    if page and page:IsVisible() then
        self:Render(key)
    elseif CUI.Open then
        CUI:Open(key)
    end
end

-- Escala de la ventana: la lleva el centro de control; la escala de la IU sigue siendo de la interfaz
function Panel:GetScale()
    local p = addon.db and addon.db.profile
    return tonumber(p and p.optionsPanelScale) or 1
end
function Panel:ApplyScale() end
function Panel:SetScale(value)
    if addon.db and addon.db.profile then addon.db.profile.optionsPanelScale = value end
end
function Panel:SetUIScale(value)
    addon.UIScale.SetValue(value)
    if not IsMouseButtonDown("LeftButton") then addon.UIScale.Apply() return end
    local w = Panel.uiScaleWaiter or CreateFrame("Frame")
    Panel.uiScaleWaiter = w
    w:SetScript("OnUpdate", function(f)
        if IsMouseButtonDown("LeftButton") then return end
        f:SetScript("OnUpdate", nil)
        addon.UIScale.Apply()
    end)
end
function Panel:ApplyUIScale() addon.UIScale.Apply() end

function Panel:Open(tab)
    if InCombatLockdown() then
        if addon.Error then addon:Error(LO["Cannot open options during combat."]) end
        return
    end
    if type(tab) ~= "string" or not self.tabs[tab] then tab = self.currentTab end
    if CUI.Open then CUI:Open(tab) end
end

function Panel:IsOpen()
    local f = C.Control and C.Control.frame
    local cur = C.Control and C.Control.current
    return (f and f:IsShown() and cur and cur.def and cur.def.key == "ui") and true or false
end

function Panel:Close()
    Release()
    self.currentTab = nil
    if self:IsOpen() then C:CloseControl() end
end

function Panel:Toggle(tab)
    if self:IsOpen() then self:Close() else self:Open(tab) end
end

-- Las pestañas consultan Panel.frame (mostrarse, ocultarse): es el centro de control
Panel.frame = setmetatable({}, { __index = function(_, k)
    local f = _G.CentinelaControlFrame
    if not f then
        if k == "IsShown" or k == "IsVisible" then return function() return false end end
        if k == "HookScript" then return function() end end
        return nil
    end
    local v = f[k]
    if type(v) == "function" then return function(_, ...) return v(f, ...) end end
    return v
end })

-- Los avisos que abren las pestañas tienen que quedar por encima de los menús de AceGUI
hooksecurefunc("StaticPopup_Show", function()
    if not Panel:IsOpen() then return end
    for i = 1, STATICPOPUP_NUMDIALOGS or 4 do
        local p = _G["StaticPopup" .. i]
        if p and p:IsShown() then p:SetFrameStrata("FULLSCREEN_DIALOG"); p:Raise() end
    end
end)

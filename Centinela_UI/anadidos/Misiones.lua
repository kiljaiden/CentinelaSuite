--[[
    Centinela UI - Registro de misiones con el diseño Forever (3.3.5)
      * Marco de metal con retrato (el libro de misiones), fondo de roca y franjas de la barra de título
      * Lista a la izquierda sobre el fondo del registro moderno: cabeceras en barra oscura con su botón de
        plegar (+/-) y misiones con el color de su dificultad
      * Detalles a la derecha sobre la página de pergamino
      * Contador de misiones dorado, botones rojos y barras de desplazamiento Forever
    Es el registro de Blizzard (misiones, recompensas, mapa, compartir y abandonar siguen funcionando igual):
    solo se cambia el arte. Se apaga poniendo cenQuestLog = false en el perfil de Forever.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI
local Skin = addon.CenSkins
if not Skin then return end

local W8 = "Interface\\Buttons\\WHITE8X8"
local TEX = addon._dir or "Interface\\AddOns\\Centinela_UI\\Textures\\"

local function enabled()
    local p = addon.db and addon.db.profile
    return not (p and (p.cenQuestLog == false or p.cenSkins == false))
end

-- Textura del atlas de Forever (el de retail o el de las piezas Forever)
local function Put(t, name)
    local e = (addon.atlasinfo and addon.atlasinfo[name]) or (addon.ForeverAtlas and addon.ForeverAtlas[name])
    if e then t:SetTexture(e[1]); t:SetTexCoord(e[4], e[5], e[6], e[7]) end
    return e
end

local function Slices(host, layout)
    local NS = _G.Centinela_UI_NineSlice
    local l = NS and NS.GetLayout and NS.GetLayout(layout)
    if l then NS.ApplyLayout(host, l) end
end

-- Panel hundido (marco interior de retail) con un fondo
local function Pane(parent, l, t, w, h, fill)
    local p = CreateFrame("Frame", nil, parent)
    p._cenOwn = true
    p:SetPoint("TOPLEFT", parent, "TOPLEFT", l, t)
    p:SetWidth(w); p:SetHeight(h)
    Slices(p, "InsetFrameTemplate")
    p.fill = p:CreateTexture(nil, "BACKGROUND")
    p.fill._cenOwn = true
    p.fill:SetPoint("TOPLEFT", 3, -3); p.fill:SetPoint("BOTTOMRIGHT", -3, 3)
    if not Put(p.fill, fill) then p.fill:SetTexture(W8); p.fill:SetVertexColor(0.08, 0.07, 0.06, 0.95) end
    return p
end

local QUEST_ART = { "interface\\questframe\\ui%-questlog", "common%-input%-border", "ui%-character%-scrollbar",
                    "interface\\questframe\\ui%-questlogdualpane" }

-------------------------------------------------------------------------------
-- Filas de la lista
-------------------------------------------------------------------------------
local function DressRow(btn)
    if btn._cenRow then return btn._cenRow end
    local r = {}
    r.bar = btn:CreateTexture(nil, "BACKGROUND")
    r.bar._cenOwn = true
    r.bar:SetTexture(W8)
    r.bar:SetPoint("TOPLEFT", -2, 0); r.bar:SetPoint("BOTTOMRIGHT", 2, 0)
    if r.bar.SetGradientAlpha then r.bar:SetGradientAlpha("HORIZONTAL", 0.32, 0.24, 0.10, 0.85, 0.08, 0.07, 0.06, 0.2)
    else r.bar:SetVertexColor(0.2, 0.15, 0.07, 0.6) end
    r.line = btn:CreateTexture(nil, "BORDER")
    r.line._cenOwn = true
    r.line:SetTexture(W8); r.line:SetVertexColor(0.85, 0.66, 0.30, 0.55); r.line:SetHeight(1)
    r.line:SetPoint("BOTTOMLEFT", -2, 0); r.line:SetPoint("BOTTOMRIGHT", 2, 0)
    btn._cenRow = r
    return r
end

local function PaintRows()
    local scroll = QuestLogScrollFrame
    for _, btn in ipairs(scroll and scroll.buttons or {}) do
        local r = DressRow(btn)
        if btn:IsShown() and btn.isHeader then
            r.bar:Show(); r.line:Show()
            local _, _, _, _, _, collapsed = GetQuestLogTitle(btn:GetID())
            local nt = btn:GetNormalTexture()
            if nt then
                Put(nt, collapsed and "campaign_headericon_closed" or "campaign_headericon_open")
                nt:SetWidth(16); nt:SetHeight(16)
            end
            local fs = btn:GetFontString() or btn.normalText
            if fs then fs:SetTextColor(1, 0.85, 0.40) end
        else
            r.bar:Hide(); r.line:Hide()
        end
    end
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
function Skin.QuestLog()
    local f = QuestLogFrame
    if not f or f._cenSkinned then return end
    f._cenSkinned = true

    -- fuera el arte de Blizzard (libro, pergamino de doble página, bordes del contador y de las barras)
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then Skin.Neuter(r) end
    end
    Skin.Sweep(f, QUEST_ART, true)
    if EmptyQuestLogFrame then Skin.Sweep(EmptyQuestLogFrame, { "ui%-questlog%-empty" }, false) end

    -- marco de metal con retrato
    local back = CreateFrame("Frame", nil, f)
    back._cenOwn = true
    back:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -12)
    back:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
    back:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    f._cenBack = back
    local rock = back:CreateTexture(nil, "BACKGROUND", nil, -8)
    rock:SetTexture(TEX .. "UI\\ui-background-rock")
    if rock.SetHorizTile then rock:SetHorizTile(true); rock:SetVertTile(true) end
    rock:SetPoint("TOPLEFT", 2, -21); rock:SetPoint("BOTTOMRIGHT", -2, 2)
    local bar = back:CreateTexture(nil, "BACKGROUND", nil, -7)
    bar:SetTexture(W8); bar:SetVertexColor(0.05, 0.045, 0.04, 1)
    bar:SetPoint("TOPLEFT", 2, -2); bar:SetPoint("TOPRIGHT", -2, -2); bar:SetHeight(20)
    local streaks = back:CreateTexture(nil, "BORDER")
    if Put(streaks, "_UI-Frame-TopTileStreaks") then
        if streaks.SetHorizTile then streaks:SetHorizTile(true) end
        streaks:SetPoint("TOPLEFT", 6, -21); streaks:SetPoint("TOPRIGHT", -2, -21); streaks:SetHeight(43)
    end
    Slices(back, "PortraitFrameTemplate")
    local portrait = back:CreateTexture(nil, "ARTWORK")
    portrait:SetTexture("Interface\\QuestFrame\\UI-QuestLog-BookIcon")
    portrait:SetWidth(56); portrait:SetHeight(56)
    portrait:SetPoint("TOPLEFT", back, "TOPLEFT", -6, 7)

    -- título en la barra
    if QuestLogTitleText then
        QuestLogTitleText:ClearAllPoints()
        QuestLogTitleText:SetPoint("TOP", back, "TOP", 0, -5)
        QuestLogTitleText:SetFontObject(GameFontNormal)
    end

    -- lista (izquierda) y página (derecha)
    local list = Pane(f, 14, -68, 320, 348, "questlog-main-background")
    list:SetFrameLevel(f:GetFrameLevel())
    local page = Pane(f, 344, -68, 330, 348, "questbg-parchment")
    page:SetFrameLevel(f:GetFrameLevel())
    -- la lista y el detalle van por encima de sus paneles
    if QuestLogScrollFrame then QuestLogScrollFrame:SetFrameLevel(list:GetFrameLevel() + 2) end
    if QuestLogDetailScrollFrame then QuestLogDetailScrollFrame:SetFrameLevel(page:GetFrameLevel() + 2) end

    -- contador de misiones: texto dorado sobre una placa oscura
    if QuestLogCount then
        local plate = QuestLogCount:CreateTexture(nil, "BACKGROUND")
        plate._cenOwn = true
        plate:SetTexture(W8); plate:SetVertexColor(0, 0, 0, 0.55); plate:SetAllPoints()
        if QuestLogQuestCount then QuestLogQuestCount:SetTextColor(1, 0.82, 0.25) end
    end

    -- cerrar, botones y barras de desplazamiento Forever
    Skin.Close(f, QuestLogFrameCloseButton, -6, -4)
    Skin.Controls(f)
    if QuestLogControlPanel then Skin.Controls(QuestLogControlPanel) end
    f:HookScript("OnShow", function()
        Skin.Sweep(f, QUEST_ART, true)
        if QuestLogControlPanel then Skin.Controls(QuestLogControlPanel) end
        PaintRows()
    end)
    if QuestLog_Update then hooksecurefunc("QuestLog_Update", PaintRows) end
    if QuestLogScrollFrame and QuestLogScrollFrame.update then hooksecurefunc(QuestLogScrollFrame, "update", PaintRows) end
    PaintRows()
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
    if enabled() then
        local ok, err = pcall(Skin.QuestLog)
        if not ok and addon.Print then addon:Print("Registro de misiones: " .. tostring(err)) end
    end
end)

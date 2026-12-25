--[[
    Centinela UI - Pieles Forever para ventanas de Blizzard que Forever no viste (3.3.5)
      * Menú del juego (Esc): cuadro Forever de diamantes, botones rojos y el escudo de Centinela arriba
      * Social (amigos, quién, hermandad, chat, banda): marco de metal, pestañas Forever, botones y barras
      * Logros (Blizzard_AchievementUI, se carga al abrirse): marco de metal, cajas Forever, pestañas y barras
    Solo se quita el arte (bordes, fondos, cabeceras); listas, textos y botones siguen siendo los de Blizzard.
    Se apagan poniendo cenSkins = false en el perfil de Forever.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI
local LOGO = "Interface\\AddOns\\Centinela\\Media\\logo_round"

local Skin = {}
addon.CenSkins = Skin

local function enabled()
    local p = addon.db and addon.db.profile
    return not (p and p.cenSkins == false)
end

-------------------------------------------------------------------------------
-- Herramientas
-------------------------------------------------------------------------------
-- Una textura escondida para siempre (Blizzard vuelve a mostrarla o le cambia el archivo al cambiar de pestaña)
local function Neuter(t)
    if not t or t._cenHidden then return end
    t._cenHidden = true
    t:Hide()
    t.Show = t.Hide
end
Skin.Neuter = Neuter

local function Matches(path, patterns)
    if type(path) ~= "string" then return false end
    path = path:lower()
    for _, p in ipairs(patterns) do if path:find(p) then return true end end
    return false
end

-- Esconde las texturas propias del marco (y, si se pide, de sus hijos) cuyo archivo coincide
local function Sweep(frame, patterns, deep)
    if not frame or not frame.GetRegions then return end
    for _, r in ipairs({ frame:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" and not r._cenOwn and Matches(r:GetTexture(), patterns) then Neuter(r) end
    end
    if deep then
        for _, c in ipairs({ frame:GetChildren() }) do if not c._cenOwn then Sweep(c, patterns, true) end end
    end
end
Skin.Sweep = Sweep

-- Fondo oscuro + marco de metal Forever detrás de la ventana
local function Backdrop(frame, l, t, r, b, kind)
    if frame._cenBack then return frame._cenBack end
    local back = CreateFrame("Frame", nil, frame)
    back._cenOwn = true
    back:SetPoint("TOPLEFT", frame, "TOPLEFT", l, t)
    back:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", r, b)
    back:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
    local bg = back:CreateTexture(nil, "BACKGROUND", nil, -7)
    bg._cenOwn = true
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetVertexColor(0.07, 0.07, 0.08, 0.96)
    bg:SetPoint("TOPLEFT", 4, -4); bg:SetPoint("BOTTOMRIGHT", -4, 4)
    back.border = FUI.ApplyNineSlice(back, kind or "metalframe", "BORDER")
    frame._cenBack = back
    return back
end
Skin.Backdrop = Backdrop

-- Pestaña de Blizzard con el arte de pestaña Forever (el texto y el clic siguen siendo de Blizzard)
local function Tab(btn)
    if not btn or btn._cenTab then return end
    for _, r in ipairs({ btn:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then Neuter(r) end
    end
    local art = FUI.CreateTab(btn)
    art._cenOwn = true
    art:EnableMouse(false)
    art:ClearAllPoints()
    art:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 2, -4)
    art:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, -4)
    if art.Text then art.Text:Hide() end
    art:SetFrameLevel(math.max(0, btn:GetFrameLevel() - 1))
    btn._cenTab = art
    local fs = btn:GetFontString()
    if fs then fs:SetDrawLayer("OVERLAY") end
    -- PanelTemplates deja deshabilitada la pestaña elegida
    local function sync()
        local on = btn:IsEnabled()          -- en 3.3.5 devuelve 1 o 0
        art:SetSelected(not (on == 1 or on == true))
    end
    btn:HookScript("OnShow", sync)
    hooksecurefunc(btn, "Disable", sync)
    hooksecurefunc(btn, "Enable", sync)
    sync()
end
Skin.Tab = Tab

local function IsPanelButton(b)
    if b._fuSkinned or b._cenOwn then return false end
    local nt = b.GetNormalTexture and b:GetNormalTexture()
    local path = nt and nt:GetTexture()
    if type(path) == "string" and path:lower():find("ui%-panel%-button") then return true end
    local name = b:GetName()
    local left = name and _G[name .. "Left"]
    return left and left.GetTexture and type(left:GetTexture()) == "string" and left:GetTexture():lower():find("ui%-panel%-button") ~= nil
end

-- Botones normales (UIPanelButtonTemplate) en rojo Forever y barras de desplazamiento Forever, en todo el árbol
local function Controls(frame, depth)
    depth = depth or 0
    if depth > 8 or not frame or not frame.GetChildren then return end
    for _, c in ipairs({ frame:GetChildren() }) do
        if not c._cenOwn then
            local kind = c.GetObjectType and c:GetObjectType()
            if kind == "Button" and IsPanelButton(c) then
                pcall(FUI.SkinButton, c)
            elseif kind == "ScrollFrame" then
                pcall(FUI.SkinScrollBar, c)
            elseif kind == "Slider" and c:GetName() and c:GetName():find("ScrollBar$") then
                pcall(FUI.SkinScrollBar, c)
            end
            Controls(c, depth + 1)
        end
    end
end
Skin.Controls = Controls

-- Botón de cerrar rojo de Forever en lugar del de Blizzard (al pulsarlo hace lo mismo que el de Blizzard)
local function Close(frame, blizz, x, y)
    if not blizz or blizz._cenClose then return end
    blizz._cenClose = true
    local back = frame._cenBack or frame
    local b = FUI.CreateCloseButton(back, { onClick = function() blizz:Click() end })
    b._cenOwn = true
    b:SetPoint("TOPRIGHT", back, "TOPRIGHT", x or -6, y or -5)
    b:SetFrameLevel(frame:GetFrameLevel() + 20)
    blizz:SetAlpha(0)
    blizz:EnableMouse(false)
end
Skin.Close = Close

-------------------------------------------------------------------------------
-- Menú del juego
-------------------------------------------------------------------------------
function Skin.GameMenu()
    local f = GameMenuFrame
    if not f or f._cenSkinned then return end
    f._cenSkinned = true
    if f.SetBackdrop then f:SetBackdrop(nil) end
    Neuter(GameMenuFrameHeader)
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "FontString" and r:GetText() == MAINMENU_BUTTON then r:Hide() end
    end
    local back = Backdrop(f, -4, 18, 4, -4, "diamond")
    local title = back:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    title:SetPoint("TOP", back, "TOP", 0, -12)
    title:SetText(MAINMENU_BUTTON)
    local logo = back:CreateTexture(nil, "OVERLAY")
    logo:SetTexture(LOGO); logo:SetWidth(58); logo:SetHeight(58)
    logo:SetPoint("BOTTOM", back, "TOP", 0, -14)
    local ring = back:CreateTexture(nil, "OVERLAY", nil, 1)
    ring:SetTexture("Interface\\AddOns\\Centinela_UI\\Media\\forever_ring")
    ring:SetPoint("TOPLEFT", logo, "TOPLEFT", -8, 8); ring:SetPoint("BOTTOMRIGHT", logo, "BOTTOMRIGHT", 8, -8)
    local function buttons()
        for _, c in ipairs({ f:GetChildren() }) do
            if c.GetObjectType and c:GetObjectType() == "Button" and not c._cenOwn and not c._fuSkinned then pcall(FUI.SkinButton, c) end
        end
    end
    -- (4.3.1) menú más ancho, y el botón de Forever es ahora «Modo edición Centinela»
    -- (clic: modo edición de toda la suite; clic derecho: opciones)
    local MENU_W, BTN_W = 236, 196
    local function wide()
        local b = _G.Centinela_UIGameMenuButton
        if b and not b._cenEdit then
            b._cenEdit = true
            b:SetText(GetLocale():sub(1, 2) == "es" and "Modo edición Centinela" or "Centinela edit mode")
            b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            b:SetScript("OnClick", function(_, btn)
                HideUIPanel(GameMenuFrame)
                if btn == "RightButton" then
                    if addon.ToggleOptionsUI then addon:ToggleOptionsUI() end
                elseif addon.CUI and addon.CUI.SetEditMode then
                    if InCombatLockdown() then return end
                    addon.CUI:SetEditMode(true)
                end
            end)
            b:HookScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(self:GetText() or "", 1, 0.82, 0)
                GameTooltip:AddLine("Clic: mover y ajustar los marcos de toda la interfaz.", 1, 1, 1, true)
                GameTooltip:AddLine("Clic derecho: opciones.", 0.7, 0.7, 0.7)
                GameTooltip:Show()
            end)
            b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        end
        f:SetWidth(MENU_W)
        for _, c in ipairs({ f:GetChildren() }) do
            if c.GetObjectType and c:GetObjectType() == "Button" and (c:GetWidth() or 0) > 100 then c:SetWidth(BTN_W) end
        end
    end
    buttons(); wide()
    -- el botón que añaden otros addons al abrirse
    f:HookScript("OnShow", function() buttons(); wide(); if addon.After then addon:After(0.05, function() buttons(); wide() end) end end)
end

-------------------------------------------------------------------------------
-- Social
-------------------------------------------------------------------------------
local SOCIAL_ART = { "interface\\friendsframe\\ui%-friendsframe", "interface\\friendsframe\\ui%-guildframe", "friendsframescrollicon",
                     "ui%-character%-scrollbar", "classtrainer%-filterborder", "interface\\raidframe\\ui%-raidframe",
                     "ui%-channelframe", "interface\\guildframe\\", "interface\\dialogframe\\ui%-dialogbox%-corner" }

function Skin.Social()
    local f = FriendsFrame
    if not f or f._cenSkinned then return end
    f._cenSkinned = true
    for _, n in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight" }) do Neuter(_G["FriendsFrame" .. n]) end
    Sweep(f, SOCIAL_ART, true)
    local back = Backdrop(f, 10, -12, -32, 76)
    for i = 1, 6 do Tab(_G["FriendsFrameTab" .. i]) end
    for i = 1, 4 do Tab(_G["FriendsTabHeaderTab" .. i]) end
    Close(f, FriendsFrameCloseButton)
    Controls(f)
    -- cada pestaña muestra sus marcos al abrirse: se repasa su arte y sus controles
    f:HookScript("OnShow", function() Sweep(f, SOCIAL_ART, true); Controls(f) end)
    if FriendsFrame_Update then hooksecurefunc("FriendsFrame_Update", function() Sweep(f, SOCIAL_ART, true); Controls(f) end) end
    -- la cabecera del retrato redondo de Blizzard ya no tiene sitio: el escudo de Centinela
    local logo = back:CreateTexture(nil, "OVERLAY")
    logo:SetTexture(LOGO); logo:SetWidth(30); logo:SetHeight(30)
    logo:SetPoint("TOPLEFT", back, "TOPLEFT", 8, -6)
    -- (4.1) más grande (cenSocialScale en el perfil, 1.2 por defecto)
    local p = addon.db and addon.db.profile
    f:SetScale((p and p.cenSocialScale) or 1.2)
    -- (4.1) el botón de Eternal Reapers de la pestaña Hermandad: pestaña propia encima de la ventana, con su escudo
    local function FitReapers()
        if not GuildFrame then return end
        for _, c in ipairs({ GuildFrame:GetChildren() }) do
            if c.GetObjectType and c:GetObjectType() == "Button" and c.GetText and c:GetText() == "Eternal Reapers" and not c._cenFit then
                c._cenFit = true
                if not c._fuSkinned then pcall(FUI.SkinButton, c) end
                c:SetWidth(150); c:SetHeight(24)
                c:ClearAllPoints(); c:SetPoint("BOTTOMRIGHT", back, "TOPRIGHT", -34, -4)
                c:SetFrameLevel(back:GetFrameLevel() + 25)
                local ic = c:CreateTexture(nil, "OVERLAY")
                ic:SetTexture("Interface\\AddOns\\EternalReapers\\Media\\art\\logo_icon")
                ic:SetWidth(18); ic:SetHeight(18); ic:SetPoint("LEFT", c, "LEFT", 8, 0)
                local fs = c:GetFontString()
                if fs then fs:ClearAllPoints(); fs:SetPoint("LEFT", ic, "RIGHT", 5, 0) end
            end
        end
    end
    FitReapers()
    if GuildFrame then GuildFrame:HookScript("OnShow", FitReapers) end
    f:HookScript("OnShow", FitReapers)
end

-------------------------------------------------------------------------------
-- Logros
-------------------------------------------------------------------------------
local ACH_ART = { "achievement%-woodborder", "achievement%-metalborder", "achievement%-header", "tutorialframebackground",
                  "achievement%-tsunami", "achievement%-categorybackground", "achievement%-parchment%-horizontal$" }

function Skin.Achievements()
    local f = AchievementFrame
    if not f or f._cenSkinned then return end
    f._cenSkinned = true
    Sweep(f, ACH_ART, true)
    local back = Backdrop(f, -8, 30, 8, -8)
    -- título y puntos en la barra de metal de arriba
    local title, points = AchievementFrameHeaderTitle, AchievementFrameHeaderPoints
    if title then title:ClearAllPoints(); title:SetPoint("TOP", back, "TOP", 0, -9); title:SetFontObject(GameFontHighlightLarge) end
    if points then
        points:ClearAllPoints(); points:SetPoint("TOPRIGHT", back, "TOPRIGHT", -44, -9)
        points:SetFontObject(GameFontNormalLarge); points:SetTextColor(1, 0.82, 0.25)
        local sh = back:CreateTexture(nil, "OVERLAY"); sh:SetTexture("Interface\\AchievementFrame\\UI-Achievement-Shields")
        sh:SetTexCoord(0, 0.5, 0, 0.45); sh:SetWidth(22); sh:SetHeight(20); sh:SetPoint("RIGHT", points, "LEFT", -4, -1)
    end
    if AchievementFrameHeaderShield then Neuter(AchievementFrameHeaderShield) end
    Skin.AchievementHeader(back)
    -- cajas Forever alrededor de la lista de categorías y del contenido
    for _, name in ipairs({ "AchievementFrameCategories", "AchievementFrameAchievements", "AchievementFrameStats",
                            "AchievementFrameSummary", "AchievementFrameComparison" }) do
        local box = _G[name]
        if box and not box._cenBox then box._cenBox = FUI.AttachBoxBorder(box, { 0.035, 0.032, 0.03, 0.92 }); box._cenBox._cenOwn = true end
    end
    for i = 1, 4 do Tab(_G["AchievementFrameTab" .. i]) end
    Close(f, AchievementFrameCloseButton, -6, -6)
    Controls(f)
    if AchievementFrameFilterDropDown then AchievementFrameFilterDropDown:SetFrameLevel(f:GetFrameLevel() + 6) end
    f:HookScript("OnShow", function() Sweep(f, ACH_ART, true); Controls(f); Skin.AchievementHeader(back) end)
    Skin.AchievementRows()
end

-------------------------------------------------------------------------------
-- (4.1) Logros con más diseño: tarjetas oscuras con filo de oro (completados) o de acero (pendientes),
-- franja de luz tras el título, el icono del logro como marca de agua, categorías con barra de acento,
-- barras de progreso doradas y el progreso total con un trofeo en la cabecera.
-------------------------------------------------------------------------------
local W8 = "Interface\\Buttons\\WHITE8X8"
local GOLD, STEEL = { 1, 0.78, 0.25 }, { 0.42, 0.44, 0.50 }
local ROW_HIDE = { "Background", "Glow", "TitleBackground", "RewardBackground", "BottomLeftTsunami", "BottomRightTsunami",
                   "TopLeftTsunami", "TopRightTsunami", "BottomTsunami1", "TopTsunami1" }

local function Grad(t, orient, r1, g1, b1, a1, r2, g2, b2, a2)
    t:SetTexture(W8)
    if t.SetGradientAlpha then t:SetGradientAlpha(orient, r1, g1, b1, a1, r2, g2, b2, a2)
    else t:SetVertexColor(r1, g1, b1, (a1 + a2) / 2) end
end

-- Cabecera: trofeo, «N / M logros» y barra dorada a la izquierda de la barra de metal
function Skin.AchievementHeader(back)
    if not back._cenProg then
        local p = CreateFrame("Frame", nil, back)
        p._cenOwn = true
        p:SetWidth(190); p:SetHeight(24); p:SetPoint("TOPLEFT", back, "TOPLEFT", 14, -6)
        p.icon = p:CreateTexture(nil, "OVERLAY"); p.icon:SetTexture("Interface\\Icons\\Achievement_General")
        p.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); p.icon:SetWidth(20); p.icon:SetHeight(20); p.icon:SetPoint("LEFT", 0, 0)
        p.text = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); p.text:SetPoint("TOPLEFT", p.icon, "TOPRIGHT", 6, 1)
        p.bg = p:CreateTexture(nil, "ARTWORK"); p.bg:SetTexture(W8); p.bg:SetVertexColor(0, 0, 0, 0.7)
        p.bg:SetPoint("BOTTOMLEFT", p.icon, "BOTTOMRIGHT", 6, 0); p.bg:SetWidth(150); p.bg:SetHeight(5)
        p.bar = p:CreateTexture(nil, "OVERLAY"); Grad(p.bar, "HORIZONTAL", 0.75, 0.50, 0.12, 1, 1, 0.86, 0.40, 1)
        p.bar:SetPoint("TOPLEFT", p.bg, "TOPLEFT", 1, -1); p.bar:SetHeight(3)
        back._cenProg = p
    end
    local p = back._cenProg
    local total, done = GetNumCompletedAchievements()
    total, done = total or 0, done or 0
    p.text:SetText(string.format("|cffffd100%d|r / %d logros", done, total))
    p.bar:SetWidth(math.max(1, 148 * (total > 0 and done / total or 0)))
end

-- Una tarjeta por botón de logro (o de resumen)
local function Card(btn)
    if btn._cenCard then return btn._cenCard end
    local name = btn:GetName()
    for _, k in ipairs(ROW_HIDE) do local t = name and _G[name .. k]; if t then Neuter(t) end end
    if btn.SetBackdrop then btn:SetBackdrop(nil) end
    local c = {}
    c.bg = btn:CreateTexture(nil, "BACKGROUND", nil, -6); c.bg:SetPoint("TOPLEFT", 2, -2); c.bg:SetPoint("BOTTOMRIGHT", -2, 2)
    c.water = btn:CreateTexture(nil, "BACKGROUND", nil, -5); c.water:SetWidth(84); c.water:SetHeight(84)
    c.water:SetPoint("RIGHT", btn, "RIGHT", -70, 0); c.water:SetTexCoord(0.1, 0.9, 0.1, 0.9)
    c.band = btn:CreateTexture(nil, "BACKGROUND", nil, -4); c.band:SetPoint("TOPLEFT", 2, -2); c.band:SetPoint("TOPRIGHT", -2, -2); c.band:SetHeight(22)
    c.edge = btn:CreateTexture(nil, "BORDER"); c.edge:SetTexture(W8); c.edge:SetWidth(3)
    c.edge:SetPoint("TOPLEFT", 2, -2); c.edge:SetPoint("BOTTOMLEFT", 2, 2)
    c.top = btn:CreateTexture(nil, "BORDER"); c.top:SetTexture(W8); c.top:SetHeight(1)
    c.top:SetPoint("TOPLEFT", 2, -2); c.top:SetPoint("TOPRIGHT", -2, -2)
    c.bot = btn:CreateTexture(nil, "BORDER"); c.bot:SetTexture(W8); c.bot:SetHeight(1)
    c.bot:SetPoint("BOTTOMLEFT", 2, 2); c.bot:SetPoint("BOTTOMRIGHT", -2, 2)
    c.right = btn:CreateTexture(nil, "BORDER"); c.right:SetTexture(W8); c.right:SetWidth(1)
    c.right:SetPoint("TOPRIGHT", -2, -2); c.right:SetPoint("BOTTOMRIGHT", -2, 2)
    btn._cenCard = c
    return c
end

local function Paint(btn, done)
    local c = Card(btn)
    local ic = btn.icon and btn.icon.texture and btn.icon.texture:GetTexture()
    c.water:SetTexture(ic); c.water:SetDesaturated(not done)
    if done then
        Grad(c.bg, "VERTICAL", 0.07, 0.055, 0.03, 0.96, 0.15, 0.11, 0.05, 0.96)
        Grad(c.band, "HORIZONTAL", 1, 0.78, 0.25, 0.22, 1, 0.78, 0.25, 0)
        c.water:SetAlpha(0.16)
        c.edge:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 1)
        for _, t in ipairs({ c.top, c.bot, c.right }) do t:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 0.45) end
        if btn.label then btn.label:SetVertexColor(1, 0.93, 0.75) end
        if btn.description then btn.description:SetTextColor(0.86, 0.80, 0.66, 1); btn.description:SetShadowOffset(1, -1) end
    else
        Grad(c.bg, "VERTICAL", 0.04, 0.04, 0.045, 0.94, 0.08, 0.08, 0.09, 0.94)
        Grad(c.band, "HORIZONTAL", 0.6, 0.62, 0.7, 0.10, 0.6, 0.62, 0.7, 0)
        c.water:SetAlpha(0.07)
        c.edge:SetVertexColor(STEEL[1], STEEL[2], STEEL[3], 1)
        for _, t in ipairs({ c.top, c.bot, c.right }) do t:SetVertexColor(STEEL[1], STEEL[2], STEEL[3], 0.35) end
        if btn.label then btn.label:SetVertexColor(0.70, 0.71, 0.75) end
        if btn.description then btn.description:SetTextColor(0.78, 0.78, 0.80, 1) end
    end
    if btn.highlight then btn.highlight:SetAlpha(0.6) end
end

-- Categorías: fila oscura con barra de acento; la elegida en oro
local function PaintCategory(btn)
    if not btn._cenCat then
        if btn.background then Neuter(btn.background) end
        local c = {}
        c.bg = btn:CreateTexture(nil, "BACKGROUND", nil, -6); c.bg:SetPoint("TOPLEFT", 0, -1); c.bg:SetPoint("BOTTOMRIGHT", 0, 1)
        c.bar = btn:CreateTexture(nil, "BORDER"); c.bar:SetTexture(W8); c.bar:SetWidth(3)
        c.bar:SetPoint("TOPLEFT", 0, -1); c.bar:SetPoint("BOTTOMLEFT", 0, 1)
        local hl = btn:GetHighlightTexture()
        if hl then hl:SetTexture(W8); hl:SetVertexColor(1, 0.82, 0.3, 0.10); hl:SetBlendMode("ADD") end
        btn._cenCat = c
    end
    local c, sub = btn._cenCat, type(btn.parentID) == "number"
    if btn.isSelected then
        Grad(c.bg, "HORIZONTAL", 0.55, 0.40, 0.10, 0.55, 0.20, 0.14, 0.04, 0.25)
        c.bar:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 1)
        btn.label:SetTextColor(1, 1, 1)
    else
        Grad(c.bg, "HORIZONTAL", 0.10, 0.09, 0.08, sub and 0.55 or 0.85, 0.05, 0.05, 0.05, sub and 0.3 or 0.5)
        c.bar:SetVertexColor(sub and 0.35 or 0.60, sub and 0.30 or 0.46, sub and 0.20 or 0.20, 1)
        btn.label:SetTextColor(sub and 0.85 or 1, sub and 0.85 or 0.82, sub and 0.85 or 0.25)
    end
end

-- Barras de progreso: fondo negro, relleno dorado con brillo y el filo de las opciones
local function PaintBars(root, depth)
    depth = depth or 0
    if depth > 6 or not root or not root.GetChildren then return end
    for _, ch in ipairs({ root:GetChildren() }) do
        if ch.GetObjectType and ch:GetObjectType() == "StatusBar" and not ch._cenBar then
            ch._cenBar = true
            ch:SetStatusBarTexture(W8)
            ch:SetStatusBarColor(0.86, 0.62, 0.18)
            Sweep(ch, { "progressbar%-border", "statusbar%-highlight", "achievement%-header" }, false)
            local bg = ch:CreateTexture(nil, "BACKGROUND", nil, -7); bg:SetTexture(W8); bg:SetVertexColor(0, 0, 0, 0.75); bg:SetAllPoints()
            local shine = ch:CreateTexture(nil, "OVERLAY"); Grad(shine, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.18)
            shine:SetPoint("TOPLEFT"); shine:SetPoint("TOPRIGHT"); shine:SetHeight(math.max(2, (ch:GetHeight() or 10) / 2))
        end
        PaintBars(ch, depth + 1)
    end
end

function Skin.AchievementRows()
    if Skin._achHooked then return end
    Skin._achHooked = true
    if AchievementButton_DisplayAchievement then
        hooksecurefunc("AchievementButton_DisplayAchievement", function(btn) if btn then Paint(btn, btn.saturated and true or false) end end)
    end
    if AchievementFrameCategories_DisplayButton then
        hooksecurefunc("AchievementFrameCategories_DisplayButton", function(btn) if btn and btn.label then PaintCategory(btn) end end)
    end
    if AchievementFrameCategories_Update then
        hooksecurefunc("AchievementFrameCategories_Update", function()
            local c = AchievementFrameCategoriesContainer
            for _, btn in ipairs(c and c.buttons or {}) do if btn.label and btn:IsShown() then PaintCategory(btn) end end
        end)
    end
    if AchievementFrameSummary_UpdateAchievements then
        hooksecurefunc("AchievementFrameSummary_UpdateAchievements", function()
            for i = 1, 4 do
                local b = _G["AchievementFrameSummaryAchievement" .. i]
                if b and b:IsShown() then Paint(b, true) end
            end
            PaintBars(AchievementFrame)
        end)
    end
    PaintBars(AchievementFrame)
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, event, name)
    if not enabled() then return end
    if event == "PLAYER_LOGIN" then
        pcall(Skin.GameMenu)
        pcall(Skin.Social)
        if IsAddOnLoaded("Blizzard_AchievementUI") then pcall(Skin.Achievements) end
    elseif name == "Blizzard_AchievementUI" then
        pcall(Skin.Achievements)
    end
end)

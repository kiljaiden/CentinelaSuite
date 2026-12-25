--[[
    Centinela UI - Menú de jugador (clic derecho sobre un objetivo, un compañero, un nombre del chat...)
      * UN solo menú con el diseño DragonflightUI: cabecera con clase, nivel, hermandad y GearScore si lo conoces,
        las 8 marcas a un clic y las opciones ordenadas por secciones (Interactuar, Social, Grupo, Otros).
      * Opciones nuevas: escribir carta, invitar a la hermandad, añadir amigo, quién es, copiar nombre, ignorar.
    Cómo está hecho: los botones de Blizzard son los de siempre, solo se recolocan. Las filas nuevas son marcos propios
    en los huecos. NO se añaden opciones a UnitPopupMenus ni con UIDropDownMenu_AddButton: eso ensucia el menú y el
    juego bloquearía «Establecer foco». Blizzard vuelve a colocar sus botones cada vez que abre cualquier otro menú.
    Se apaga con cenUnitMenu = false en el perfil.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C then return end
local FUI = addon.ForeverUI
if not FUI or not FUI.SkinMenuBackground then return end

C:AddLocale("esES", {
    UM_COPY = "Copiar nombre", UM_COPY_TEXT = "Pulsa Ctrl+C para copiar el nombre:", UM_WHO = "Quién es",
    UM_FRIEND = "Añadir amigo", UM_GUILD = "Invitar a la hermandad", UM_MAIL = "Escribirle una carta",
    UM_IGNORE = "Ignorar", UM_NOMARK = "Quitar la marca", UM_S_ACT = "Interactuar", UM_S_SOCIAL = "Social",
    UM_S_GROUP = "Grupo", UM_S_OTHER = "Otros", UM_LEVEL = "Nivel %s",
})
C:AddLocale("enUS", {
    UM_COPY = "Copy name", UM_COPY_TEXT = "Press Ctrl+C to copy the name:", UM_WHO = "Who is it",
    UM_FRIEND = "Add friend", UM_GUILD = "Invite to guild", UM_MAIL = "Write a letter",
    UM_IGNORE = "Ignore", UM_NOMARK = "Clear mark", UM_S_ACT = "Interact", UM_S_SOCIAL = "Social",
    UM_S_GROUP = "Group", UM_S_OTHER = "Other", UM_LEVEL = "Level %s",
})
local L = C.L
local ICON = "Interface\\Icons\\"
local X, PAD, ROW = 14, 22, 18      -- margen, sitio del icono y alto de cada opción
local MIN_W = 196

local function profile() return addon.db and addon.db.profile end
local function enabled() local p = profile(); return not (p and p.cenUnitMenu == false) end

local ICONS = {
    SET_FOCUS = "Ability_Hunter_MasterMarksman", CLEAR_FOCUS = "Ability_Hunter_MasterMarksman",
    LOCK_FOCUS_FRAME = "INV_Misc_Key_10", UNLOCK_FOCUS_FRAME = "INV_Misc_Key_10",
    WHISPER = "INV_Letter_15", INSPECT = "INV_Misc_Spyglass_02", INVITE = "Spell_ChargePositive",
    ACHIEVEMENTS = "Achievement_General", TRADE = "INV_Misc_Coin_01", FOLLOW = "Ability_Rogue_Sprint",
    DUEL = "Ability_DualWield", RAID_TARGET_ICON = "Ability_Hunter_SniperShot",
    LEAVE = "Spell_ChargeNegative", UNINVITE = "Spell_ChargeNegative", RAID_REMOVE = "Spell_ChargeNegative",
    VOTE_TO_KICK = "Spell_ChargeNegative", REMOVE_FRIEND = "Spell_ChargeNegative", PROMOTE = "INV_Crown_01",
    RAID_LEADER = "INV_Crown_01", RAID_PROMOTE = "INV_Crown_01", PROMOTE_GUIDE = "INV_Crown_01",
    RAID_DEMOTE = "Spell_ChargeNegative",
    RAID_MAINTANK = "Ability_Defend", RAID_MAINASSIST = "Ability_Warrior_OffensiveStance",
    LOOT_METHOD = "INV_Misc_Bag_10", LOOT_PROMOTE = "INV_Misc_Bag_10", LOOT_THRESHOLD = "INV_Misc_Gem_Variety_01",
    OPT_OUT_LOOT_TITLE = "INV_Misc_Bag_10",
    DUNGEON_DIFFICULTY = "INV_Misc_Key_10", RAID_DIFFICULTY = "Achievement_Boss_LichKing",
    RESET_INSTANCES = "Spell_Nature_TimeStop", PVP_FLAG = "INV_BannerPVP_01", TARGET = "Ability_Hunter_SniperShot",
    SET_NOTE = "INV_Misc_Note_01", IGNORE = "Spell_Shadow_SoulLeech_3",
}

-- Secciones en orden; lo que no esté aquí va a «Otros». «+» = fila propia
local SECTIONS = {
    { "UM_S_ACT", { "WHISPER", "INVITE", "TARGET", "INSPECT", "ACHIEVEMENTS", "TRADE", "+MAIL", "FOLLOW", "DUEL" } },
    { "UM_S_SOCIAL", { "+FRIEND", "REMOVE_FRIEND", "SET_NOTE", "+GUILD", "+WHO", "+COPY", "IGNORE", "+IGNORE", "REPORT_SPAM" } },
    { "UM_S_GROUP", { "PROMOTE", "PROMOTE_GUIDE", "RAID_LEADER", "RAID_PROMOTE", "RAID_DEMOTE", "RAID_MAINTANK", "RAID_MAINASSIST",
                      "LOOT_METHOD", "LOOT_THRESHOLD", "LOOT_PROMOTE", "OPT_OUT_LOOT_TITLE", "DUNGEON_DIFFICULTY", "RAID_DIFFICULTY",
                      "RESET_INSTANCES", "VOTE_TO_KICK", "UNINVITE", "RAID_REMOVE", "LEAVE" } },
}

-- Menús de los que se sabe que hablan de un jugador
local PLAYER_MENU = { PLAYER = true, PARTY = true, RAID_PLAYER = true, RAID = true, FRIEND = true, CHAT_ROSTER = true,
                      TEAM = true, FOCUS = true, TARGET = true }

local ctx                           -- de quién habla el menú que se está abriendo
local ui                            -- las piezas propias

-------------------------------------------------------------------------------
-- Opciones propias
-------------------------------------------------------------------------------
StaticPopupDialogs.CENTINELA_COPY_NAME = {
    text = "%s", button1 = OKAY, hasEditBox = 1, maxLetters = 60, timeout = 0, whileDead = 1, hideOnEscape = 1,
    OnShow = function(self, name)
        local eb = self.editBox or _G[self:GetName() .. "EditBox"]
        eb:SetText(name or self.data or "")
        eb:HighlightText()
        eb:SetFocus()
    end,
    EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
}

local function IsFriend(name)
    for i = 1, GetNumFriends() do if GetFriendInfo(i) == name then return true end end
end

local OWN = {
    MAIL = { text = "UM_MAIL", icon = "INV_Letter_15",
        show = function() return MailFrame and MailFrame:IsShown() end,
        run = function(c) MailFrameTab_OnClick(nil, 2); SendMailNameEditBox:SetText(c.name) end },
    GUILD = { text = "UM_GUILD", icon = "INV_Shirt_GuildTabard_01",
        show = function(c) return IsInGuild() and CanGuildInvite() and not (c.unit and GetGuildInfo(c.unit)) end,
        run = function(c) GuildInvite(c.full) end },
    FRIEND = { text = "UM_FRIEND", icon = "INV_ValentinesCard01",
        show = function(c) return not IsFriend(c.name) end,
        run = function(c) AddFriend(c.full) end },
    WHO = { text = "UM_WHO", icon = "INV_Misc_GroupNeedMore",
        show = function(c) return not c.grouped end,
        run = function(c) SendWho('n-"' .. c.name .. '"') end },
    COPY = { text = "UM_COPY", icon = "INV_Misc_Note_01",
        run = function(c) StaticPopup_Show("CENTINELA_COPY_NAME", L.UM_COPY_TEXT, nil, c.full) end },
    IGNORE = { text = "UM_IGNORE", icon = "Spell_Shadow_SoulLeech_3",
        show = function(c) return c.which == "PLAYER" and not c.grouped end,
        run = function(c) AddIgnore(c.full) end },
}

-------------------------------------------------------------------------------
-- Piezas
-------------------------------------------------------------------------------
-- El menú se cierra solo a los 2 s de salir el ratón: estar sobre una pieza propia cuenta como estar dentro
local function Hold() UIDropDownMenu_StopCounting(DropDownList1); if DropDownList2 then DropDownList2:Hide() end end
local function Release() UIDropDownMenu_StartCounting(DropDownList1) end

local function Background(list)
    local bg = CreateFrame("Frame", nil, list)
    bg:SetPoint("TOPLEFT", 4, -4); bg:SetPoint("BOTTOMRIGHT", -4, 4)
    FUI.SkinMenuBackground(bg, "bg")
    bg:EnableMouse(false)
    bg:Hide()
    return bg
end

-- El fondo del menú es el nuestro o el de Blizzard, nunca los dos
local function Dress(level, on)
    local name = "DropDownList" .. level
    ui["bg" .. level]:SetFrameLevel(_G[name]:GetFrameLevel())
    if on then ui["bg" .. level]:Show() else ui["bg" .. level]:Hide() end
    for _, n in ipairs({ "Backdrop", "MenuBackdrop" }) do
        local f = _G[name .. n]
        if f then f:SetAlpha(on and 0 or 1) end
    end
end

local function Highlight(b)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight"); hl:SetBlendMode("ADD"); hl:SetAllPoints()
end

local function Build()
    ui = { icons = {}, marks = {}, own = {}, titles = {} }
    ui.bg1, ui.bg2 = Background(DropDownList1), Background(DropDownList2)

    local head = CreateFrame("Frame", nil, DropDownList1)
    head:SetHeight(32)
    head:SetPoint("TOPLEFT", X, -14); head:SetPoint("RIGHT", -X, 0)
    head.icon = head:CreateTexture(nil, "ARTWORK")
    head.icon:SetWidth(30); head.icon:SetHeight(30); head.icon:SetPoint("LEFT")
    head.name = head:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    head.name:SetJustifyH("LEFT")
    head.line = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    head.line:SetPoint("TOPLEFT", head.name, "BOTTOMLEFT", 0, -3)
    ui.head = head

    for i = 1, 9 do
        local b = CreateFrame("Button", nil, DropDownList1)
        b:SetWidth(18); b:SetHeight(18)
        local tex = b:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints()
        tex:SetTexture(i <= 8 and ("Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. i) or "Interface\\Buttons\\UI-GroupLoot-Pass-Up")
        b.on = b:CreateTexture(nil, "BACKGROUND")
        b.on:SetTexture("Interface\\Buttons\\WHITE8X8"); b.on:SetVertexColor(1, 0.82, 0.3, 0.45)
        b.on:SetPoint("TOPLEFT", -1, 1); b.on:SetPoint("BOTTOMRIGHT", 1, -1)
        Highlight(b)
        b:SetScript("OnClick", function()
            local unit = ui.ctx and ui.ctx.unit
            if unit and UnitExists(unit) then SetRaidTarget(unit, i <= 8 and i or 0) end
            DropDownList1:Hide()
        end)
        b:SetScript("OnEnter", function(self)
            Hold()
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(i <= 8 and _G["RAID_TARGET_" .. i] or L.UM_NOMARK)
        end)
        b:SetScript("OnLeave", function() Release(); GameTooltip:Hide() end)
        ui.marks[i] = b
    end

    for key, act in pairs(OWN) do
        local b = CreateFrame("Button", nil, DropDownList1)
        b:SetHeight(16)
        local icon = b:CreateTexture(nil, "ARTWORK")
        icon:SetWidth(16); icon:SetHeight(16); icon:SetPoint("LEFT")
        icon:SetTexture(ICON .. act.icon); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.text = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        b.text:SetPoint("LEFT", PAD, 0); b.text:SetText(L[act.text])
        Highlight(b)
        b:SetScript("OnEnter", Hold); b:SetScript("OnLeave", Release)
        b:SetScript("OnClick", function()
            local c = ui.ctx
            DropDownList1:Hide()
            PlaySound("UChatScrollButton")
            if c then act.run(c) end
        end)
        ui.own[key] = b
    end

    for i = 1, 4 do
        local t = CreateFrame("Frame", nil, DropDownList1)
        t:SetHeight(16)
        t.text = t:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        t.text:SetPoint("BOTTOMLEFT", 0, 2)
        local line = t:CreateTexture(nil, "ARTWORK")
        line:SetTexture("Interface\\Buttons\\WHITE8X8"); line:SetVertexColor(1, 0.82, 0.3, 0.22); line:SetHeight(1)
        line:SetPoint("LEFT", t.text, "RIGHT", 6, 0); line:SetPoint("RIGHT")
        ui.titles[i] = t
    end
end

local function HideOwn()
    ui.ctx = nil
    ui.head:Hide()
    for _, set in ipairs({ ui.marks, ui.own, ui.titles, ui.icons }) do for _, x in pairs(set) do x:Hide() end end
end

-------------------------------------------------------------------------------
-- Colocar
-------------------------------------------------------------------------------
local function CanMark(c)
    if not c.unit or not UnitExists(c.unit) then return false end
    if GetNumRaidMembers() > 0 then return IsRaidLeader() or IsRaidOfficer() end
    return GetNumPartyMembers() > 0
end

local function PaintHead(c)
    local head, col = ui.head, RAID_CLASS_COLORS[c.class or ""]
    local coords = c.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[c.class]
    head.name:ClearAllPoints()
    if coords then
        head.icon:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
        head.icon:SetTexCoord(unpack(coords)); head.icon:Show()
        head.name:SetPoint("TOPLEFT", 36, -2)
    else
        head.icon:Hide()
        head.name:SetPoint("TOPLEFT", 0, -2)
    end
    head.name:SetText(c.name)
    if col then head.name:SetTextColor(col.r, col.g, col.b) else head.name:SetTextColor(1, 0.82, 0) end
    local out = {}
    if c.level then out[1] = L.UM_LEVEL:format(c.level > 0 and c.level or "??") end
    local card = c.isPlayer and addon.InspectCard and addon:InspectCard(c.name)
    if card and card.gs then out[#out + 1] = "|cffffd100GS " .. card.gs .. "|r" end
    local guild = c.unit and c.isPlayer and GetGuildInfo(c.unit)
    if guild then out[#out + 1] = "|cff40c040" .. guild .. "|r" end
    head.line:SetText(table.concat(out, "  "))
    head:Show()
    return math.max(head.name:GetStringWidth(), head.line:GetStringWidth()) + (coords and 36 or 0)
end

local function Layout(c)
    local list = DropDownList1
    ui.ctx = c
    local width = math.max(MIN_W, PaintHead(c))
    local y = -52

    -- Marcas: con la fila de iconos sobra la opción de Blizzard
    local mark = CanMark(c)
    if mark then
        local now = GetRaidTargetIndex(c.unit)
        for i, b in ipairs(ui.marks) do
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", X + (i - 1) * 21.5, y)
            if now == i then b.on:Show() else b.on:Hide() end
            b:Show()
        end
        y = y - 24
    end

    -- Los botones de Blizzard, por su valor. El título y «Cancelar» sobran en un menú con cabecera
    local have, order = {}, {}
    for i = 1, list.numButtons or 0 do
        local b = _G["DropDownList1Button" .. i]
        local v = b.value
        if v == "CANCEL" or (i == 1 and not (UnitPopupButtons[v or ""])) or (mark and v == "RAID_TARGET_ICON") then
            b:Hide()
        elseif v then
            have[v] = { button = b, index = i }
            order[#order + 1] = v
        end
    end

    local n = 0
    local function Place(title, keys)
        local opened
        for _, key in ipairs(keys) do
            local own = key:match("^%+(.+)")
            local b, text
            if own then
                local act = OWN[own]
                if c.player and not (own == "IGNORE" and have.IGNORE) and (not act.show or act.show(c)) then
                    b = ui.own[own]
                    text = b.text
                end
            elseif have[key] then
                b = have[key].button
                local i = have[key].index
                have[key] = nil
                text = _G["DropDownList1Button" .. i .. "NormalText"]
                local icon = ui.icons[i]
                if not icon then
                    icon = b:CreateTexture(nil, "ARTWORK")
                    icon:SetWidth(16); icon:SetHeight(16); icon:SetPoint("LEFT")
                    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    ui.icons[i] = icon
                end
                if ICONS[key] then icon:SetTexture(ICON .. ICONS[key]); icon:Show() end
                text:ClearAllPoints()
                text:SetPoint("LEFT", b, "LEFT", PAD, 0)
            end
            if b then
                if not opened then
                    opened = true
                    n = n + 1
                    local t = ui.titles[n]
                    t.text:SetText(title)
                    t:ClearAllPoints()
                    t:SetPoint("TOPLEFT", X, y); t:SetPoint("RIGHT", -X, 0)
                    t:Show()
                    y = y - 18
                end
                -- un solo punto y el mismo que usa Blizzard: al abrir otro menú lo vuelve a poner él
                b:SetPoint("TOPLEFT", list, "TOPLEFT", X, y)
                b:Show()
                width = math.max(width, text:GetStringWidth() + PAD + 16)
                y = y - ROW
            end
        end
        if opened then y = y - 4 end
    end
    for _, s in ipairs(SECTIONS) do Place(L[s[1]], s[2]) end
    local rest = {}
    for _, v in ipairs(order) do if have[v] then rest[#rest + 1] = v end end
    Place(L.UM_S_OTHER, rest)

    for i = 1, list.numButtons or 0 do _G["DropDownList1Button" .. i]:SetWidth(width) end
    for _, b in pairs(ui.own) do b:SetWidth(width) end
    list:SetWidth(width + X * 2)
    list:SetHeight(-y + 10)
    -- por encima del fondo, al mismo nivel que los botones de Blizzard
    local level = DropDownList1Button1:GetFrameLevel()
    ui.head:SetFrameLevel(level)
    for _, set in ipairs({ ui.marks, ui.own, ui.titles }) do for _, x in pairs(set) do x:SetFrameLevel(level) end end
end

local function OnMenuShow()
    if not ui then Build() end
    HideOwn()
    local c = ctx
    ctx = nil
    if not c or c.time ~= GetTime() or UIDROPDOWNMENU_OPEN_MENU ~= c.menu then
        ui.open = nil
        Dress(1, false)
        return
    end
    ui.open = c.menu
    Dress(1, true)
    Layout(c)
end

local function Setup()
    hooksecurefunc("UnitPopup_ShowMenu", function(menu, which, unit)
        if UIDROPDOWNMENU_MENU_LEVEL ~= 1 then return end
        ctx = nil
        if type(which) ~= "string" or which:find("^BN_") or not menu.name then return end
        local c = { menu = menu, which = which, unit = unit, time = GetTime(), name = menu.name, full = menu.name }
        if menu.server and menu.server ~= "" then c.full = menu.name .. "-" .. menu.server end
        if unit then
            c.isPlayer = UnitIsPlayer(unit)
            c.level = UnitLevel(unit)
            if c.isPlayer then c.class = select(2, UnitClass(unit)) end
            c.self = UnitIsUnit(unit, "player")
            c.grouped = UnitInParty(unit) or UnitInRaid(unit)
        else
            c.isPlayer = true
            c.self = c.name == UnitName("player")
            local card = addon.InspectCard and addon:InspectCard(c.name)
            if card then c.class, c.level = card.class, card.level end
        end
        c.player = c.isPlayer and not c.self and PLAYER_MENU[which] or false
        ctx = c
    end)
    DropDownList1:HookScript("OnShow", OnMenuShow)
    DropDownList2:HookScript("OnShow", function()
        if not ui then return end
        Dress(2, ui.open ~= nil and UIDROPDOWNMENU_OPEN_MENU == ui.open)
    end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function() if enabled() then Setup() end end)

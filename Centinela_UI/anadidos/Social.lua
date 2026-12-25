--[[
    Centinela UI - Social (3.3.5): ventana nueva con el diseño Forever
      * Cabecera: tu nombre, hermandad y contadores (amigos conectados, hermandad conectada, grupo)
      * Pestañas: Amigos · Hermandad · Quién · Grupo
      * Filas en tarjeta: icono y color de clase, nivel, zona, estado (conectado, ausente, ocupado),
        nota; al pasar el ratón, botones de Susurrar e Invitar; clic derecho, el menú de Blizzard
      * Hermandad: mensaje del día, rangos, última conexión, invitar y el botón de Eternal Reapers
      * Quién: buscador con los resultados en la misma ventana
      * Grupo: miembros por grupo, comprobación de listos, convertir en banda y salir
    La tecla O abre esta ventana (los canales de chat siguen en la de Blizzard). «Ventana clásica» abre
    la de Blizzard. Se apaga con cenSocial = false en el perfil de Forever.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI

local isES = GetLocale() == "esES" or GetLocale() == "esMX"
local T = isES and {
    TITLE = "Social", FRIENDS = "Amigos", GUILD = "Hermandad", WHO = "Quién", GROUP = "Grupo",
    ONLINE = "%d/%d conectados", NOGUILD = "Sin hermandad", ADD = "Añadir amigo", ONLYON = "Solo conectados",
    SEARCH = "Buscar", WHISPER = "Susurrar", INVITE = "Invitar", CLASSIC = "Ventana clásica", GINVITE = "Invitar a la hermandad",
    OFFLINE = "Mostrar desconectados", MOTD = "Mensaje del día", NOFRIENDS = "Aún no tienes amigos en la lista.",
    NOWHO = "Escribe un nombre, zona, clase o nivel y pulsa Intro.", WHOHINT = "Ej.: Dalaran, 80, Paladín, \"Nombre\"",
    NOGROUP = "No estás en un grupo.", READY = "¿Todos listos?", RAID = "Convertir en banda", LEAVE = "Salir del grupo",
    AFK = "Ausente", DND = "Ocupado", LAST = "hace %s", GROUPN = "Grupo %d", PARTY = "Grupo", RESULTS = "%d resultados",
    NOTE = "Nota: ", HINT = "Clic derecho: más opciones",
    GINFO = "Información", GCONTROL = "Control de hermandad", GMOTD = "Mensaje del día", SAVE = "Guardar",
    SAVED = "Bandas guardadas (ID)", NOSAVED = "No tienes bandas ni mazmorras guardadas.", RESET = "se reinicia en %s",
    EXTENDED = "ampliada", PROMOTE = "Promover", DEMOTE = "Degradar", PNOTE = "Nota pública", ONOTE = "Nota de oficial",
    KICK = "Expulsar de la hermandad", KICKQ = "¿Expulsar a %s de la hermandad?", GINVITEP = "Invitar al grupo",
    INFOTITLE = "Información de la hermandad", MEMBERS = "%d miembros · tu rango: %s", RAIDINFO = "Actualizar IDs",
} or {
    TITLE = "Social", FRIENDS = "Friends", GUILD = "Guild", WHO = "Who", GROUP = "Group",
    ONLINE = "%d/%d online", NOGUILD = "No guild", ADD = "Add friend", ONLYON = "Online only",
    SEARCH = "Search", WHISPER = "Whisper", INVITE = "Invite", CLASSIC = "Classic window", GINVITE = "Guild invite",
    OFFLINE = "Show offline", MOTD = "Message of the day", NOFRIENDS = "Your friends list is empty.",
    NOWHO = "Type a name, zone, class or level and press Enter.", WHOHINT = "E.g.: Dalaran, 80, Paladin, \"Name\"",
    NOGROUP = "You are not in a group.", READY = "Ready check", RAID = "Convert to raid", LEAVE = "Leave group",
    AFK = "Away", DND = "Busy", LAST = "%s ago", GROUPN = "Group %d", PARTY = "Party", RESULTS = "%d results",
    NOTE = "Note: ", HINT = "Right-click: more options",
    GINFO = "Information", GCONTROL = "Guild control", GMOTD = "Message of the day", SAVE = "Save",
    SAVED = "Saved raids (ID)", NOSAVED = "You have no saved raids or dungeons.", RESET = "resets in %s",
    EXTENDED = "extended", PROMOTE = "Promote", DEMOTE = "Demote", PNOTE = "Public note", ONOTE = "Officer note",
    KICK = "Remove from guild", KICKQ = "Remove %s from the guild?", GINVITEP = "Invite to group",
    INFOTITLE = "Guild information", MEMBERS = "%d members · your rank: %s", RAIDINFO = "Refresh IDs",
}

local W8 = "Interface\\Buttons\\WHITE8X8"
local CLASS_TEX = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"
local W, H, ROW_H = 760, 580, 38

local function cfg() return (addon.db and addon.db.profile) or {} end
local function enabled() return cfg().cenSocial ~= false end
local function Shown(f, v) if v then f:Show() else f:Hide() end end
local function Grad(t, o, r1, g1, b1, a1, r2, g2, b2, a2)
    t:SetTexture(W8)
    if t.SetGradientAlpha then t:SetGradientAlpha(o, r1, g1, b1, a1, r2, g2, b2, a2) else t:SetVertexColor(r1, g1, b1, (a1 + a2) / 2) end
end

-- clase localizada -> token (GetFriendInfo da el nombre traducido)
local CLASS_TOKEN = {}
for tok, name in pairs(LOCALIZED_CLASS_NAMES_MALE or {}) do CLASS_TOKEN[name] = tok end
for tok, name in pairs(LOCALIZED_CLASS_NAMES_FEMALE or {}) do CLASS_TOKEN[name] = tok end
local function ClassColor(tok)
    local c = tok and RAID_CLASS_COLORS[tok]
    if c then return c.r, c.g, c.b end
    return 0.8, 0.8, 0.8
end

local S = {}
addon.Social = S
local frame, list, tab = nil, nil, "friends"
local whoPending = false

-------------------------------------------------------------------------------
-- Filas
-------------------------------------------------------------------------------
local rows = {}
local Refresh

local function SmallButton(parent, text, w)
    local b = FUI.CreateButton(parent, text, w or 74, 20)
    b:Hide()
    return b
end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, list.child)
    r:SetHeight(ROW_H)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetPoint("TOPLEFT", 1, -1); r.bg:SetPoint("BOTTOMRIGHT", -1, 1)
    r.edge = r:CreateTexture(nil, "BORDER"); r.edge:SetTexture(W8); r.edge:SetWidth(3)
    r.edge:SetPoint("TOPLEFT", 1, -1); r.edge:SetPoint("BOTTOMLEFT", 1, 1)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetWidth(26); r.icon:SetHeight(26); r.icon:SetPoint("LEFT", 12, 0)
    r.dot = r:CreateTexture(nil, "OVERLAY"); r.dot:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")
    r.dot:SetWidth(14); r.dot:SetHeight(14); r.dot:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", 5, -4)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormal"); r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 10, 1)
    r.name:SetJustifyH("LEFT")
    r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3)
    r.sub:SetJustifyH("LEFT"); r.sub:SetTextColor(0.75, 0.75, 0.75)
    r.level = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); r.level:SetPoint("LEFT", 230, 0); r.level:SetWidth(30)
    r.zone = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.zone:SetPoint("LEFT", 270, 0); r.zone:SetWidth(170)
    r.zone:SetJustifyH("LEFT")
    r.right = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.right:SetPoint("RIGHT", -12, 0); r.right:SetWidth(160)
    r.right:SetJustifyH("RIGHT"); r.right:SetTextColor(0.7, 0.7, 0.7)
    r.whisper = SmallButton(r, T.WHISPER, 80); r.whisper:SetPoint("RIGHT", -96, 0)
    r.invite = SmallButton(r, T.INVITE, 80); r.invite:SetPoint("RIGHT", -10, 0)
    r.whisper:SetScript("OnClick", function(self) local n = self:GetParent().who; if n then ChatFrame_SendTell(n) end end)
    r.invite:SetScript("OnClick", function(self) local n = self:GetParent().who; if n then InviteUnit(n) end end)
    r:SetHighlightTexture(W8); r:GetHighlightTexture():SetVertexColor(1, 0.82, 0.3, 0.06)
    local function hover(on)
        local can = on and r.online and r.who and r.who ~= UnitName("player")
        Shown(r.whisper, can); Shown(r.invite, can); Shown(r.right, not can)
    end
    r:SetScript("OnEnter", function(self)
        hover(true)
        if self.note and self.note ~= "" then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:AddLine(self.who or "", 1, 0.82, 0)
            GameTooltip:AddLine(T.NOTE .. self.note, 1, 1, 1, true); GameTooltip:AddLine(T.HINT, 0.6, 0.6, 0.6); GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) if not MouseIsOver(self) then hover(false) end; GameTooltip:Hide() end)
    r.whisper:HookScript("OnLeave", function() if not MouseIsOver(r) then hover(false) end end)
    r.invite:HookScript("OnLeave", function() if not MouseIsOver(r) then hover(false) end end)
    r:SetScript("OnClick", function(self, button)
        if button ~= "RightButton" or not self.who then return end
        if self.kind == "friend" and FriendsFrame_ShowDropdown then FriendsFrame_ShowDropdown(self.who, self.online)
        elseif self.kind == "guild" then S.GuildMenu(self)
        elseif FriendsFrame_ShowDropdown then FriendsFrame_ShowDropdown(self.who, 1) end
    end)
    rows[i] = r
    return r
end

local function Paint(r, e, y, width)
    r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetWidth(width)
    r.who, r.online, r.kind, r.note, r.index = e.name, e.online, e.kind, e.note, e.index
    local cr, cg, cb = ClassColor(e.class)
    local coords = e.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[e.class]
    if coords then r.icon:SetTexture(CLASS_TEX); r.icon:SetTexCoord(unpack(coords)) else r.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark"); r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    r.icon:SetDesaturated(not e.online)
    r.name:SetText(e.name or UNKNOWN)
    r.sub:SetText(e.sub or "")
    r.level:SetText(e.level and e.level > 0 and e.level or "")
    r.zone:SetText(e.zone or "")
    r.right:SetText(e.right or "")
    if e.online then
        r.name:SetTextColor(cr, cg, cb)
        Grad(r.bg, "HORIZONTAL", cr * 0.30, cg * 0.30, cb * 0.30, 0.85, 0.05, 0.05, 0.05, 0.55)
        r.edge:SetVertexColor(cr, cg, cb, 1)
        r.level:SetTextColor(1, 1, 1); r.zone:SetTextColor(0.9, 0.9, 0.9)
        r.dot:Show()
        r.dot:SetTexture(e.status == "afk" and "Interface\\FriendsFrame\\StatusIcon-Away"
            or e.status == "dnd" and "Interface\\FriendsFrame\\StatusIcon-DnD" or "Interface\\FriendsFrame\\StatusIcon-Online")
    else
        r.name:SetTextColor(0.5, 0.5, 0.5)
        Grad(r.bg, "HORIZONTAL", 0.06, 0.06, 0.065, 0.8, 0.04, 0.04, 0.04, 0.4)
        r.edge:SetVertexColor(0.3, 0.3, 0.32, 1)
        r.level:SetTextColor(0.5, 0.5, 0.5); r.zone:SetTextColor(0.5, 0.5, 0.5)
        r.dot:Hide()
    end
    r.whisper:Hide(); r.invite:Hide(); r.right:Show()
    r:Show()
end

local function ShowRows(items, headerFor)
    local width = list:GetWidth() - 4
    local y, n = 0, 0
    local lastHeader
    for _, e in ipairs(items) do
        local h = headerFor and headerFor(e)
        if h and h ~= lastHeader then
            lastHeader = h
            n = n + 1
            local r = Row(n)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetWidth(width); r:SetHeight(22)
            r.who = nil; r.online = nil
            r.icon:SetTexture(nil); r.dot:Hide(); r.level:SetText(""); r.zone:SetText(""); r.right:SetText(""); r.sub:SetText("")
            r.name:SetText(h); r.name:SetTextColor(1, 0.82, 0)
            r.bg:SetTexture(W8); r.bg:SetVertexColor(0, 0, 0, 0); r.edge:SetVertexColor(1, 0.78, 0.25, 0.8)
            r.whisper:Hide(); r.invite:Hide()
            r:Show()
            y = y + 24
        end
        n = n + 1
        local r = Row(n)
        r:SetHeight(ROW_H)
        Paint(r, e, y, width)
        y = y + ROW_H + 2
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    list.child:SetHeight(math.max(1, y))
end

-------------------------------------------------------------------------------
-- Datos de cada pestaña
-------------------------------------------------------------------------------
local function Friends()
    local out = {}
    local search = (frame.search:GetText() or ""):lower()
    for i = 1, GetNumFriends() do
        local name, level, class, area, connected, status, note = GetFriendInfo(i)
        if name and (not frame.onlyOn:GetChecked() or connected) and (search == "" or name:lower():find(search, 1, true)) then
            local st = status and status ~= "" and (status:find(CHAT_FLAG_AFK or "AFK", 1, true) and "afk" or status:find(CHAT_FLAG_DND or "DND", 1, true) and "dnd") or nil
            out[#out + 1] = { kind = "friend", name = name, level = level, class = CLASS_TOKEN[class or ""], zone = connected and area or "",
                online = connected, status = st, note = note,
                sub = connected and ((class or "") .. (st == "afk" and (" · " .. T.AFK) or st == "dnd" and (" · " .. T.DND) or "")) or (note or ""),
                right = (not connected and note) and "" or (note or "") }
        end
    end
    table.sort(out, function(a, b)
        if (a.online and 1 or 0) ~= (b.online and 1 or 0) then return a.online end
        return a.name < b.name
    end)
    return out
end

local function LastOnline(i)
    if not GetGuildRosterLastOnline then return "" end
    local y, m, d, h = GetGuildRosterLastOnline(i)
    if not y then return "" end
    local s
    if y > 0 then s = y .. (isES and " año(s)" or "y") elseif m > 0 then s = m .. (isES and " mes(es)" or "mo")
    elseif d > 0 then s = d .. (isES and " día(s)" or "d") else s = math.max(1, h or 0) .. "h" end
    return string.format(T.LAST, s)
end

local function Guild()
    local out = {}
    local search = (frame.search:GetText() or ""):lower()
    for i = 1, GetNumGuildMembers(true) do
        local name, rank, rankIndex, level, class, zone, note, _, online, status, classFile = GetGuildRosterInfo(i)
        if name and (online or frame.offline:GetChecked()) and (search == "" or name:lower():find(search, 1, true)) then
            local st = (status == 1 or status == "<AFK>") and "afk" or (status == 2 or status == "<DND>") and "dnd" or nil
            out[#out + 1] = { kind = "guild", name = name, level = level, class = classFile or CLASS_TOKEN[class or ""],
                zone = online and zone or "", online = online, status = st, note = note, rankIndex = rankIndex or 0, index = i,
                sub = rank or "", right = online and (note or "") or LastOnline(i) }
        end
    end
    table.sort(out, function(a, b)
        if (a.online and 1 or 0) ~= (b.online and 1 or 0) then return a.online end
        if a.rankIndex ~= b.rankIndex then return a.rankIndex < b.rankIndex end
        return a.name < b.name
    end)
    return out
end

local function Who()
    local out = {}
    local n = GetNumWhoResults()
    for i = 1, n do
        local name, guild, level, race, class, zone, classFile = GetWhoInfo(i)
        if name then
            out[#out + 1] = { kind = "who", name = name, level = level, class = classFile or CLASS_TOKEN[class or ""], zone = zone,
                online = true, sub = (race or "") .. " " .. (class or ""), right = guild and guild ~= "" and ("<" .. guild .. ">") or "" }
        end
    end
    return out
end

local function Group()
    local out = {}
    if GetNumRaidMembers() > 0 then
        for i = 1, GetNumRaidMembers() do
            local name, rank, subgroup, level, class, classFile, zone, online, isDead, role = GetRaidRosterInfo(i)
            if name then
                out[#out + 1] = { kind = "group", name = name, level = level, class = classFile, zone = zone, online = online,
                    group = subgroup, sub = rank == 2 and LEADER or rank == 1 and (isES and "Ayudante" or "Assistant") or (class or ""),
                    right = isDead and (DEAD or "Muerto") or (role and _G[role] or "") }
            end
        end
        table.sort(out, function(a, b) if a.group ~= b.group then return a.group < b.group end return a.name < b.name end)
    else
        local function add(unit)
            if not UnitExists(unit) then return end
            local name = UnitName(unit)
            local _, classFile = UnitClass(unit)
            out[#out + 1] = { kind = "group", name = name, level = UnitLevel(unit), class = classFile, online = UnitIsConnected(unit),
                zone = "", group = 1, sub = UnitIsPartyLeader(unit) and LEADER or (UnitClass(unit) or ""),
                right = UnitIsDeadOrGhost(unit) and (DEAD or "") or "" }
        end
        if GetNumPartyMembers() > 0 then
            add("player")
            for i = 1, GetNumPartyMembers() do add("party" .. i) end
        end
    end
    return out
end

-------------------------------------------------------------------------------
-- Pintar
-------------------------------------------------------------------------------
function Refresh()
    if not frame or not frame:IsShown() then return end
    -- cabecera
    local fon, ftot = 0, GetNumFriends()
    for i = 1, ftot do local _, _, _, _, c = GetFriendInfo(i); if c then fon = fon + 1 end end
    local gname = GetGuildInfo("player")
    local gtot, gon = GetNumGuildMembers(true), 0
    for i = 1, gtot do local _, _, _, _, _, _, _, _, o = GetGuildRosterInfo(i); if o then gon = gon + 1 end end
    frame.who:SetText(UnitName("player") .. (gname and ("  |cffffd100<" .. gname .. ">|r") or ""))
    frame.chips.friends:SetFormattedText("|cff66ff66●|r " .. T.FRIENDS .. ": " .. T.ONLINE, fon, ftot)
    frame.chips.guild:SetText(gname and string.format("|cff66ff66●|r " .. T.GUILD .. ": " .. T.ONLINE, gon, gtot) or ("|cff888888" .. T.NOGUILD .. "|r"))
    local gs = GetNumRaidMembers() > 0 and GetNumRaidMembers() or (GetNumPartyMembers() > 0 and GetNumPartyMembers() + 1 or 0)
    frame.chips.group:SetText(gs > 0 and ("|cff66ccff●|r " .. T.GROUP .. ": " .. gs) or "")
    for k, t in pairs(frame.tabs) do t:SetSelected(k == tab) end
    -- barra de herramientas de cada pestaña
    Shown(frame.search, tab == "friends" or tab == "guild")
    Shown(frame.onlyOn, tab == "friends"); Shown(frame.add, tab == "friends")
    Shown(frame.offline, tab == "guild")
    Shown(frame.gfoot, tab == "guild" and gname ~= nil)
    if tab == "guild" and gname then S.LayoutGuildFoot() end
    Shown(frame.whoBox, tab == "who")
    Shown(frame.ready, tab == "group"); Shown(frame.toRaid, tab == "group"); Shown(frame.leave, tab == "group")
    local leader = (GetNumPartyMembers() > 0 or GetNumRaidMembers() > 0) and (IsPartyLeader() or IsRaidLeader())
    if tab == "group" then
        if leader or IsRaidOfficer() then frame.ready:Enable() else frame.ready:Disable() end
        if GetNumRaidMembers() == 0 and GetNumPartyMembers() > 0 and IsPartyLeader() then frame.toRaid:Enable() else frame.toRaid:Disable() end
        if gs > 0 then frame.leave:Enable() else frame.leave:Disable() end
        S.ShowSaved()
    end
    Shown(frame.saved, tab == "group")
    Shown(frame.motd, tab == "guild" and gname ~= nil)
    if tab == "guild" and gname then frame.motd.text:SetText((GetGuildRosterMOTD() or "") ~= "" and GetGuildRosterMOTD() or ("|cff888888" .. T.MOTD .. "|r")) end
    local listTop = (tab == "guild" and gname) and -76 or -40
    list:GetParent():ClearAllPoints()
    list:GetParent():SetPoint("TOPLEFT", frame.body, "TOPLEFT", 0, listTop)
    list:GetParent():SetPoint("BOTTOMRIGHT", frame.body, "BOTTOMRIGHT", tab == "group" and -262 or 0, (tab == "guild" and gname) and 36 or 0)
    local items, header, empty
    if tab == "friends" then items, empty = Friends(), T.NOFRIENDS
    elseif tab == "guild" then items, empty = Guild(), T.NOGUILD
    elseif tab == "who" then items, empty = Who(), T.NOWHO
        frame.whoCount:SetText(#items > 0 and string.format(T.RESULTS, #items) or "")
    else items, empty = Group(), T.NOGROUP
        if GetNumRaidMembers() > 0 then header = function(e) return string.format(T.GROUPN, e.group or 1) end end
    end
    ShowRows(items, header)
    list.empty:SetText(empty); Shown(list.empty, #items == 0)
end
S.Refresh = Refresh

function S.Tab(which)
    tab = which
    if which == "guild" and IsInGuild() then GuildRoster() end
    if which == "friends" then ShowFriends() end
    if which == "group" and RequestRaidInfo then RequestRaidInfo() end
    if list then list:SetVerticalScroll(0) end
    Refresh()
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local function Create()
    frame = FUI.CreateWindow("CentinelaUISocial", UIParent, { title = T.TITLE, width = W, height = H })
    frame:SetWidth(W); frame:SetHeight(H)
    frame:SetPoint("CENTER", -120, 30)
    frame:SetFrameStrata("HIGH"); frame:SetToplevel(true)
    tinsert(UISpecialFrames, "CentinelaUISocial")
    local content = frame.Content

    -- cabecera con tu nombre y los contadores
    local head = CreateFrame("Frame", nil, content)
    head:SetPoint("TOPLEFT", 6, -4); head:SetPoint("TOPRIGHT", -6, -4); head:SetHeight(48)
    FUI.AttachBoxBorder(head, { 0.05, 0.045, 0.04, 0.9 })
    local portrait = head:CreateTexture(nil, "ARTWORK"); portrait:SetWidth(36); portrait:SetHeight(36); portrait:SetPoint("LEFT", 8, 0)
    frame.portrait = portrait
    local ring = head:CreateTexture(nil, "OVERLAY"); ring:SetTexture("Interface\\AddOns\\Centinela_UI\\Media\\forever_ring")
    ring:SetPoint("TOPLEFT", portrait, "TOPLEFT", -6, 6); ring:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 6, -6)
    frame.who = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge"); frame.who:SetPoint("LEFT", portrait, "RIGHT", 12, 0)
    frame.chips = {}
    local prev
    for _, k in ipairs({ "group", "guild", "friends" }) do
        local fs = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        if prev then fs:SetPoint("RIGHT", prev, "LEFT", -18, 0) else fs:SetPoint("RIGHT", -14, 0) end
        frame.chips[k] = fs
        prev = fs
    end

    -- pestañas
    frame.tabs = {}
    local last
    for _, t in ipairs({ { "friends", T.FRIENDS }, { "guild", T.GUILD }, { "who", T.WHO }, { "group", T.GROUP } }) do
        local b = FUI.CreateTab(content)
        b:SetTabText(t[2])
        if last then b:SetPoint("LEFT", last, "RIGHT", 2, 0) else b:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 6, -4) end
        b:SetScript("OnClick", function() PlaySound("igCharacterInfoTab"); S.Tab(t[1]) end)
        frame.tabs[t[1]] = b
        last = b
    end
    local classic = FUI.CreateButton(content, T.CLASSIC, 130, 22)
    classic:SetPoint("TOPRIGHT", head, "BOTTOMRIGHT", -2, -10)
    classic:SetScript("OnClick", function() S.OpenClassic(tab) end)

    -- cuerpo
    local body = CreateFrame("Frame", nil, content)
    body:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -46); body:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -6, 6)
    frame.body = body

    frame.search = FUI.CreateSearchBox(body, 220, T.SEARCH); frame.search:SetHeight(22); frame.search:SetPoint("TOPLEFT", 4, -6)
    frame.search:HookScript("OnTextChanged", function() Refresh() end)
    frame.onlyOn = FUI.CreateCheckbox(body, T.ONLYON, function() Refresh() end)
    frame.onlyOn:SetPoint("LEFT", frame.search, "RIGHT", 16, 0)
    frame.add = FUI.CreateButton(body, T.ADD, 130, 24); frame.add:SetPoint("TOPRIGHT", -4, -5)
    frame.add:SetScript("OnClick", function() StaticPopup_Show("ADD_FRIEND") end)
    frame.offline = FUI.CreateCheckbox(body, T.OFFLINE, function(_, v)
        if SetGuildRosterShowOffline then SetGuildRosterShowOffline(frame.offline:GetChecked() and true or false) end
        GuildRoster(); Refresh()
    end)
    frame.offline:SetPoint("LEFT", frame.search, "RIGHT", 16, 0)
    frame.gfoot = CreateFrame("Frame", nil, body); frame.gfoot:SetPoint("BOTTOMLEFT"); frame.gfoot:SetPoint("BOTTOMRIGHT"); frame.gfoot:SetHeight(30)
    frame.ginfo = FUI.CreateButton(frame.gfoot, T.GINFO, 130, 24)
    frame.ginfo:SetScript("OnClick", function() S.GuildInfo() end)
    frame.gcontrol = FUI.CreateButton(frame.gfoot, T.GCONTROL, 170, 24)
    frame.gcontrol:SetScript("OnClick", function() S.GuildControl() end)
    frame.ginvite = FUI.CreateButton(frame.gfoot, T.GINVITE, 170, 24)
    frame.ginvite:SetScript("OnClick", function() StaticPopup_Show("ADD_GUILDMEMBER") end)
    frame.reapers = FUI.CreateButton(frame.gfoot, "Eternal Reapers", 160, 24)
    frame.reapers:SetScript("OnClick", function() S.OpenReapers() end)
    local ic = frame.reapers:CreateTexture(nil, "OVERLAY"); ic:SetTexture("Interface\\AddOns\\EternalReapers\\Media\\art\\logo_icon")
    ic:SetWidth(16); ic:SetHeight(16); ic:SetPoint("LEFT", 8, 0)
    frame.motd = CreateFrame("Frame", nil, body)
    frame.motd:SetPoint("TOPLEFT", 0, -36); frame.motd:SetPoint("TOPRIGHT", 0, -36); frame.motd:SetHeight(34)
    FUI.AttachBoxBorder(frame.motd, { 0.12, 0.09, 0.03, 0.8 })
    local mi = frame.motd:CreateTexture(nil, "OVERLAY"); mi:SetTexture("Interface\\Icons\\INV_Scroll_03"); mi:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    mi:SetWidth(22); mi:SetHeight(22); mi:SetPoint("LEFT", 8, 0)
    frame.motd.text = frame.motd:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.motd.text:SetPoint("LEFT", mi, "RIGHT", 8, 0); frame.motd.text:SetPoint("RIGHT", -8, 0); frame.motd.text:SetJustifyH("LEFT")
    -- quién
    local whoBox = CreateFrame("Frame", nil, body); whoBox:SetPoint("TOPLEFT"); whoBox:SetPoint("TOPRIGHT"); whoBox:SetHeight(34)
    frame.whoBox = whoBox
    local whoEdit = FUI.CreateSearchBox(whoBox, 320, T.WHOHINT); whoEdit:SetHeight(22); whoEdit:SetPoint("TOPLEFT", 4, -6)
    whoEdit:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        local q = self:GetText()
        if q == "" then return end
        whoPending = true
        SetWhoToUI(1)
        SendWho(q)
    end)
    local whoGo = FUI.CreateButton(whoBox, SEARCH or T.SEARCH, 100, 24); whoGo:SetPoint("LEFT", whoEdit, "RIGHT", 10, 0)
    whoGo:SetScript("OnClick", function() whoEdit:GetScript("OnEnterPressed")(whoEdit) end)
    frame.whoCount = whoBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); frame.whoCount:SetPoint("RIGHT", -8, 0)
    -- grupo
    frame.ready = FUI.CreateButton(body, T.READY, 140, 24); frame.ready:SetPoint("TOPLEFT", 4, -5)
    frame.ready:SetScript("OnClick", function() DoReadyCheck() end)
    frame.toRaid = FUI.CreateButton(body, T.RAID, 160, 24); frame.toRaid:SetPoint("LEFT", frame.ready, "RIGHT", 8, 0)
    frame.toRaid:SetScript("OnClick", function() ConvertToRaid() end)
    frame.leave = FUI.CreateButton(body, T.LEAVE, 140, 24); frame.leave:SetPoint("LEFT", frame.toRaid, "RIGHT", 8, 0)
    frame.saved = FUI.CenInset(body)
    frame.saved:SetPoint("TOPRIGHT", 0, -40); frame.saved:SetPoint("BOTTOMRIGHT", 0, 0); frame.saved:SetWidth(256)
    frame.saved.title = frame.saved:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.saved.title:SetPoint("TOPLEFT", 12, -10); frame.saved.title:SetText(T.SAVED)
    frame.saved.refresh = FUI.CreateButton(body, T.RAIDINFO, 130, 24); frame.saved.refresh:SetPoint("TOPRIGHT", -4, -5)
    frame.saved.refresh:SetScript("OnClick", function() if RequestRaidInfo then RequestRaidInfo() end end)
    frame.saved:HookScript("OnShow", function() frame.saved.refresh:Show() end)
    frame.saved:HookScript("OnHide", function() frame.saved.refresh:Hide() end)
    frame.saved.rows = {}
    frame.saved.empty = frame.saved:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.saved.empty:SetPoint("TOPLEFT", 12, -36); frame.saved.empty:SetPoint("RIGHT", -12, 0); frame.saved.empty:SetJustifyH("LEFT")
    frame.saved.empty:SetText(T.NOSAVED)
    frame.leave:SetScript("OnClick", function() LeaveParty() end)

    -- lista
    local box = FUI.CenInset(body)
    box:SetPoint("TOPLEFT", 0, -40); box:SetPoint("BOTTOMRIGHT", 0, 0)
    list = CreateFrame("ScrollFrame", "CentinelaUISocialList", box)
    list.child = CreateFrame("Frame", nil, list); list.child:SetHeight(1)
    list:SetScrollChild(list.child); list:EnableMouseWheel(true)
    list:SetScript("OnSizeChanged", function(self, w) self.child:SetWidth(math.max(1, w)); if frame and frame:IsShown() then Refresh() end end)
    list:SetPoint("TOPLEFT", 8, -8); list:SetPoint("BOTTOMRIGHT", -26, 8)
    FUI.CreateScrollBar(box, { scrollFrame = list, step = ROW_H * 3 })
    list.empty = box:CreateFontString(nil, "OVERLAY", "GameFontDisable"); list.empty:SetPoint("CENTER")

    frame:SetScript("OnShow", function()
        SetPortraitTexture(frame.portrait, "player")
        if GetGuildRosterShowOffline then frame.offline:SetChecked(GetGuildRosterShowOffline() and true or false) end
        PlaySound("igCharacterInfoOpen")
        if IsInGuild() then GuildRoster() end
        ShowFriends()
        Refresh()
    end)
    frame:SetScript("OnHide", function() PlaySound("igCharacterInfoClose") end)
    local ev = CreateFrame("Frame", nil, frame)
    for _, e in ipairs({ "FRIENDLIST_UPDATE", "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "WHO_LIST_UPDATE", "PARTY_MEMBERS_CHANGED",
                         "RAID_ROSTER_UPDATE", "GUILD_MOTD", "UPDATE_INSTANCE_INFO", "PARTY_LEADER_CHANGED" }) do ev:RegisterEvent(e) end
    ev:SetScript("OnEvent", function(_, event)
        if event == "WHO_LIST_UPDATE" then whoPending = false; SetWhoToUI(0) end
        Refresh()
    end)
    FUI.EnforceLayering(frame)
end

-- ---------------------------------------------------------------------------
-- (4.3b) Hermandad: menú de miembro, información y control
-- ---------------------------------------------------------------------------
local menuFrame
StaticPopupDialogs["CENTINELA_SOCIAL_GKICK"] = {
    text = "%s", button1 = YES, button2 = NO, timeout = 0, whileDead = 1, hideOnEscape = 1,
    OnAccept = function(self, data) if data then GuildUninvite(data) end end,
}
function S.GuildMenu(row)
    if not row or not row.who then return end
    local name, idx = row.who, row.index
    menuFrame = menuFrame or CreateFrame("Frame", "CentinelaUISocialGuildMenu", UIParent, "UIDropDownMenuTemplate")
    local me = name == UnitName("player")
    local m = { { text = name, isTitle = true, notCheckable = true } }
    local function add(text, fn, disabled) m[#m + 1] = { text = text, func = fn, notCheckable = true, disabled = disabled } end
    if not me then
        add(T.WHISPER, function() ChatFrame_SendTell(name) end, not row.online)
        add(T.GINVITEP, function() InviteUnit(name) end, not row.online)
    end
    if idx then
        add(T.PNOTE, function() SetGuildRosterSelection(idx); StaticPopup_Show("SET_GUILDPLAYERNOTE") end, not (CanEditPublicNote and CanEditPublicNote()))
        if CanViewOfficerNote and CanViewOfficerNote() then
            add(T.ONOTE, function() SetGuildRosterSelection(idx); StaticPopup_Show("SET_GUILDOFFICERNOTE") end, not (CanEditOfficerNote and CanEditOfficerNote()))
        end
    end
    if not me then
        if CanGuildPromote and CanGuildPromote() then add(T.PROMOTE, function() GuildPromote(name) end) end
        if CanGuildDemote and CanGuildDemote() then add(T.DEMOTE, function() GuildDemote(name) end) end
        if CanGuildRemove and CanGuildRemove() then
            add("|cffff5555" .. T.KICK .. "|r", function()
                local d = StaticPopup_Show("CENTINELA_SOCIAL_GKICK", string.format(T.KICKQ, name))
                if d then d.data = name end
            end)
        end
    end
    m[#m + 1] = { text = CANCEL, notCheckable = true }
    EasyMenu(m, menuFrame, "cursor", 0, 0, "MENU")
end

local info
function S.GuildInfo()
    if info then if info:IsShown() then info:Hide() else info:Show() end return end
    info = FUI.CreateWindow("CentinelaUISocialGuildInfo", UIParent, { title = T.INFOTITLE, width = 400, height = 460 })
    info:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, 0)
    info:SetFrameStrata("HIGH")
    tinsert(UISpecialFrames, "CentinelaUISocialGuildInfo")
    local function edit(label, top, h)
        local t = info:CreateFontString(nil, "OVERLAY", "GameFontNormal"); t:SetPoint("TOPLEFT", 22, top); t:SetText(label)
        local b = FUI.CenInset(info); b:SetPoint("TOPLEFT", 16, top - 18); b:SetPoint("RIGHT", -16, 0); b:SetHeight(h)
        local sf = CreateFrame("ScrollFrame", nil, b)
        sf:SetPoint("TOPLEFT", 8, -8); sf:SetPoint("BOTTOMRIGHT", -8, 8)
        local e = CreateFrame("EditBox", nil, sf)
        e:SetMultiLine(true); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal); e:SetWidth(340); e:SetHeight(h - 16)
        e:SetScript("OnEscapePressed", e.ClearFocus)
        sf:SetScrollChild(e); sf:EnableMouse(true); sf:SetScript("OnMouseDown", function() e:SetFocus() end)
        return e
    end
    info.sub = info:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); info.sub:SetPoint("TOP", 0, -40)
    info.motd = edit(T.GMOTD, -60, 70); info.motd:SetMaxLetters(128)
    info.text = edit(T.GINFO, -160, 210); info.text:SetMaxLetters(500)
    info.save = FUI.CreateButton(info, T.SAVE, 140, 26); info.save:SetPoint("BOTTOM", 0, 16)
    info.save:SetScript("OnClick", function()
        if CanEditMOTD and CanEditMOTD() then GuildSetMOTD(info.motd:GetText() or "") end
        if CanEditGuildInfo and CanEditGuildInfo() then SetGuildInfoText(info.text:GetText() or "") end
        info.motd:ClearFocus(); info.text:ClearFocus()
    end)
    info:SetScript("OnShow", function()
        local gname, rank = GetGuildInfo("player")
        info.sub:SetText(string.format(T.MEMBERS, GetNumGuildMembers(true) or 0, rank or "?"))
        info.motd:SetText(GetGuildRosterMOTD() or ""); info.text:SetText(GetGuildInfoText() or "")
        local cm, ci = CanEditMOTD and CanEditMOTD(), CanEditGuildInfo and CanEditGuildInfo()
        info.motd:EnableMouse(cm and true or false); info.text:EnableMouse(ci and true or false)
        if cm or ci then info.save:Enable() else info.save:Disable() end
        local _ = gname
    end)
    if FUI.EnforceLayering then FUI.EnforceLayering(info) end
    info:Hide(); info:Show()
end

-- ---------------------------------------------------------------------------
-- (4.3.2) Control de hermandad con el diseño Forever: rangos a la izquierda, permisos por grupos,
-- banco (oro y pestañas) y Guardar / Deshacer. Usa la misma API que la ventana de Blizzard.
-- ---------------------------------------------------------------------------
local GT = isES and {
    TITLE = "Control de hermandad", RANKS = "Rangos", NAME = "Nombre del rango", ADDR = "Nuevo rango", DELR = "Quitar el último",
    CHAT = "Chat", MEMBERS = "Miembros", NOTES = "Notas e información", OTHER = "Banco y otros",
    BANK = "Banco de la hermandad", GOLD = "Oro al día", TAB = "Pestaña %d", VIEW = "Ver la pestaña", DEP = "Depositar objetos",
    UPD = "Cambiar el texto", ITEMS = "Montones al día", SAVE = "Guardar", UNDO = "Deshacer", CLASSIC = "Ventana clásica",
    LEADER = "El rango de líder tiene todos los permisos.", NEWNAME = "Nombre del rango nuevo:", DELQ = "¿Quitar el rango «%s»? Solo se puede si nadie lo tiene.",
    SAVED = "Rango guardado.", NOBANK = "La hermandad aún no tiene pestañas de banco.", DIRTY = "Hay cambios sin guardar",
} or {
    TITLE = "Guild control", RANKS = "Ranks", NAME = "Rank name", ADDR = "New rank", DELR = "Remove last",
    CHAT = "Chat", MEMBERS = "Members", NOTES = "Notes and info", OTHER = "Bank and other",
    BANK = "Guild bank", GOLD = "Gold per day", TAB = "Tab %d", VIEW = "View tab", DEP = "Deposit items",
    UPD = "Update text", ITEMS = "Stacks per day", SAVE = "Save", UNDO = "Undo", CLASSIC = "Classic window",
    LEADER = "The leader rank has every permission.", NEWNAME = "Name of the new rank:", DELQ = "Remove the rank \"%s\"? Only possible if nobody has it.",
    SAVED = "Rank saved.", NOBANK = "The guild has no bank tabs yet.", DIRTY = "Unsaved changes",
}
-- grupos de permisos (índices de GuildControlGetRankFlags; el texto sale de GUILDCONTROL_OPTIONn)
local GROUPS = { { GT.CHAT, { 1, 2, 3, 4 } }, { GT.MEMBERS, { 5, 6, 7, 8 } }, { GT.NOTES, { 9, 10, 11, 12, 13 } }, { GT.OTHER, { 17, 15, 16 } } }
local OPT = isES and { [15] = "Reparar con fondos", [16] = "Retirar oro" } or { [15] = "Repair with guild funds", [16] = "Withdraw gold" }

StaticPopupDialogs["CENTINELA_GC_ADDRANK"] = {
    text = GT.NEWNAME, button1 = ACCEPT, button2 = CANCEL, hasEditBox = 1, maxLetters = 15, timeout = 0, whileDead = 1, hideOnEscape = 1,
    OnAccept = function(self) local t = self.editBox:GetText(); if t and t ~= "" then GuildControlAddRank(t); if S.gcRefresh then S.gcRefresh(true) end end end,
    EditBoxOnEnterPressed = function(self) local p = self:GetParent(); StaticPopupDialogs.CENTINELA_GC_ADDRANK.OnAccept(p); p:Hide() end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
}
StaticPopupDialogs["CENTINELA_GC_DELRANK"] = {
    text = "%s", button1 = YES, button2 = NO, timeout = 0, whileDead = 1, hideOnEscape = 1,
    OnAccept = function(self, data) if data then GuildControlDelRank(data); if S.gcRefresh then S.gcRefresh(true) end end end,
}

local gc
local function Label(parent, text, font)
    local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormal"); t:SetText(text or ""); t:SetJustifyH("LEFT")
    return t
end
local function Btn(parent, text, w, h, style)
    local b = FUI.CreateButton(parent, text, w, h)
    if FUI.CenSkin then FUI.CenSkin(b, style or "dark") end
    return b
end

local function BuildGC()
    gc = FUI.CreateWindow("CentinelaUIGuildControl", UIParent, { title = GT.TITLE, width = 560, height = 560 })
    gc:SetFrameStrata("HIGH")
    tinsert(UISpecialFrames, "CentinelaUIGuildControl")
    gc.rank = 1
    gc.pend = {}

    -- columna de rangos
    local left = FUI.CenInset(gc); left:SetPoint("TOPLEFT", 14, -34); left:SetPoint("BOTTOMLEFT", 14, 50); left:SetWidth(180)
    local hdr = FUI.CreateCategoryHeader(left); hdr:SetPoint("TOPLEFT", 2, -4); hdr:SetLabel(GT.RANKS); hdr:SetIndex(1)
    gc.rows = {}
    for i = 1, 10 do
        local r = FUI.CreateCategoryButton(left); r:SetPoint("TOPLEFT", 2, -36 - (i - 1) * 24); r:SetWidth(176); r:SetHeight(22)
        r.num = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); r.num:SetPoint("LEFT", 12, 1); r.num:SetText(i)
        r:SetScript("OnClick", function() S.gcSelect(i) end)
        gc.rows[i] = r
    end
    gc.add = Btn(left, GT.ADDR, 164, 22, "dark"); gc.add:SetPoint("BOTTOM", 0, 34)
    gc.add:SetScript("OnClick", function() StaticPopup_Show("CENTINELA_GC_ADDRANK") end)
    gc.del = Btn(left, GT.DELR, 164, 22, "dark"); gc.del:SetPoint("BOTTOM", 0, 8)
    gc.del:SetScript("OnClick", function()
        local n = GuildControlGetNumRanks(); local name = GuildControlGetRankName(n)
        local d = StaticPopup_Show("CENTINELA_GC_DELRANK", string.format(GT.DELQ, name or "?")); if d then d.data = name end
    end)

    -- derecha: nombre y permisos
    local right = CreateFrame("Frame", nil, gc); right:SetPoint("TOPLEFT", left, "TOPRIGHT", 10, 0); right:SetPoint("BOTTOMRIGHT", -14, 50)
    local nl = Label(right, GT.NAME); nl:SetPoint("TOPLEFT", 4, -4)
    gc.name = FUI.CreateEditBox(right, 200, 22); gc.name:SetPoint("LEFT", nl, "RIGHT", 10, 0); gc.name:SetMaxLetters(15)
    gc.name:SetScript("OnTextChanged", function(self, user) if user then S.gcDirty(true) end end)
    gc.name:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    gc.leader = Label(right, GT.LEADER, "GameFontDisableSmall"); gc.leader:SetPoint("TOPLEFT", 4, -30)

    gc.checks = {}
    local box = FUI.CenInset(right); box:SetPoint("TOPLEFT", 0, -46); box:SetPoint("RIGHT", 0, 0); box:SetHeight(250)
    local col, y = 0, -8
    for gi, g in ipairs(GROUPS) do
        local x = 12 + col * 172
        local h = Label(box, g[1], "GameFontNormalSmall"); h:SetPoint("TOPLEFT", x, y); h:SetTextColor(1, 0.82, 0)
        local line = box:CreateTexture(nil, "ARTWORK"); line:SetTexture(W8); line:SetVertexColor(1, 0.82, 0, 0.25); line:SetHeight(1)
        line:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -2); line:SetWidth(156)
        local yy = y - 18
        for _, idx in ipairs(g[2]) do
            local txt = OPT[idx] or _G["GUILDCONTROL_OPTION" .. idx]
            if txt then
                local c = FUI.CreateCheckbox(box, txt, function(checked)
                    GuildControlSetRankFlag(idx, checked and 1 or nil); S.gcDirty(true)
                end, { width = 160 })
                c:SetPoint("TOPLEFT", x, yy); yy = yy - 22
                c.idx = idx; gc.checks[#gc.checks + 1] = c
            end
        end
        if gi % 2 == 0 then col, y = 0, math.min(y, yy) - 10 else col = 1 end
        gc.lastY = yy
    end

    -- banco
    local bank = FUI.CenInset(right); bank:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -8); bank:SetPoint("BOTTOMRIGHT", 0, 0)
    local bh = Label(bank, GT.BANK); bh:SetPoint("TOPLEFT", 12, -10)
    local gl = Label(bank, GT.GOLD, "GameFontHighlightSmall"); gl:SetPoint("TOPRIGHT", -110, -12)
    gc.gold = FUI.CreateEditBox(bank, 90, 20); gc.gold:SetPoint("LEFT", gl, "RIGHT", 8, 0); gc.gold:SetNumeric(true); gc.gold:SetMaxLetters(7)
    gc.gold:SetScript("OnTextChanged", function(self, user) if user then S.gcDirty(true) end end)
    gc.nobank = Label(bank, GT.NOBANK, "GameFontDisableSmall"); gc.nobank:SetPoint("TOPLEFT", 12, -40)
    gc.tabs = {}
    for t = 1, 6 do
        local b = Btn(bank, t, 32, 22, "dark"); b:SetPoint("TOPLEFT", 12 + (t - 1) * 36, -34)
        b:SetScript("OnClick", function() gc.tab = t; S.gcBank() end)
        b.tooltipText = string.format(GT.TAB, t)
        gc.tabs[t] = b
    end
    gc.tab = 1
    local function tabCheck(text, idx, x, yy)
        local c = FUI.CreateCheckbox(bank, text, function(checked) gc.pend[gc.tab] = gc.pend[gc.tab] or {}; gc.pend[gc.tab][idx] = checked and 1 or 0; S.gcDirty(true) end, { width = 150 })
        c:SetPoint("TOPLEFT", x, yy); return c
    end
    gc.view = tabCheck(GT.VIEW, 1, 12, -64)
    gc.dep = tabCheck(GT.DEP, 2, 170, -64)
    gc.upd = tabCheck(GT.UPD, 3, 12, -88)
    local il = Label(bank, GT.ITEMS, "GameFontHighlightSmall"); il:SetPoint("TOPLEFT", 172, -92)
    gc.items = FUI.CreateEditBox(bank, 60, 20); gc.items:SetPoint("LEFT", il, "RIGHT", 8, 0); gc.items:SetNumeric(true); gc.items:SetMaxLetters(4)
    gc.items:SetScript("OnTextChanged", function(self, user) if user then gc.pend[gc.tab] = gc.pend[gc.tab] or {}; gc.pend[gc.tab].withdraw = tonumber(self:GetText()) or 0; S.gcDirty(true) end end)
    gc.bankParts = { gc.view, gc.dep, gc.upd, il, gc.items }

    -- pie
    gc.save = Btn(gc, GT.SAVE, 150, 26, "red"); gc.save:SetPoint("BOTTOMRIGHT", -16, 14)
    gc.save:SetScript("OnClick", function() S.gcSave() end)
    gc.undo = Btn(gc, GT.UNDO, 120, 26, "dark"); gc.undo:SetPoint("RIGHT", gc.save, "LEFT", -8, 0)
    gc.undo:SetScript("OnClick", function() S.gcSelect(gc.rank) end)
    gc.classic = Btn(gc, GT.CLASSIC, 140, 26, "dark"); gc.classic:SetPoint("BOTTOMLEFT", 16, 14)
    gc.classic:SetScript("OnClick", function()
        gc:Hide()
        local p = _G.GuildControlPopupFrame
        -- la ventana de Blizzard necesita un rango elegido en su lista (si no, GuildControlGetRankName(nil) falla)
        local dd, r = _G.GuildControlPopupFrameDropDown, math.max(2, gc.rank or 2)
        if p and dd and not UIDropDownMenu_GetSelectedID(dd) and GuildControlGetNumRanks() >= r then
            UIDropDownMenu_SetSelectedID(dd, r); UIDropDownMenu_SetText(dd, GuildControlGetRankName(r)); p.rank = GuildControlGetRankName(r)
        end
        -- (4.4) y una pestaña del banco elegida (solo se fija al pulsarla: GetGuildBankTabPermissions(nil) falla)
        local tp = _G.GuildControlPopupFrameTabPermissions
        if tp and not tp.selectedTab then tp.selectedTab = 1 end
        if p then p:ClearAllPoints(); p:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, 0); if GuildFramePopup_Show then GuildFramePopup_Show(p) else p:Show() end end
    end)
    gc.dirtyText = Label(gc, GT.DIRTY, "GameFontRedSmall"); gc.dirtyText:SetPoint("RIGHT", gc.undo, "LEFT", -10, 0)

    gc:SetScript("OnShow", function() GuildRoster(); S.gcRefresh(true) end)
    gc:RegisterEvent("GUILD_RANKS_UPDATE"); gc:RegisterEvent("GUILDBANK_UPDATE_TABS")
    gc:SetScript("OnEvent", function() if gc:IsShown() and not gc.dirty then S.gcRefresh() end end)
    if FUI.EnforceLayering then FUI.EnforceLayering(gc) end
end

function S.gcDirty(on)
    if not gc then return end
    gc.dirty = on and true or nil
    Shown(gc.dirtyText, gc.dirty)
    if gc.dirty then gc.undo:Enable() else gc.undo:Disable() end
end

function S.gcRefresh(reselect)
    local n = GuildControlGetNumRanks and GuildControlGetNumRanks() or 0
    for i, r in ipairs(gc.rows) do
        if i <= n then r:SetText(GuildControlGetRankName(i) or ""); r:Show() else r:Hide() end
    end
    if gc.rank > n then gc.rank = math.max(1, n) end
    if n >= 10 then gc.add:Disable() else gc.add:Enable() end
    if n <= 2 then gc.del:Disable() else gc.del:Enable() end
    if reselect ~= false then S.gcSelect(gc.rank) end
end

function S.gcSelect(i)
    gc.rank = i
    GuildControlSetRank(i)
    for k, r in ipairs(gc.rows) do r:SetSelected(k == i) end
    gc.name:SetText(GuildControlGetRankName(i) or "")
    local leader = i == 1
    Shown(gc.leader, leader)
    local flags = { GuildControlGetRankFlags() }
    local nflags = select("#", GuildControlGetRankFlags())
    for _, c in ipairs(gc.checks) do
        c:SetChecked(flags[c.idx] and true or false)
        if leader or c.idx > nflags then c:Disable() else c:Enable() end
    end
    if leader then gc.name:EnableMouse(false) else gc.name:EnableMouse(true) end
    gc.pend = {}
    local lim = GetGuildBankWithdrawLimit and GetGuildBankWithdrawLimit() or 0
    gc.gold:SetText((lim or 0) >= 0 and (lim or 0) or "")
    S.gcBank()
    S.gcDirty(false)
    if leader then gc.save:Disable() else gc.save:Enable() end
end

function S.gcBank()
    local tabs = GetNumGuildBankTabs and GetNumGuildBankTabs() or 0
    if gc.tab > tabs then gc.tab = 1 end
    for t, b in ipairs(gc.tabs) do
        Shown(b, t <= tabs)
        if b.CenStyle then b:CenStyle(t == gc.tab and "red" or "dark") end
    end
    Shown(gc.nobank, tabs == 0)
    for _, p in ipairs(gc.bankParts) do Shown(p, tabs > 0) end
    if tabs == 0 then return end
    local view, dep, upd, items = GetGuildBankTabPermissions(gc.tab)
    local p = gc.pend[gc.tab]
    if p then view = p[1] or view; dep = p[2] or dep; upd = p[3] or upd; items = p.withdraw or items end
    if gc.rank == 1 then view, dep, upd = 1, 1, 1 end
    if view == 0 then view = nil end; if dep == 0 then dep = nil end; if upd == 0 then upd = nil end
    gc.view:SetChecked(view and true or false); gc.dep:SetChecked(dep and true or false); gc.upd:SetChecked(upd and true or false)
    gc.items:SetText(items or 0)
    local leader = gc.rank == 1
    for _, c in ipairs({ gc.view, gc.dep, gc.upd }) do if leader then c:Disable() else c:Enable() end end
    gc.items:EnableMouse(not leader); gc.gold:EnableMouse(not leader)
end

function S.gcSave()
    if gc.rank == 1 then return end
    local name = gc.name:GetText()
    if not name or name == "" then name = GuildControlGetRankName(gc.rank) end
    local amount = tonumber(gc.gold:GetText())
    SetGuildBankWithdrawLimit((amount and amount > 0) and amount or 0)
    for tab, v in pairs(gc.pend) do
        for i = 1, 3 do if v[i] then SetGuildBankTabPermissions(tab, i, v[i]) end end
        if v.withdraw then SetGuildBankTabWithdraw(tab, v.withdraw) end
    end
    gc.pend = {}
    GuildControlSaveRank(name)
    gc.name:ClearFocus(); gc.gold:ClearFocus(); gc.items:ClearFocus()
    S.gcDirty(false)
    addon:Print(GT.SAVED)
    if addon.After then addon:After(0.5, function() if gc:IsShown() then S.gcRefresh() end end) end
end

function S.GuildControl()
    if not gc then BuildGC() end
    if gc:IsShown() then gc:Hide() return end
    gc:ClearAllPoints(); gc:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, 0)
    gc:Show()
end

function S.LayoutGuildFoot()
    local x = 4
    frame.ginfo:ClearAllPoints(); frame.ginfo:SetPoint("BOTTOMLEFT", x, 3); x = x + frame.ginfo:GetWidth() + 6
    if IsGuildLeader and IsGuildLeader() then
        frame.gcontrol:ClearAllPoints(); frame.gcontrol:SetPoint("BOTTOMLEFT", x, 3); frame.gcontrol:Show()
    else frame.gcontrol:Hide() end
    local inv = CanGuildInvite and CanGuildInvite()
    frame.ginvite:ClearAllPoints(); frame.ginvite:SetPoint("BOTTOMRIGHT", -4, 3)
    if inv then frame.ginvite:Show() else frame.ginvite:Hide() end
    if IsAddOnLoaded("EternalReapers") then
        frame.reapers:ClearAllPoints()
        if inv then frame.reapers:SetPoint("RIGHT", frame.ginvite, "LEFT", -6, 0) else frame.reapers:SetPoint("BOTTOMRIGHT", -4, 3) end
        frame.reapers:Show()
    else frame.reapers:Hide() end
end

-- ---------------------------------------------------------------------------
-- (4.3b) Grupo: bandas guardadas (ID) y dificultad
-- ---------------------------------------------------------------------------
local DIFF = { { 1, "10" }, { 2, "25" }, { 3, "10 H" }, { 4, "25 H" } }
function S.ShowSaved()
    local p = frame.saved
    if not p.diff then
        local t = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); t:SetPoint("BOTTOMLEFT", 12, 40)
        t:SetText(RAID_DIFFICULTY or "Dificultad de banda")
        p.diff = {}
        for i, d in ipairs(DIFF) do
            local b = FUI.CreateButton(p, d[2], 56, 22); b:SetPoint("BOTTOMLEFT", 10 + (i - 1) * 59, 12)
            b:SetScript("OnClick", function() SetRaidDifficulty(d[1]) end)
            p.diff[i] = b
        end
    end
    local cur = GetRaidDifficulty and GetRaidDifficulty() or 1
    local can = (GetNumPartyMembers() == 0 and GetNumRaidMembers() == 0) or IsPartyLeader() or IsRaidLeader()
    for i, b in ipairs(p.diff) do
        if b.SetSelected then b:SetSelected(cur == DIFF[i][1]) end
        if b.Text or b.text then (b.Text or b.text):SetTextColor(cur == DIFF[i][1] and 1 or 0.7, cur == DIFF[i][1] and 0.82 or 0.7, cur == DIFF[i][1] and 0 or 0.7) end
        if can then b:Enable() else b:Disable() end
    end
    local n = GetNumSavedInstances and GetNumSavedInstances() or 0
    local list = {}
    for i = 1, n do
        local name, id, reset, _, locked, extended, _, isRaid, maxPlayers, diffName = GetSavedInstanceInfo(i)
        if name and (locked or extended) then list[#list + 1] = { name = name, id = id, reset = reset or 0, ext = extended, raid = isRaid, size = maxPlayers, diff = diffName } end
    end
    table.sort(list, function(a, b) if a.raid ~= b.raid then return a.raid and true or false end return a.name < b.name end)
    local y = -32
    for i, e in ipairs(list) do
        local r = p.rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p); r:SetHeight(38)
            r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
            r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); r.name:SetPoint("TOPLEFT", 8, -4); r.name:SetPoint("RIGHT", -8, 0); r.name:SetJustifyH("LEFT")
            r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); r.sub:SetPoint("BOTTOMLEFT", 8, 5); r.sub:SetJustifyH("LEFT")
            r.id = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); r.id:SetPoint("BOTTOMRIGHT", -8, 5)
            p.rows[i] = r
        end
        r:ClearAllPoints(); r:SetPoint("TOPLEFT", 8, y); r:SetPoint("RIGHT", -8, 0)
        r.bg:SetVertexColor(e.raid and 0.25 or 0.12, e.raid and 0.17 or 0.12, 0.05, i % 2 == 0 and 0.35 or 0.55)
        r.name:SetText((e.raid and "|cffffd100" or "|cffffffff") .. e.name .. "|r")
        r.sub:SetText((e.diff or ((e.size or "") .. "")) .. " · " .. string.format(T.RESET, SecondsToTime(e.reset, true)) .. (e.ext and (" · " .. T.EXTENDED) or ""))
        r.id:SetText("ID " .. tostring(e.id or "?"))
        y = y - 40
        Shown(r, y > -(p:GetHeight() - 64))
    end
    for i = #list + 1, #p.rows do p.rows[i]:Hide() end
    Shown(p.empty, #list == 0)
end

function S.Show(which)
    if not frame then Create() end
    if which then tab = which end
    if frame:IsShown() then S.Tab(tab) else frame:Show(); S.Tab(tab) end
end
function S.Toggle(which)
    if not frame then Create() end
    if frame:IsShown() and (not which or which == tab) then frame:Hide() return end
    S.Show(which)
end

-- la de Blizzard, a propósito (canales, o el botón «Ventana clásica»)
local classicOnce = false
local BLIZZ_TAB = { friends = 1, who = 2, guild = 3, group = 5 }
function S.OpenClassic(which)
    if frame then frame:Hide() end
    classicOnce = true
    if FriendsFrame:IsShown() then classicOnce = false end
    ShowUIPanel(FriendsFrame)
    local i = BLIZZ_TAB[which or "friends"]
    if i and _G["FriendsFrameTab" .. i] then _G["FriendsFrameTab" .. i]:Click() end
end
-- Eternal Reapers vive en la pestaña Hermandad de Blizzard: se abre esa y se pulsa su botón
function S.OpenReapers()
    S.OpenClassic("guild")
    if addon.After then
        addon:After(0.1, function()
            if not GuildFrame then return end
            for _, c in ipairs({ GuildFrame:GetChildren() }) do
                if c.GetText and c:GetText() == "Eternal Reapers" then c:Click() return end
            end
        end)
    end
end

-------------------------------------------------------------------------------
-- Sustituir la ventana de Blizzard (tecla O); los canales de chat siguen en la suya
-------------------------------------------------------------------------------
local OUR_TAB = { [1] = "friends", [2] = "who", [3] = "guild", [5] = "group" }
local function Hook()
    if not FriendsFrame or FriendsFrame._cenSocialHook then return end
    FriendsFrame._cenSocialHook = true
    FriendsFrame:HookScript("OnShow", function(f)
        if classicOnce then classicOnce = false return end
        if not enabled() then return end
        addon:After(0, function()
            if not FriendsFrame:IsShown() or InCombatLockdown() then return end
            local which = OUR_TAB[FriendsFrame.selectedTab or 1]
            if not which then return end           -- canales de chat: la de Blizzard
            local who = whoPending or which == "who"
            HideUIPanel(FriendsFrame)
            if who then S.Show("who") else S.Toggle(which) end
        end)
    end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function() Hook() end)

SLASH_CENTINELASOCIAL1 = "/social"
SlashCmdList.CENTINELASOCIAL = function(msg)
    msg = (msg or ""):lower()
    if msg:find("clas") then S.OpenClassic() else S.Toggle() end
end

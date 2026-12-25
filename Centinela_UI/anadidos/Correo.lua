--[[
    Centinela UI - Correo (ayudas sobre el buzón; la ventana y «Abrir todo» son de modules/mail.lua)
      * Agenda junto al destinatario, con buscador: favoritos (clic derecho), recientes, tus personajes de este reino,
        amigos y hermandad.
      * Al entrar al juego avisa si a alguno de tus personajes le va a caducar una carta con cosas dentro.
      * Después de enviar vuelve a poner el destinatario, para mandar varias cartas seguidas.
      * Enviar solo oro ya no obliga a escribir un asunto: se pone la cantidad.
      * Bandeja: cuánto oro y cuántos objetos quedan por recoger, y contra reembolso aparte.
      * Al pasar el ratón por una carta con varios objetos se ve la lista.
    Se apaga con cenMail = false en el perfil. Con Postal, la agenda y el resumen no salen (Postal ya los tiene).
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C then return end

C:AddLocale("esES", {
    ML_BOOK = "Agenda", ML_BOOK_HELP = "Elige el destinatario: favoritos, recientes, tus personajes, amigos y hermandad.",
    ML_FAV = "Favoritos", ML_FIND = "Buscar", ML_FAV_HELP = "Clic derecho: poner o quitar de favoritos",
    ML_EXPIRE = "%s tiene %d cartas con cosas dentro; la primera caduca en %d días.",
    ML_EXPIRE_NOW = "%s tiene cartas con cosas dentro que caducan HOY.",
    ML_RECENT = "Recientes", ML_MINE = "Mis personajes", ML_FRIENDS = "Amigos", ML_GUILD = "Hermandad (conectados)",
    ML_EMPTY = "Todavía no hay nadie", ML_LEFT = "Por recoger: %s", ML_ITEMS = "%d objetos", ML_COD = "%d contra reembolso",
    ML_NOMAIL = "No tienes correo", ML_PARCELS = "Adjuntos", ML_DROP = "clic derecho en un objeto de la bolsa",
    ML_SHIFT = "Mayús + clic: recoger todo sin abrir",
    ML_DONE = "Correo recogido: %s y %d objetos.", ML_FULL = "Bolsas llenas: quedan cosas en el buzón.",
    ML_OPEN_LEFT = "Clic: recoger todo", ML_OPEN_RIGHT = "Clic derecho: solo el oro",
})
C:AddLocale("enUS", {
    ML_BOOK = "Address book", ML_BOOK_HELP = "Pick the recipient: favourites, recent, your characters, friends and guild.",
    ML_FAV = "Favourites", ML_FIND = "Search", ML_FAV_HELP = "Right-click: add or remove favourite",
    ML_EXPIRE = "%s has %d letters with something inside; the first expires in %d days.",
    ML_EXPIRE_NOW = "%s has letters with something inside that expire TODAY.",
    ML_RECENT = "Recent", ML_MINE = "My characters", ML_FRIENDS = "Friends", ML_GUILD = "Guild (online)",
    ML_EMPTY = "Nobody yet", ML_LEFT = "To collect: %s", ML_ITEMS = "%d items", ML_COD = "%d cash on delivery",
    ML_NOMAIL = "You have no mail", ML_PARCELS = "Attachments", ML_DROP = "right-click an item in your bags",
    ML_SHIFT = "Shift-click: take everything without opening",
    ML_DONE = "Mail collected: %s and %d items.", ML_FULL = "Bags full: some mail is left.",
    ML_OPEN_LEFT = "Click: take everything", ML_OPEN_RIGHT = "Right-click: gold only",
})
local L = C.L
local WHITE = "Interface\\Buttons\\WHITE8X8"
local ROWS, ROW_H, RECENT = 16, 17, 10
local TOP = 34                      -- sitio del buscador en la agenda

local function profile() return addon.db and addon.db.profile end
local function enabled() local p = profile(); return not (p and p.cenMail == false) end
local function HasPostal() return _G.Postal ~= nil or IsAddOnLoaded("Postal") end

-- Personajes propios y destinatarios recientes: comunes a toda la cuenta, separados por reino
local function Book()
    local g = addon.db and addon.db.global
    if not g then return { chars = {}, recent = {}, fav = {}, due = {} } end
    if type(g.cenMailBook) ~= "table" then g.cenMailBook = {} end
    local realm = GetRealmName() or "?"
    local b = g.cenMailBook[realm]
    if type(b) ~= "table" then b = {}; g.cenMailBook[realm] = b end
    b.chars, b.recent, b.fav, b.due = b.chars or {}, b.recent or {}, b.fav or {}, b.due or {}
    return b
end

local function Remember(name)
    local list = Book().recent
    for i = #list, 1, -1 do if list[i]:lower() == name:lower() then tremove(list, i) end end
    tinsert(list, 1, name)
    while #list > RECENT do tremove(list) end
end

-------------------------------------------------------------------------------
-- Agenda
-------------------------------------------------------------------------------
local classFile = {}                -- nombre traducido de la clase -> clave
for _, t in ipairs({ LOCALIZED_CLASS_NAMES_MALE or {}, LOCALIZED_CLASS_NAMES_FEMALE or {} }) do
    for k, v in pairs(t) do classFile[v] = k end
end

local function Entries(want)
    local out, me = {}, UnitName("player")
    local function Section(title, all)
        local list = {}
        for _, e in ipairs(all) do if want == "" or e.name:lower():find(want, 1, true) then list[#list + 1] = e end end
        if #list == 0 then return end
        out[#out + 1] = { header = title }
        for _, e in ipairs(list) do out[#out + 1] = e end
    end
    local function Sorted(list) table.sort(list, function(a, b) return a.name < b.name end) return list end
    local book = Book()
    local list = {}
    for n, class in pairs(book.fav) do list[#list + 1] = { name = n, class = class ~= "" and class or nil } end
    Section(L.ML_FAV, Sorted(list))
    list = {}
    for _, n in ipairs(book.recent) do if n ~= me then list[#list + 1] = { name = n, class = book.chars[n] } end end
    Section(L.ML_RECENT, list)
    list = {}
    for n, class in pairs(book.chars) do if n ~= me then list[#list + 1] = { name = n, class = class } end end
    Section(L.ML_MINE, Sorted(list))
    list = {}
    for i = 1, GetNumFriends() do
        local n, _, class = GetFriendInfo(i)
        if n then list[#list + 1] = { name = n, class = classFile[class or ""] } end
    end
    Section(L.ML_FRIENDS, Sorted(list))
    list = {}
    if IsInGuild() then
        for i = 1, GetNumGuildMembers() do
            local n, _, _, _, _, _, _, _, online, _, class = GetGuildRosterInfo(i)
            if n and online and n ~= me then list[#list + 1] = { name = n, class = class } end
        end
    end
    Section(L.ML_GUILD, Sorted(list))
    if #out == 0 then out[1] = { header = L.ML_EMPTY } end
    return out
end

local pop
local function PaintBook()
    local max = math.max(0, #pop.list - ROWS)
    pop.offset = math.min(math.max(pop.offset, 0), max)
    for i = 1, ROWS do
        local row, e = pop.rows[i], pop.list[i + pop.offset]
        row.entry = e
        if not e then
            row:Hide()
        else
            if e.header then
                row.text:SetText(e.header); row.text:SetTextColor(1, 0.82, 0)
            else
                local c = RAID_CLASS_COLORS[e.class or ""]
                row.text:SetText("  " .. e.name)
                if c then row.text:SetTextColor(c.r, c.g, c.b) else row.text:SetTextColor(1, 1, 1) end
            end
            row:EnableMouse(not e.header)
            row:Show()
        end
    end
    pop:SetHeight(math.min(#pop.list, ROWS) * ROW_H + TOP + 12)
    if max > 0 then
        local track = ROWS * ROW_H
        pop.thumb:SetHeight(math.max(20, track * ROWS / #pop.list))
        pop.thumb:ClearAllPoints()
        pop.thumb:SetPoint("TOPRIGHT", -4, -TOP - (track - pop.thumb:GetHeight()) * pop.offset / max)
        pop.thumb:Show()
    else
        pop.thumb:Hide()
    end
end

local function BuildBook(anchor)
    pop = CreateFrame("Frame", "CentinelaMailBook", SendMailFrame)
    pop:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -4, -2)
    pop:SetWidth(200)
    pop:SetFrameStrata("DIALOG")
    pop:EnableMouse(true); pop:EnableMouseWheel(true)
    local FUI = addon.ForeverUI
    FUI.SkinMenuBackground(pop, "bg")
    pop.search = FUI.CreateSearchBox(pop, 166, L.ML_FIND)
    pop.search:SetPoint("TOPLEFT", 14, -10)
    pop.search:HookScript("OnTextChanged", function(self)
        if not pop.list then return end
        pop.list, pop.offset = Entries((self:GetText() or ""):lower()), 0
        PaintBook()
    end)
    pop.thumb = pop:CreateTexture(nil, "OVERLAY")
    pop.thumb:SetTexture(WHITE); pop.thumb:SetVertexColor(0.78, 0.64, 0.35, 0.8); pop.thumb:SetWidth(3)
    pop.rows = {}
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, pop)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", 10, -TOP - (i - 1) * ROW_H); row:SetPoint("RIGHT", -10, 0)
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 2, 0)
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetTexture(WHITE); hl:SetVertexColor(1, 0.82, 0.3, 0.16); hl:SetAllPoints()
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(L.ML_FAV_HELP, 0.8, 0.8, 0.8)
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:SetScript("OnClick", function(self, button)
            if not self.entry or self.entry.header then return end
            if button == "RightButton" then
                local fav, e = Book().fav, self.entry
                fav[e.name] = fav[e.name] == nil and (e.class or "") or nil
                pop.list = Entries((pop.search:GetText() or ""):lower())
                PaintBook()
                return
            end
            SendMailNameEditBox:SetText(self.entry.name)
            pop:Hide()
            if SendMailSubjectEditBox:GetText() == "" then SendMailSubjectEditBox:SetFocus() end
        end)
        pop.rows[i] = row
    end
    pop:SetScript("OnMouseWheel", function(self, delta) self.offset = self.offset - delta * 3; PaintBook() end)
    pop:Hide()
end

local function ToggleBook(anchor)
    if not pop then BuildBook(anchor) end
    if pop:IsShown() then pop:Hide() return end
    if ShowFriends then ShowFriends() end
    if IsInGuild() then GuildRoster() end
    pop.search:SetText("")
    pop.list, pop.offset = Entries(""), 0
    PaintBook()
    pop:Show()
end

local function BookButton()
    local b = addon.ForeverUI.CreateButton(SendMailFrame, L.ML_BOOK, 90, 22)
    b:SetPoint("LEFT", SendMailNameEditBox, "RIGHT", 12, 0)
    b:SetFrameLevel(SendMailNameEditBox:GetFrameLevel() + 2)
    b:SetScript("OnClick", ToggleBook)
    b:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L.ML_BOOK)
        GameTooltip:AddLine(L.ML_BOOK_HELP, 1, 1, 1, 1)
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
    SendMailFrame:HookScript("OnHide", function() if pop then pop:Hide() end end)
    SendMailNameEditBox:HookScript("OnEditFocusGained", function() if pop then pop:Hide() end end)
end

-------------------------------------------------------------------------------
-- Envío
-------------------------------------------------------------------------------
local function PlainMoney(c)
    local out = {}
    local g, s = math.floor(c / 10000), math.floor(c / 100) % 100
    if g > 0 then out[#out + 1] = GOLD_AMOUNT:format(g) end
    if s > 0 then out[#out + 1] = SILVER_AMOUNT:format(s) end
    if c % 100 > 0 then out[#out + 1] = COPPER_AMOUNT:format(c % 100) end
    return table.concat(out, " ")
end

local sentTo, lastTo, autoSubject
local function AutoSubject()
    local subject = SendMailSubjectEditBox:GetText()
    if subject ~= "" and subject ~= autoSubject then return end
    local copper = MoneyInputFrame_GetCopper(SendMailMoney) or 0
    local want = (copper > 0 and SendMailSendMoneyButton:GetChecked() and not GetSendMailItem(1)) and PlainMoney(copper) or ""
    if want == subject then return end
    if want == "" and subject == "" then return end
    autoSubject = want
    SendMailSubjectEditBox:SetText(want)
end

-------------------------------------------------------------------------------
-- Bandeja
-------------------------------------------------------------------------------
local summary
local function PaintSummary()
    if not summary then return end
    local gold, items, cod = 0, 0, 0
    for i = 1, (GetInboxNumItems() or 0) do
        local _, _, _, _, money, cost, _, count = GetInboxHeaderInfo(i)
        if (cost or 0) > 0 then cod = cod + 1 else gold, items = gold + (money or 0), items + (count or 0) end
    end
    local out = {}
    if gold > 0 then out[1] = GetCoinTextureString(gold) end
    if items > 0 then out[#out + 1] = L.ML_ITEMS:format(items) end
    if cod > 0 then out[#out + 1] = "|cffff8040" .. L.ML_COD:format(cod) .. "|r" end
    summary:SetText(#out > 0 and L.ML_LEFT:format(table.concat(out, "  ")) or "")
end

-- Lo que queda en el buzón de este personaje, para avisar desde los demás
local function NoteDue()
    local first, n
    for i = 1, (GetInboxNumItems() or 0) do
        local _, _, _, _, money, cost, days, count = GetInboxHeaderInfo(i)
        if ((money or 0) > 0 or (count or 0) > 0) and (cost or 0) == 0 and days then
            n = (n or 0) + 1
            if not first or days < first then first = days end
        end
    end
    Book().due[UnitName("player")] = first and { at = time() + math.floor(first * 86400), n = n } or nil
end

local function WarnDue()
    local due = Book().due
    for name, d in pairs(due) do
        local left = d.at - time()
        if left <= 0 then due[name] = nil
        elseif left < 86400 then C:Print(L.ML_EXPIRE_NOW:format(name))
        elseif left < 4 * 86400 then C:Print(L.ML_EXPIRE:format(name, d.n, math.floor(left / 86400))) end
    end
end

local function MailTip(self)
    if not self.index or not GameTooltip:IsOwned(self) then return end
    if (self.itemCount or 0) > 1 then
        for slot = 1, ATTACHMENTS_MAX_RECEIVE do
            local name, _, n, quality = GetInboxItem(self.index, slot)
            if name then
                local r, g, b = GetItemQualityColor(quality or 1)
                GameTooltip:AddLine((n or 1) > 1 and (name .. " x" .. n) or name, r, g, b)
            end
        end
    end
    if not self.cod and (self.money or (self.itemCount or 0) > 0) then GameTooltip:AddLine(L.ML_SHIFT, 0.6, 0.6, 0.6) end
    GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        if not enabled() or not SendMailFrame or not addon.ForeverUI then return end
        Book().chars[UnitName("player")] = select(2, UnitClass("player"))
        hooksecurefunc("SendMail", function(to) sentTo = to end)
        -- Blizzard guarda su propia referencia a SendMailFrame_CanSend: se escucha a las casillas del dinero
        for _, n in ipairs({ "Gold", "Silver", "Copper" }) do
            local box = _G["SendMailMoney" .. n]
            if box then box:HookScript("OnTextChanged", AutoSubject) end
        end
        hooksecurefunc("SendMailRadioButton_OnClick", AutoSubject)
        SendMailSubjectEditBox:HookScript("OnEditFocusLost", AutoSubject)
        hooksecurefunc("InboxFrameItem_OnEnter", MailTip)
        if not HasPostal() then
            BookButton()
            summary = InboxFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            summary:SetPoint("TOP", InboxFrame, "TOP", 20, -41)
            hooksecurefunc("InboxFrame_Update", PaintSummary)
        end
        self:RegisterEvent("MAIL_SEND_SUCCESS")
        self:RegisterEvent("MAIL_CLOSED")
        self:RegisterEvent("MAIL_INBOX_UPDATE")
        addon:After(8, WarnDue)
    elseif event == "MAIL_INBOX_UPDATE" then
        NoteDue()
    elseif event == "MAIL_SEND_SUCCESS" then
        if not sentTo or sentTo == "" then return end
        Remember(sentTo)
        lastTo, sentTo, autoSubject = sentTo, nil, nil
        -- Blizzard vacía el formulario con este mismo evento: se repone justo después
        addon:After(0.1, function()
            if lastTo and SendMailFrame:IsVisible() and SendMailNameEditBox:GetText() == "" then
                SendMailNameEditBox:SetText(lastTo)
                SendMailNameEditBox:ClearFocus()
            end
        end)
    else
        lastTo, sentTo = nil, nil
    end
end)

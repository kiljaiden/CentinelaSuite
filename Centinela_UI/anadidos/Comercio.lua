--[[
    Centinela UI - Comercio (ventana de intercambio de Blizzard, mejorada)
      * Quién es: nombre con color de clase, nivel, hermandad y si es amigo, de tu hermandad, de tu grupo o desconocido.
      * Objetos con color y borde de calidad.
      * Aviso grande y sonido si la otra persona quita o cambia algo, o baja el oro, después de haberlo puesto.
      * Aviso si no te caben sus objetos en las bolsas.
      * Botones para sumar oro a tu oferta sin escribirlo.
      * Al terminar, resumen en el chat; «Historial» o /comercios abren la lista con buscador y el total de oro.
      * Diseño DragonflightUI (no con ElvUI): dos columnas iguales con tarjeta de cada persona, oro, objetos y casilla 7;
        las columnas se iluminan en verde al aceptar. Los botones de oro y el historial van dentro de la ventana.
    Se apaga con cenTrade = false en el perfil.
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C then return end
local Skin = addon.CenSkins
local FUI = addon.ForeverUI
local R = addon.CenRetail

C:AddLocale("esES", {
    TR_FRIEND = "Amigo", TR_GUILD = "Tu hermandad", TR_GROUP = "Tu grupo", TR_UNKNOWN = "Desconocido",
    TR_CHANGED = "¡Ha cambiado la oferta!", TR_BAGS = "Te faltan huecos en las bolsas", TR_FREE = "Huecos libres: %d",
    TR_DONE = "Comercio con %s. Das: %s. Recibes: %s.", TR_NOTHING = "nada", TR_LEVEL = "Nv. %s",
    TR_EMPTY = "Todavía no hay comercios guardados.", TR_ENCHANT = "encantamiento: %s", TR_LOG = "Historial",
    TR_LIST = "Historial de comercios", TR_GIVE = "Das", TR_GET = "Recibes", TR_TOTAL = "Oro entregado %s     Oro recibido %s",
    TR_ROWTIP = "Clic: escribir este comercio en tu chat", TR_SEARCH = "Nombre u objeto", TR_ADD = "Añadir %d de oro a tu oferta",
    TR_POOR = "No tienes tanto oro.", TR_TITLE = "Comercio", TR_MINE = "Tu oro", TR_HIS = "Su oro",
})
C:AddLocale("enUS", {
    TR_FRIEND = "Friend", TR_GUILD = "Your guild", TR_GROUP = "Your group", TR_UNKNOWN = "Stranger",
    TR_CHANGED = "The offer has changed!", TR_BAGS = "Not enough bag space", TR_FREE = "Free slots: %d",
    TR_DONE = "Trade with %s. You give: %s. You get: %s.", TR_NOTHING = "nothing", TR_LEVEL = "Lv. %s",
    TR_EMPTY = "No trades saved yet.", TR_ENCHANT = "enchant: %s", TR_LOG = "History",
    TR_LIST = "Trade history", TR_GIVE = "You give", TR_GET = "You get", TR_TOTAL = "Gold given %s     Gold received %s",
    TR_ROWTIP = "Click: print this trade in your chat", TR_SEARCH = "Name or item", TR_ADD = "Add %d gold to your offer",
    TR_POOR = "You do not have that much gold.", TR_TITLE = "Trade", TR_MINE = "Your gold", TR_HIS = "Their gold",
})
local L = C.L
local WHITE = "Interface\\Buttons\\WHITE8X8"
local KEEP = 60                     -- comercios guardados por perfil

local function profile() return addon.db and addon.db.profile end
local function enabled() local p = profile(); return not (p and p.cenTrade == false) end

local T = { items = {}, money = 0 }

-------------------------------------------------------------------------------
-- Calidad
-------------------------------------------------------------------------------
local function Border(button, quality)
    local b = button._cenQuality
    if not b then
        b = button:CreateTexture(nil, "OVERLAY")
        b:SetTexture(addon._dir .. "Mail\\whiteiconframe")
        b:SetAllPoints()
        button._cenQuality = b
    end
    if quality and quality > 1 then
        local r, g, bl = GetItemQualityColor(quality)
        b:SetVertexColor(r, g, bl)
        b:Show()
    else
        b:Hide()
    end
end

local function PaintItem(side, id)
    local link, quality
    if side == "Recipient" then
        link = GetTradeTargetItemLink(id)
        quality = select(4, GetTradeTargetItemInfo(id))
    else
        link = GetTradePlayerItemLink(id)
    end
    if link then quality = select(3, GetItemInfo(link)) or quality else quality = nil end
    local button = _G["Trade" .. side .. "Item" .. id .. "ItemButton"]
    local text = _G["Trade" .. side .. "Item" .. id .. "Name"]
    if button then Border(button, quality) end
    local plate = T.plates and T.plates[side .. id]
    if plate then if link then plate:Tint(1, 1, 1) else plate:Tint(0.5, 0.5, 0.5) end end
    if text then
        local r, g, b = 1, 0.82, 0
        if quality then r, g, b = GetItemQualityColor(quality) end
        text:SetTextColor(r, g, b)
    end
end

-------------------------------------------------------------------------------
-- Quién es
-------------------------------------------------------------------------------
local function Relation(name)
    for i = 1, GetNumFriends() do if GetFriendInfo(i) == name then return L.TR_FRIEND, 0.4, 1, 0.4 end end
    local guild = GetGuildInfo("player")
    if guild and GetGuildInfo("NPC") == guild then return L.TR_GUILD, 0.4, 1, 0.4 end
    if UnitInParty(name) or UnitInRaid(name) then return L.TR_GROUP, 0.5, 0.75, 1 end
    return L.TR_UNKNOWN, 1, 0.6, 0.2
end

local function ClassColor(unit, text)
    local c = RAID_CLASS_COLORS[select(2, UnitClass(unit)) or ""]
    if c then text:SetTextColor(c.r, c.g, c.b) else text:SetTextColor(1, 0.82, 0) end
end

local function FreeSlots()
    local n = 0
    for bag = 0, 4 do
        local free, family = GetContainerNumFreeSlots(bag)
        if free and (family or 0) == 0 then n = n + free end
    end
    return n
end

local function PaintSpace()
    local give, get = 0, 0
    for i = 1, 6 do
        if GetTradePlayerItemLink(i) then give = give + 1 end
        if GetTradeTargetItemLink(i) then get = get + 1 end
    end
    local free = FreeSlots()
    if get > free + give then
        T.space:SetText("|cffff4040" .. L.TR_BAGS .. "|r")
    else
        T.space:SetText("|cff909090" .. L.TR_FREE:format(free) .. "|r")
    end
end

local function PaintWho()
    local name = UnitName("NPC")
    if not name then return end
    ClassColor("player", TradeFramePlayerNameText)
    ClassColor("NPC", TradeFrameRecipientNameText)
    for text, unit in pairs({ [T.info] = "NPC", [T.me] = "player" }) do
        local level, guild = UnitLevel(unit) or 0, GetGuildInfo(unit)
        text:SetText(L.TR_LEVEL:format(level > 0 and level or "??") .. (guild and (" |cff40c040<" .. guild .. ">|r") or ""))
    end
    local rel, r, g, b = Relation(name)
    T.rel:SetText(rel); T.rel:SetTextColor(r, g, b)
end

-------------------------------------------------------------------------------
-- Cambios en la oferta
-------------------------------------------------------------------------------
local function Warn()
    T.warn.t = 5
    T.warn:Show()
    PlaySound("RaidWarning")
end

local function ItemKey(id)
    local link = GetTradeTargetItemLink(id)
    if not link then return nil end
    return link .. "x" .. (select(3, GetTradeTargetItemInfo(id)) or 1)
end

local function CheckItem(id)
    if id == 7 then return end
    local old, now = T.items[id], ItemKey(id)
    T.items[id] = now
    if old and now ~= old then Warn() end
end

local function CheckMoney()
    local now = GetTargetTradeMoney() or 0
    if now < T.money then Warn() end
    T.money = now
end

-------------------------------------------------------------------------------
-- Resumen y lista
-------------------------------------------------------------------------------
local function Money(c) return GetCoinTextureString and GetCoinTextureString(c) or tostring(c) end

local function Side(linkFn, infoFn, money, enchantIndex)
    local out = {}
    if money > 0 then out[1] = Money(money) end
    for i = 1, 6 do
        local link = linkFn(i)
        if link then
            local n = select(3, infoFn(i)) or 1
            out[#out + 1] = link .. (n > 1 and ("x" .. n) or "")
        end
    end
    -- la 7.ª casilla no cambia de manos: solo interesa si se encanta
    local ench = select(enchantIndex, infoFn(7))
    if ench and ench ~= "" then out[#out + 1] = L.TR_ENCHANT:format(ench) end
    return #out > 0 and table.concat(out, ", ") or L.TR_NOTHING
end

-- Se guarda con cada aceptación: cualquier cambio posterior la anula, así que lo último guardado es lo que se entrega
local function Snapshot()
    T.deal = {
        who = UnitName("NPC") or T.name or "?",
        me = UnitName("player"),
        class = select(2, UnitClass("NPC")),
        gold = { GetPlayerTradeMoney() or 0, GetTargetTradeMoney() or 0 },
        when = date("%d/%m %H:%M"),
        give = Side(GetTradePlayerItemLink, GetTradePlayerItemInfo, GetPlayerTradeMoney() or 0, 5),
        get = Side(GetTradeTargetItemLink, GetTradeTargetItemInfo, GetTargetTradeMoney() or 0, 6),
    }
end

local function Finish()
    local d = T.deal
    T.deal = nil
    if not d then return end
    C:Print(L.TR_DONE:format(d.who, d.give, d.get))
    local p = profile()
    if not p then return end
    if type(p.cenTradeLog) ~= "table" then p.cenTradeLog = {} end
    tinsert(p.cenTradeLog, 1, d)
    while #p.cenTradeLog > KEEP do tremove(p.cenTradeLog) end
end

-- Ventana del historial: buscador, rueda para bajar y total de oro de lo que se ve
local ROWS, ROW_H = 8, 42
local log

local function Find()
    local p = profile()
    local want, out = (log.search:GetText() or ""):lower(), {}
    local gave, got = 0, 0
    for _, d in ipairs(p and type(p.cenTradeLog) == "table" and p.cenTradeLog or {}) do
        if want == "" or (d.who .. " " .. d.give .. " " .. d.get):lower():find(want, 1, true) then
            out[#out + 1] = d
            if d.gold then gave, got = gave + d.gold[1], got + d.gold[2] end
        end
    end
    log.list = out
    log.total:SetText(L.TR_TOTAL:format(Money(gave), Money(got)))
end

local function PaintLog()
    log.offset = math.max(0, math.min(log.offset, #log.list - ROWS))
    for i, row in ipairs(log.rows) do
        local d = log.list[i + log.offset]
        row.deal = d
        if d then
            local c = RAID_CLASS_COLORS[d.class or ""]
            row.who:SetText(d.who)
            if c then row.who:SetTextColor(c.r, c.g, c.b) else row.who:SetTextColor(1, 0.82, 0) end
            row.when:SetText(d.when .. "  " .. d.me)
            row.give:SetText("|cffff8060" .. L.TR_GIVE .. ":|r " .. d.give)
            row.get:SetText("|cff60ff80" .. L.TR_GET .. ":|r " .. d.get)
            row:Show()
        else
            row:Hide()
        end
    end
    if #log.list == 0 then log.none:Show() else log.none:Hide() end
end

local function BuildLog()
    log = CreateFrame("Frame", "CentinelaTradeLog", UIParent)
    log:SetFrameStrata("MEDIUM"); log:SetToplevel(true); log:EnableMouse(true); log:EnableMouseWheel(true)
    log:Hide()
    R.Chrome(log, { width = 460, height = 432, title = L.TR_LIST, plain = true })
    R.Movable(log, "cenTradeLogPos", 420, -140)
    R.Escape(log)
    log.search = FUI.CreateSearchBox(log, 180, L.TR_SEARCH)
    log.search:SetPoint("TOPRIGHT", -14, -30)
    log.search:HookScript("OnTextChanged", function()
        if not log.rows then return end
        log.offset = 0; Find(); PaintLog()
    end)
    local inset = R.Inset(log, 6, -58, -6, 30)
    log.none = inset:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    log.none:SetPoint("CENTER"); log.none:SetText(L.TR_EMPTY)
    log.total = log:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    log.total:SetPoint("BOTTOM", 0, 12)
    local rows = {}
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, inset)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", 4, -3 - (i - 1) * ROW_H); row:SetPoint("RIGHT", -4, 0)
        if i % 2 == 0 then
            local s = row:CreateTexture(nil, "BACKGROUND")
            s:SetTexture(WHITE); s:SetVertexColor(1, 1, 1, 0.04); s:SetAllPoints()
        end
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight"); hl:SetBlendMode("ADD"); hl:SetAllPoints()
        local function T2(font, x, y, w, side)
            local t = row:CreateFontString(nil, "OVERLAY", font)
            t:SetPoint("TOPLEFT", x, y); t:SetWidth(w); t:SetHeight(12); t:SetJustifyH(side)
            return t
        end
        row.who = T2("GameFontNormal", 8, -3, 200, "LEFT")
        row.when = T2("GameFontDisableSmall", 228, -3, 200, "RIGHT")
        row.give = T2("GameFontHighlightSmall", 8, -16, 424, "LEFT")
        row.get = T2("GameFontHighlightSmall", 8, -28, 424, "LEFT")
        row:SetScript("OnEnter", function(self)
            local d = self.deal
            if not d then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(d.who)
            GameTooltip:AddLine(L.TR_GIVE .. ": " .. d.give, 1, 1, 1, 1)
            GameTooltip:AddLine(L.TR_GET .. ": " .. d.get, 1, 1, 1, 1)
            GameTooltip:AddLine(L.TR_ROWTIP, 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:SetScript("OnClick", function(self)
            local d = self.deal
            if d then DEFAULT_CHAT_FRAME:AddMessage("|cff909090" .. d.when .. " " .. d.me .. "|r  " .. L.TR_DONE:format(d.who, d.give, d.get)) end
        end)
        rows[i] = row
    end
    log.rows, log.offset = rows, 0
    log:SetScript("OnMouseWheel", function(_, delta) log.offset = log.offset - delta; PaintLog() end)
end

local function ToggleLog()
    if not R then C:Print(L.TR_EMPTY) return end
    if not log then BuildLog() end
    if log:IsShown() then log:Hide() return end
    log:Place()
    log.offset = 0
    Find(); PaintLog()
    log:Show()
end

SLASH_CENTINELATRADES1 = "/comercios"
SLASH_CENTINELATRADES2 = "/trades"
SlashCmdList.CENTINELATRADES = ToggleLog

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local function Text(font, anchor, x, y, width)
    local t = TradeFrame:CreateFontString(nil, "OVERLAY", font)
    t:SetPoint("TOPLEFT", TradeFrame, "TOPLEFT", x, y)
    t:SetWidth(width); t:SetHeight(12)
    t:SetJustifyH(anchor)
    return t
end

-- Dos columnas iguales: la tuya empieza en x = 8 y la otra en x = 234. Todo se mide desde la esquina de arriba a la izquierda
local TW, TH, COL = 464, 486, 222
local LEFT, RIGHT = 8, 234

local function Put(region, x, y, w, h)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", TradeFrame, "TOPLEFT", x, y)
    if w then region:SetWidth(w) end
    if h then region:SetHeight(h) end
end

-- Al aceptar, la columna se ilumina (Blizzard enseña y esconde estos marcos) y sale la marca junto al nombre
local function Accept(hl, x, y, h, check)
    for _, n in ipairs({ "Top", "Bottom", "Middle" }) do Skin.Neuter(_G[hl:GetName() .. n]) end
    Put(hl, x + 2, y - 2, COL - 4, h - 4)
    hl:SetFrameLevel(TradeFrame:GetFrameLevel())
    hl:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    hl:SetBackdropColor(0.1, 0.8, 0.2, 0.12)
    hl:SetBackdropBorderColor(0.3, 1, 0.4, 0.7)
    if check then
        local t = hl:CreateTexture(nil, "OVERLAY")
        t:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        t:SetWidth(22); t:SetHeight(22)
        t:SetPoint("TOPLEFT", TradeFrame, "TOPLEFT", x + COL - 30, -30)
    end
end

local function Dress()
    local f = TradeFrame
    if f:GetFrameLevel() < 6 then f:SetFrameLevel(6) end
    Skin.Sweep(f, { "ui%-tradeframe%-topleft", "ui%-tradeframe%-topright", "ui%-tradeframe%-botleft", "ui%-tradeframe%-botright" })
    f:SetWidth(TW); f:SetHeight(TH)
    f:SetHitRectInsets(0, 0, 0, 0)
    f:SetAttribute("UIPanelLayout-xoffset", 6)

    local back = CreateFrame("Frame", nil, f)
    back._cenOwn = true
    back:SetAllPoints()
    local low = f:GetFrameLevel() - 3
    back:SetFrameLevel(low)
    R.Chrome(back, { noClose = true, plain = true, title = L.TR_TITLE })
    back.TitleBar:SetFrameLevel(low + 1)
    f._cenBack = back

    T.plates = {}
    for _, side in ipairs({
        { key = "Player", x = LEFT, portrait = TradeFramePlayerPortrait, name = TradeFramePlayerNameText, info = T.me,
          extra = T.space, money = L.TR_MINE, enchant = TradeFramePlayerEnchantText },
        { key = "Recipient", x = RIGHT, portrait = TradeFrameRecipientPortrait, name = TradeFrameRecipientNameText, info = T.info,
          extra = T.rel, money = L.TR_HIS, enchant = TradeFrameRecipientEnchantText },
    }) do
        local x = side.x
        -- quién
        local who = CreateFrame("Frame", nil, f)
        who._cenOwn = true
        who:SetFrameLevel(low + 1)
        Put(who, x, -25, COL, 56)
        R.Card(who, 12)
        Put(side.portrait, x + 10, -32, 42, 42)
        R.Ring(f, side.portrait)
        side.name:SetJustifyH("LEFT")
        Put(side.name, x + 64, -32, 126, 14)
        Put(side.info, x + 64, -47, 150, 12)
        Put(side.extra, x + 64, -61, 150, 12)
        -- oro
        local gold = CreateFrame("Frame", nil, f)
        gold._cenOwn = true
        gold:SetFrameLevel(low + 1)
        Put(gold, x, -83, COL, 25)
        R.Card(gold, 8):Tint(0.7, 0.7, 0.7)
        local label = gold:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("LEFT", 10, 0); label:SetText(side.money)
        -- objetos
        for _, box in ipairs({ { -110, 252 }, { -364, 62 } }) do
            local inset = R.Inset(f, 0, 0, 0, 0, low + 1)
            inset._cenOwn = true
            inset:ClearAllPoints()
            inset:SetPoint("TOPLEFT", f, "TOPLEFT", x, box[1]); inset:SetPoint("BOTTOMRIGHT", f, "TOPLEFT", x + COL, box[1] - box[2])
        end
        Put(side.enchant, x + 7, -369)
        for i = 1, 7 do
            local n = "Trade" .. side.key .. "Item" .. i
            local item, text = _G[n], _G[n .. "Name"]
            Skin.Sweep(item, { "ui%-questitemnameframe" })
            Put(item, x + 6, i == 7 and -383 or (-115 - (i - 1) * 41), COL - 12, 37)
            local plate = R.Card(item, 9, 41, 0, 0, 0)
            plate:Tint(0.5, 0.5, 0.5)
            T.plates[side.key .. i] = plate
            text:SetDrawLayer("OVERLAY")
            text:ClearAllPoints()
            text:SetPoint("LEFT", item, "LEFT", 50, 0)
            text:SetWidth(COL - 70); text:SetHeight(30)
        end
        Accept(_G["TradeHighlight" .. side.key], x, -110, 252, true)
        Accept(_G["TradeHighlight" .. side.key .. "Enchant"], x, -364, 62)
    end
    Put(TradePlayerInputMoneyFrame, LEFT + 66, -86)
    TradeRecipientMoneyFrame:ClearAllPoints()
    TradeRecipientMoneyFrame:SetPoint("RIGHT", f, "TOPLEFT", RIGHT + COL + 3, -95)

    Skin.Close(f, TradeFrameCloseButton, 1, 0)
    Skin.Controls(f)
    Put(TradeFrameTradeButton, RIGHT, -455, 110, 24)
    Put(TradeFrameCancelButton, RIGHT + 112, -455, 110, 24)
    Put(T.strip, LEFT, -429, TW - 16, 24)
    T.log:SetWidth(COL)
    T.warn:ClearAllPoints(); T.warn:SetPoint("BOTTOM", f, "TOP", 0, 18)
    T.dressed = true
end

-- «Anunciar comercio» de RaidRoll se cuelga de la casilla 7: aquí tiene su sitio, a la izquierda de Comerciar
local function Seat()
    local cb = T.dressed and _G.RaidRollTradeAnnounceCheckbox
    if cb then Put(cb, LEFT, -455) end
end

-- Tira de abajo: sumar oro y abrir el historial
local function AddGold(gold)
    local now = GetPlayerTradeMoney() + gold * 10000
    if now > GetMoney() then C:Print(L.TR_POOR) return end
    MoneyInputFrame_SetCopper(TradePlayerInputMoneyFrame, now)
    SetTradeMoney(now)
end

local function Strip()
    local s = CreateFrame("Frame", nil, TradeFrame)
    s._cenOwn = true
    s:SetPoint("TOPLEFT", TradeFrame, "BOTTOMLEFT", 14, 44)
    s:SetWidth(338); s:SetHeight(26)
    local x = 0
    for _, gold in ipairs({ 50, 100, 500, 1000 }) do
        local b = FUI.CreateButton(s, "+" .. gold, 54, 22)
        b:SetPoint("LEFT", x, 0)
        b:SetScript("OnClick", function() AddGold(gold) end)
        b:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); GameTooltip:SetText(L.TR_ADD:format(gold))
        end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        x = x + 56
    end
    local h = FUI.CreateButton(s, L.TR_LOG, 100, 22)
    h:SetPoint("RIGHT", 0, 0)
    h:SetScript("OnClick", ToggleLog)
    T.strip, T.log = s, h
end

local function Setup()
    if T.ready or not enabled() or not TradeFrame then return end
    T.ready = true
    T.space = Text("GameFontNormalSmall", "LEFT", 75, -34, 105)
    T.info = Text("GameFontHighlightSmall", "LEFT", 245, -32, 106)
    T.rel = Text("GameFontNormalSmall", "LEFT", 245, -46, 106)
    T.me = Text("GameFontHighlightSmall", "LEFT", 75, -46, 105)

    local w = CreateFrame("Frame", nil, TradeFrame)
    w._cenOwn = true
    w:SetPoint("BOTTOM", TradeFrame, "TOP", -8, -10)
    w:SetWidth(300); w:SetHeight(26)
    w:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    w:SetBackdropColor(0.35, 0.02, 0.02, 0.95)
    w:SetBackdropBorderColor(1, 0.3, 0.2, 1)
    local t = w:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    t:SetPoint("CENTER"); t:SetText(L.TR_CHANGED); t:SetTextColor(1, 0.85, 0.3)
    w:Hide()
    w:SetScript("OnUpdate", function(self, el)
        self.t = self.t - el
        if self.t <= 0 then self:Hide() return end
        self:SetAlpha(self.t < 1 and self.t or (0.75 + 0.25 * math.cos(self.t * 8)))
    end)
    T.warn = w

    hooksecurefunc("TradeFrame_UpdatePlayerItem", function(id) PaintItem("Player", id) end)
    hooksecurefunc("TradeFrame_UpdateTargetItem", function(id) PaintItem("Recipient", id) end)

    if FUI and R then Strip() end
    if Skin and R and FUI and not IsAddOnLoaded("ElvUI") and not (profile() and profile().cenSkins == false) then
        local ok, err = pcall(Dress)
        if not ok then geterrorhandler()(err) end
    end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "TRADE_SHOW", "TRADE_UPDATE", "TRADE_TARGET_ITEM_CHANGED", "TRADE_PLAYER_ITEM_CHANGED",
                     "TRADE_MONEY_CHANGED", "TRADE_ACCEPT_UPDATE", "UI_INFO_MESSAGE", "BAG_UPDATE" }) do ev:RegisterEvent(e) end
ev:SetScript("OnEvent", function(_, event, a, b)
    if event == "PLAYER_LOGIN" then Setup() return end
    if not T.ready then return end
    if event == "UI_INFO_MESSAGE" then
        if a == ERR_TRADE_COMPLETE then Finish() end
        return
    end
    if event == "TRADE_SHOW" then
        wipe(T.items)
        T.money, T.deal, T.name = 0, nil, UnitName("NPC")
        T.warn:Hide()
        PaintWho()
        Seat()
        addon:After(0.1, Seat)                      -- RaidRoll la crea con este mismo evento
    elseif not TradeFrame:IsShown() then
        return
    elseif event == "TRADE_TARGET_ITEM_CHANGED" then
        CheckItem(a)
    elseif event == "TRADE_MONEY_CHANGED" then
        CheckMoney()
    elseif event == "TRADE_ACCEPT_UPDATE" then
        if a == 1 or b == 1 then Snapshot() end
        return
    end
    PaintSpace()
end)

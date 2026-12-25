--[[
    Centinela UI - Inspección (ventana propia con el diseño DragonflightUI)
      * No usa la ventana de Blizzard: nada ajeno la cierra. Solo se cierra con su botón o con Esc.
      * Todo se dibuja desde una FICHA guardada. Si la persona se va, cambias de objetivo u otro accesorio inspecciona a
        alguien, la ficha sigue igual. Si vuelve a estar cerca, se puede actualizar.
      * Personaje: equipo con nivel de cada objeto, lo que falta por encantar o engarzar, modelo girable y totales.
      * Talentos: los tres árboles y la doble especialización.   * Comparar: su equipo contra el tuyo, pieza a pieza.
      * JcJ: honor y equipos de arena.   * Recientes: vuelve a abrir a los últimos que miraste en esta sesión.
    Se apaga con cenInspect = false en el perfil (vuelve la de Blizzard).
    Creado por Don Arequipa - Líder de la Comunidad Wargames
]]
local addon = Centinela_UI
local C = Centinela
if not addon or not C then return end
local FUI = addon.ForeverUI
local R = addon.CenRetail
if not FUI or not R then return end

C:AddLocale("esES", {
    INS_TITLE = "Inspección", INS_LIVE = "Al día", INS_SAVED = "Ficha guardada", INS_WAIT = "Leyendo el equipo...", INS_WAIT2 = "Leyendo talentos y gemas...",
    INS_NOGUILD = "Sin hermandad", INS_ILVL = "Nivel de objeto", INS_NOENCH = "Sin encantar", INS_NOGEM = "Huecos sin gema",
    INS_OK = "Todo encantado y con gemas", INS_WHISPER = "Susurrar", INS_INVITE = "Invitar", INS_TRY = "Probador",
    INS_ACH = "Logros", INS_CHECK = "Revisión", INS_FAR = "No se puede inspeccionar a %s: acércate más (unos 28 m).",
    INS_GEAR = "Personaje", INS_TALENTS = "Talentos", INS_COMPARE = "Comparar", INS_PVP = "JcJ",
    INS_STATS = "Suma del equipo (sin gemas)", INS_RECENT = "Recientes", INS_UPDATE = "Actualizar",
    INS_MAIN = "activa", INS_YOU = "Tú", INS_EMPTY = "vacío", INS_NODATA = "Todavía no hay datos",
    INS_TODAY = "Hoy", INS_YESTERDAY = "Ayer", INS_LIFE = "Total", INS_KILLS = "%d muertes", INS_HONOR = "%d de honor",
    INS_ARENA = "Arena %d contra %d", INS_TEAM = "%s  ·  índice %d  ·  %d de %d ganadas",
    INS_MINE = "Índice personal %d  ·  %d partidas", INS_NOTEAM = "Sin equipo",
    INS_MODEL = "Arrastra para girar, rueda para acercar",
})
C:AddLocale("enUS", {
    INS_TITLE = "Inspect", INS_LIVE = "Up to date", INS_SAVED = "Saved record", INS_WAIT = "Reading gear...", INS_WAIT2 = "Reading talents and gems...",
    INS_NOGUILD = "No guild", INS_ILVL = "Item level", INS_NOENCH = "Not enchanted", INS_NOGEM = "Empty sockets",
    INS_OK = "Fully enchanted and gemmed", INS_WHISPER = "Whisper", INS_INVITE = "Invite", INS_TRY = "Try on",
    INS_ACH = "Achievements", INS_CHECK = "Check", INS_FAR = "Cannot inspect %s: move closer (about 28 yd).",
    INS_GEAR = "Character", INS_TALENTS = "Talents", INS_COMPARE = "Compare", INS_PVP = "PvP",
    INS_STATS = "Gear totals (no gems)", INS_RECENT = "Recent", INS_UPDATE = "Update",
    INS_MAIN = "active", INS_YOU = "You", INS_EMPTY = "empty", INS_NODATA = "No data yet",
    INS_TODAY = "Today", INS_YESTERDAY = "Yesterday", INS_LIFE = "Lifetime", INS_KILLS = "%d kills", INS_HONOR = "%d honor",
    INS_ARENA = "Arena %dv%d", INS_TEAM = "%s  ·  rating %d  ·  %d of %d won",
    INS_MINE = "Personal rating %d  ·  %d games", INS_NOTEAM = "No team",
    INS_MODEL = "Drag to turn, wheel to zoom",
})
local L = C.L
local DIR = addon._dir
local W, H = 568, 424
local KEEP = 12                     -- fichas por sesión

local S                             -- ficha que se está viendo
local cards = {}                    -- fichas de la sesión, la más reciente primero
local win

local function enabled() local p = addon.db and addon.db.profile; return not (p and p.cenInspect == false) end

local function Hex(class)
    local c = RAID_CLASS_COLORS[class or ""]
    return c and ("|cff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
end

-- La usa el menú de jugador: lo último que se sabe de alguien
function addon:InspectCard(name)
    for _, c in ipairs(cards) do if c.name == name and c.done then return c end end
end

-------------------------------------------------------------------------------
-- La persona
-------------------------------------------------------------------------------
local function Is(unit) return S and UnitExists(unit) and UnitGUID(unit) == S.guid end

local function FindUnit()
    if not S then return end
    if S.unit and Is(S.unit) then return S.unit end
    for _, u in ipairs({ "target", "focus", "mouseover" }) do if Is(u) then return u end end
    for i = 1, GetNumRaidMembers() do if Is("raid" .. i) then return "raid" .. i end end
    for i = 1, GetNumPartyMembers() do if Is("party" .. i) then return "party" .. i end end
end

-------------------------------------------------------------------------------
-- Leer
-------------------------------------------------------------------------------
-- Orden de la ventana de personaje: 8 a la izquierda, 8 a la derecha y 3 armas
local SLOTS = { { 1, "HeadSlot" }, { 2, "NeckSlot" }, { 3, "ShoulderSlot" }, { 15, "BackSlot" }, { 5, "ChestSlot" },
                { 4, "ShirtSlot" }, { 19, "TabardSlot" }, { 9, "WristSlot" }, { 10, "HandsSlot" }, { 6, "WaistSlot" },
                { 7, "LegsSlot" }, { 8, "FeetSlot" }, { 11, "Finger0Slot" }, { 12, "Finger1Slot" }, { 13, "Trinket0Slot" },
                { 14, "Trinket1Slot" }, { 16, "MainHandSlot" }, { 17, "SecondaryHandSlot" }, { 18, "RangedSlot" } }
local ENCHANT = { [1] = true, [3] = true, [15] = true, [5] = true, [9] = true, [10] = true, [7] = true, [8] = true,
                  [16] = true, [17] = true }
local empties = {}
for _, s in ipairs(SLOTS) do empties[s[1]] = select(2, GetInventorySlotInfo(s[2])) end

local function SlotName(i) return _G[strupper(SLOTS[i][2])] or SLOTS[i][2] end

local function Sockets(link)
    local total, filled = 0, 0
    for k, v in pairs(GetItemStats("item:" .. (link:match("item:(%d+)") or 0)) or {}) do
        if type(k) == "string" and k:find("EMPTY_SOCKET", 1, true) then total = total + v end
    end
    for _, g in ipairs({ link:match("item:%d+:%-?%d+:(%-?%d+):(%-?%d+):(%-?%d+):(%-?%d+)") }) do
        if g ~= "0" then filled = filled + 1 end
    end
    return math.max(0, total - filled)
end

-- sure = el servidor ya ha contestado: antes de eso los enlaces llegan sin gemas y parecería que faltan
local function Review(c, sure)
    c.missing, c.sockets, c.flaws, c.stats = {}, 0, {}, {}
    local high = sure and ((c.level or 0) < 1 or c.level >= 70)
    local sum = {}
    for i, s in ipairs(SLOTS) do
        local link = c.links[s[1]]
        if link then
            if high and ENCHANT[s[1]] and link:match("item:%d+:(%-?%d+)") == "0"
                and select(9, GetItemInfo(link)) ~= "INVTYPE_HOLDABLE" then
                c.missing[#c.missing + 1] = SlotName(i)
                c.flaws[s[1]] = L.INS_NOENCH
            end
            local n = high and Sockets(link) or 0
            if n > 0 then
                c.sockets = c.sockets + n
                c.flaws[s[1]] = (c.flaws[s[1]] and (c.flaws[s[1]] .. ", ") or "") .. L.INS_NOGEM .. ": " .. n
            end
            for k, v in pairs(GetItemStats(link) or {}) do
                if type(k) == "string" and k:find("^ITEM_MOD_") and not k:find("DAMAGE_PER_SECOND") and _G[k] then
                    sum[k] = (sum[k] or 0) + v
                end
            end
        end
    end
    for k, v in pairs(sum) do c.stats[#c.stats + 1] = { _G[k], v } end
    table.sort(c.stats, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
end

local function ReadTalents(c)
    local specs = {}
    local active = GetActiveTalentGroup(true) or 1
    for g = 1, GetNumTalentGroups(true) or 1 do
        local spec = { active = g == active, trees = {} }
        local best, pts = -1, {}
        for t = 1, GetNumTalentTabs(true) or 0 do
            local name, icon, spent, file = GetTalentTabInfo(t, true, false, g)
            local tree = { name = name, spent = spent or 0, file = file }
            for i = 1, GetNumTalents(t, true) or 0 do
                local tname, ticon, tier, column, rank, maxRank = GetTalentInfo(t, i, true, false, g)
                if tname then
                    tree[#tree + 1] = { name = tname, icon = ticon, tier = tier, column = column, rank = rank or 0,
                                        max = maxRank or 1, link = GetTalentLink(t, i, true, false, g) }
                end
            end
            spec.trees[t], pts[t] = tree, tree.spent
            if tree.spent > best then best, spec.name, spec.icon = tree.spent, name, icon end
        end
        if best > 0 then
            spec.points = table.concat(pts, "/")
            specs[#specs + 1] = spec
        end
    end
    if #specs > 0 then c.specs = specs end
end

local function ReadPvP(c)
    if not HasInspectHonorData() then return end
    local tk, th, yk, yh, lk = GetInspectHonorData()
    c.pvp = { tk = tk or 0, th = th or 0, yk = yk or 0, yh = yh or 0, lk = lk or 0, teams = {} }
    for i = 1, 3 do
        local name, size, rating, played, wins, mine, personal = GetInspectArenaTeamData(i)
        if name and size and size > 0 then
            c.pvp.teams[size] = { name = name, rating = rating or 0, played = played or 0, wins = wins or 0,
                                  mine = mine or 0, personal = personal or 0 }
        end
    end
end

local Paint

-- Mientras se espera la respuesta nadie más puede pedir otra inspección ni borrar la nuestra. Varios accesorios (Pathwatch,
-- Wargames, LibTalentQuery) inspeccionan en segundo plano y solo se frenan si ven la ventana de Blizzard, que ya no se abre.
local function Busy() return win and win:IsShown() and S and (S.hold or 0) > GetTime() end
local rawNotify, rawClear = NotifyInspect, ClearInspectPlayer
function NotifyInspect(unit)
    if Busy() and not (unit and UnitGUID(unit) == S.guid) then return end
    return rawNotify(unit)
end
function ClearInspectPlayer()
    if Busy() then return end
    return rawClear()
end

-- El equipo a la vista se lee en el acto; gemas, talentos y honor, al contestar el servidor (c.full)
local function Scan(try)
    local u = FindUnit()
    if not u then return end
    local c, loading, found = S, false, false
    local sure = addon:IsInspectDataFor(u)
    if c.full and not sure then return end          -- no se pisa una ficha completa con otra a medias
    for _, s in ipairs(SLOTS) do
        local link = GetInventoryItemLink(u, s[1])
        c.links[s[1]] = link
        if link then
            found = true
            if not GetItemInfo(link) then loading = true end
        end
    end
    if not found then return end
    c.done = true
    c.guild = GetGuildInfo(u) or c.guild
    c.ilvl = addon.GetAverageItemLevel and addon.GetAverageItemLevel(u) or c.ilvl
    local CP = addon.CharacterPanel
    if CP and CP.GetGearScore then
        local ok, gs = pcall(CP.GetGearScore, u)
        if ok and gs and gs > 0 then c.gs = gs end
    end
    if sure then
        if not c.fresh then c.full, c.fresh, c.hold = true, true, GetTime() + 2 end      -- margen para que llegue el honor
        ReadTalents(c)
        if HasInspectHonorData() then ReadPvP(c) else RequestInspectHonorData() end
    end
    Review(c, sure)
    Paint()
    -- objetos que el cliente aún no conoce: se repite hasta tenerlos
    try = type(try) == "number" and try or 1
    if loading and try < 8 then addon:After(0.6, function() if S == c then Scan(try + 1) end end) end
end

-------------------------------------------------------------------------------
-- Pestaña 1: personaje
-------------------------------------------------------------------------------
local RACE = { GNOME = "Dwarf", TROLL = "Orc" }     -- 3.3.5 no trae fondo propio para estas dos

local function Text(parent, font, x, y, width)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    t:SetPoint("TOPLEFT", x, y)
    if width then t:SetWidth(width) end
    t:SetJustifyH("LEFT")
    return t
end

-- Marco metálico de las casillas, como en la ventana de personaje
local METAL = {
    left = { 49, 44, 0.20703125, 0.3984375, 0.59375, 0.9375, "TOPLEFT", -4, 0 },
    right = { 50, 44, 0.00390625, 0.19921875, 0.59375, 0.9375, "TOPRIGHT", 4, 0 },
    bottom = { 42, 53, 0.671875, 0.8359375, 0.00781, 0.42188, "TOPLEFT", -4, 8 },
}

local function BuildModel(page, inset)
    local model = CreateFrame("DressUpModel", nil, inset)
    model:SetWidth(231); model:SetHeight(320)
    model:SetPoint("TOPLEFT", 48, -6)
    page.back = {}
    for i, q in ipairs({ { 212, 245, 0.171875, 1, 0.0392, 1 }, { 19, 245, 0, 0.296875, 0.0392, 1 },
                         { 212, 75, 0.171875, 1, 0, 75 / 128 }, { 19, 75, 0, 0.296875, 0, 75 / 128 } }) do
        local t = inset:CreateTexture(nil, "BORDER")
        t:SetWidth(q[1]); t:SetHeight(q[2]); t:SetTexCoord(q[3], q[4], q[5], q[6])
        t:SetPoint("TOPLEFT", model, "TOPLEFT", (i % 2 == 0) and 212 or 0, i > 2 and -245 or 0)
        t:SetVertexColor(0.7, 0.7, 0.7)
        page.back[i] = t
    end
    model:EnableMouse(true); model:EnableMouseWheel(true)
    model:SetScript("OnMouseDown", function(self) self.x = GetCursorPosition() end)
    model:SetScript("OnMouseUp", function(self) self.x = nil end)
    model:SetScript("OnHide", function(self) self.x = nil end)
    model:SetScript("OnUpdate", function(self)
        if not self.x then return end
        local x = GetCursorPosition()
        self.face = (self.face or 0) + (x - self.x) * 0.01
        self.x = x
        self:SetFacing(self.face)
    end)
    model:SetScript("OnMouseWheel", function(self, d)
        self.zoom = math.max(0, math.min(2.4, (self.zoom or 0) + d * 0.3))
        self:SetPosition(self.zoom, 0, 0)
    end)
    model:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L.INS_MODEL, 0.7, 0.7, 0.7)
    end)
    model:SetScript("OnLeave", function() GameTooltip:Hide() end)
    page.model = model
    -- sin la persona delante no hay modelo que enseñar: su clase en grande
    page.crest = inset:CreateTexture(nil, "ARTWORK")
    page.crest:SetWidth(110); page.crest:SetHeight(110)
    page.crest:SetPoint("CENTER", model, "CENTER", 0, 20)
end

local function BuildSlots(page, inset)
    page.slots = {}
    for i, s in ipairs(SLOTS) do
        local b = R.Icon(inset, 37)
        b:SetFrameLevel(page.model:GetFrameLevel() + 3)
        local m
        if i <= 8 then
            m = METAL.left
            b:SetPoint("TOPLEFT", 4, -2 - (i - 1) * 41)
        elseif i <= 16 then
            m = METAL.right
            b:SetPoint("TOPRIGHT", -4, -2 - (i - 9) * 41)
        else
            m = METAL.bottom
            b:SetPoint("BOTTOMLEFT", inset, "BOTTOM", -60 + (i - 17) * 42, 16)
        end
        local t = b:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(DIR .. "CharacterPanel\\charpaperdollparts")
        t:SetWidth(m[1]); t:SetHeight(m[2]); t:SetTexCoord(m[3], m[4], m[5], m[6]); t:SetPoint(m[7], m[8], m[9])
        b.tip = SlotName(i)
        b.lvl = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
        b.lvl:SetPoint("BOTTOM", 0, 2)
        b.flaw = b:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        b.flaw:SetPoint("TOPRIGHT", 1, 2); b.flaw:SetText("|cffff4030!|r")
        b:HookScript("OnEnter", function(self)
            if self.why then GameTooltip:AddLine(self.why, 1, 0.35, 0.25, 1); GameTooltip:Show() end
        end)
        page.slots[i] = b
        if s[1] == 4 or s[1] == 19 then b.plain = true end
    end
end

local function BuildGear(page)
    local inset = R.Inset(page, 4, -60, -(W - 332), 4)
    BuildModel(page, inset)
    BuildSlots(page, inset)

    -- Derecha: puntuación, revisión y totales
    local side = R.Inset(page, 334, -60, -4, 4)
    page.ilvl = Text(side, "GameFontNormalHuge", 0, -10)
    page.ilvl:SetPoint("TOPRIGHT", 0, -10); page.ilvl:SetJustifyH("CENTER")
    page.sub = Text(side, "GameFontHighlightSmall", 0, -34)
    page.sub:SetPoint("TOPRIGHT", 0, -34); page.sub:SetJustifyH("CENTER")
    page.specs = {}
    for i = 1, 2 do
        local icon = side:CreateTexture(nil, "ARTWORK")
        icon:SetWidth(20); icon:SetHeight(20); icon:SetPoint("TOPLEFT", 12, -56 - (i - 1) * 24)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        page.specs[i] = { icon = icon, text = Text(side, "GameFontHighlightSmall", 38, -60 - (i - 1) * 24, 180) }
    end
    page.check = Text(side, "GameFontHighlightSmall", 12, -110, 204)
    page.check:SetSpacing(3)
    page.names = side:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    page.names:SetPoint("TOPLEFT", page.check, "BOTTOMLEFT", 0, -10)
    page.names:SetJustifyH("LEFT"); page.names:SetSpacing(3)
    page.vals = side:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    page.vals:SetPoint("TOPRIGHT", page.check, "BOTTOMRIGHT", 0, -10)
    page.vals:SetJustifyH("RIGHT"); page.vals:SetSpacing(3)

    local function Button(text, col, row, fn)
        local b = FUI.CreateButton(side, text, 106, 22)
        b:SetPoint("BOTTOMLEFT", 8 + col * 109, 8 + row * 25)
        b:SetScript("OnClick", fn)
        return b
    end
    Button(L.INS_WHISPER, 0, 1, function() if S then ChatFrame_SendTell(S.full) end end)
    Button(L.INS_INVITE, 1, 1, function() if S then InviteUnit(S.full) end end)
    page.ach = Button(L.INS_ACH, 0, 0, function()
        local u = FindUnit()
        if u then InspectAchievements(u) end
    end)
    Button(L.INS_TRY, 1, 0, function()
        if not S then return end
        for _, s in ipairs(SLOTS) do
            local link = S.links[s[1]]
            if link and IsDressableItem(link) then DressUpItemLink(link) end
        end
    end)
end

local function PaintGear(page)
    local u = FindUnit()
    if u and UnitIsVisible(u) then
        if page.modelOf ~= S.guid or page.modelTime ~= S.time then
            page.modelOf, page.modelTime = S.guid, S.time
            page.model:Show()
            page.model:SetUnit(u)
            page.model:SetFacing(page.model.face or 0)
        end
    elseif page.modelOf ~= S.guid then
        page.modelOf = nil
        page.model:Hide()
    end
    if page.modelOf then
        page.crest:Hide()
    else
        page.crest:SetTexture(DIR .. "ClassIcons\\" .. (S.class or "WARRIOR"))
        page.crest:Show()
    end
    local race = S.raceFile or "Orc"
    race = RACE[race:upper()] or race
    for i, t in ipairs(page.back) do t:SetTexture("Interface\\DressUpFrame\\DressUpBackground-" .. race .. i) end

    for i, s in ipairs(SLOTS) do
        local b, link = page.slots[i], S.links[s[1]]
        local _, quality, ilvl, tex
        if link then _, _, quality, ilvl, _, _, _, _, _, tex = GetItemInfo(link) end
        b:SetItem(link, link and (tex or GetItemIcon(link)), quality, empties[s[1]])
        b.why = S.flaws and S.flaws[s[1]]
        if b.why then b.flaw:Show() else b.flaw:Hide() end
        b.lvl:SetText(ilvl and not b.plain and ilvl or "")
        if quality then b.lvl:SetTextColor(GetItemQualityColor(quality)) end
    end

    page.ilvl:SetText(S.ilvl and math.floor(S.ilvl + 0.5) or "--")
    page.sub:SetText(L.INS_ILVL .. (S.gs and ("   |cffffd100GearScore " .. S.gs .. "|r") or ""))
    for i, row in ipairs(page.specs) do
        local spec = S.specs and S.specs[i]
        row.icon:SetTexture(spec and spec.icon or nil)
        row.text:SetText(spec and ((spec.active and "|cffffd100" or "|cff909090") .. spec.name .. "|r  " .. spec.points) or "")
    end
    if not S.done then
        page.check:SetText(L.INS_WAIT); page.names:SetText(""); page.vals:SetText("")
    else
        local lines = { "|cffffd100" .. L.INS_CHECK .. "|r" }
        if #S.missing > 0 then lines[2] = "|cffff6050" .. L.INS_NOENCH .. ":|r " .. table.concat(S.missing, ", ") end
        if S.sockets > 0 then lines[#lines + 1] = "|cffff6050" .. L.INS_NOGEM .. ":|r " .. S.sockets end
        if not S.full then lines[2] = "|cffa0a0a0" .. L.INS_WAIT2 .. "|r"
        elseif #lines == 1 then lines[2] = "|cff40ff60" .. L.INS_OK .. "|r" end
        page.check:SetText(table.concat(lines, "\n"))
        local names, vals = { "|cffffd100" .. L.INS_STATS .. "|r" }, { " " }
        for i = 1, math.min(#S.stats, #S.missing > 5 and 5 or 7) do
            names[#names + 1] = S.stats[i][1]; vals[#vals + 1] = S.stats[i][2]
        end
        page.names:SetText(table.concat(names, "\n")); page.vals:SetText(table.concat(vals, "\n"))
    end
    if u and CheckInteractDistance(u, 1) then page.ach:Enable() else page.ach:Disable() end
end

-------------------------------------------------------------------------------
-- Pestaña 2: talentos
-------------------------------------------------------------------------------
local TREE_W, CELL, ROW = 185, 25, 29

local function BuildTalents(page)
    page.trees = {}
    for t = 1, 3 do
        local x = 4 + (t - 1) * (TREE_W + 2)
        local tree = R.Inset(page, x, -60, x + TREE_W - W, 4)
        tree.top = tree:CreateTexture(nil, "BORDER")
        tree.top:SetPoint("TOPLEFT", 3, -3); tree.top:SetPoint("TOPRIGHT", -3, -3); tree.top:SetHeight(256)
        tree.top:SetTexCoord(0, 0.7, 0, 1)
        tree.bot = tree:CreateTexture(nil, "BORDER")
        tree.bot:SetPoint("TOPLEFT", tree.top, "BOTTOMLEFT"); tree.bot:SetPoint("BOTTOMRIGHT", -3, 3)
        tree.bot:SetTexCoord(0, 0.7, 0, 0.75)
        tree.top:SetVertexColor(0.55, 0.55, 0.55); tree.bot:SetVertexColor(0.55, 0.55, 0.55)
        tree.head = tree:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        tree.head:SetPoint("TOP", 0, -8)
        tree.cells = {}
        page.trees[t] = tree
    end
    page.none = page:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    page.none:SetPoint("CENTER"); page.none:SetText(L.INS_NODATA)
    page.switch = {}
    for g = 1, 2 do
        local b = FUI.CreateButton(page, "", 150, 22)
        b:SetPoint("TOPRIGHT", -8 - (2 - g) * 154, -32)
        b:SetScript("OnClick", function() page.group = g; Paint() end)
        page.switch[g] = b
    end
end

local function TalentCell(tree, i)
    local b = tree.cells[i]
    if b then return b end
    b = CreateFrame("Button", nil, tree)
    b:SetWidth(CELL); b:SetHeight(CELL)
    b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetAllPoints()
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetTexture(DIR .. "Mail\\whiteiconframe"); b.border:SetAllPoints()
    b.rank = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall"); b.rank:SetPoint("BOTTOMRIGHT", 4, -4)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.data.link then GameTooltip:SetHyperlink(self.data.link) else GameTooltip:SetText(self.data.name) end
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self) if self.data.link then HandleModifiedItemClick(self.data.link) end end)
    tree.cells[i] = b
    return b
end

local function PaintTree(tree, data)
    tree.head:SetText((data.name or "") .. "  |cffffffff" .. data.spent .. "|r")
    local path = "Interface\\TalentFrame\\" .. (data.file or "") .. "-"
    tree.top:SetTexture(path .. "TopLeft"); tree.bot:SetTexture(path .. "BottomLeft")
    for i, tal in ipairs(data) do
        local b = TalentCell(tree, i)
        local has, full = tal.rank > 0, tal.rank >= tal.max
        b.data = tal
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 17 + (tal.column - 1) * 42, -27 - (tal.tier - 1) * ROW)
        b.icon:SetTexture(tal.icon)
        b.icon:SetDesaturated(not has)
        b.icon:SetAlpha(has and 1 or 0.45)
        if not has then b.border:SetVertexColor(0.35, 0.35, 0.35)
        elseif full then b.border:SetVertexColor(1, 0.82, 0)
        else b.border:SetVertexColor(0.2, 0.9, 0.2) end
        b.rank:SetText(has and tal.rank or "")
        if full then b.rank:SetTextColor(1, 0.82, 0) else b.rank:SetTextColor(0.3, 1, 0.3) end
        b:Show()
    end
    for i = #data + 1, #tree.cells do tree.cells[i]:Hide() end
end

local function PaintTalents(page)
    local specs = S.specs or {}
    if page.owner ~= S then page.owner, page.group = S, nil end
    if not page.group then
        for g, spec in ipairs(specs) do if spec.active then page.group = g end end
    end
    for g, b in ipairs(page.switch) do
        local spec = specs[g]
        if spec and #specs > 1 then
            b:SetText(spec.name .. (spec.active and (" (" .. L.INS_MAIN .. ")") or ""))
            if g == page.group then b:Disable() else b:Enable() end
            b:Show()
        else
            b:Hide()
        end
    end
    local spec = specs[page.group or 1]
    if spec then page.none:Hide() else page.none:Show() end
    for t, tree in ipairs(page.trees) do
        local data = spec and spec.trees[t]
        if data then tree:Show(); PaintTree(tree, data) else tree:Hide() end
    end
end

-------------------------------------------------------------------------------
-- Pestaña 3: comparar
-------------------------------------------------------------------------------
local function BuildCompare(page)
    local inset = R.Inset(page, 4, -60, -4, 4)
    page.heads = { Text(inset, "GameFontNormalSmall", 32, -8, 190), Text(inset, "GameFontNormalSmall", 338, -8, 190) }
    page.heads[2]:SetJustifyH("RIGHT")
    page.rows = {}
    local y = -24
    for _, s in ipairs(SLOTS) do
        if s[1] ~= 4 and s[1] ~= 19 then
            local row = { slot = s[1] }
            if #page.rows % 2 == 0 then
                local stripe = inset:CreateTexture(nil, "BORDER")
                stripe:SetTexture("Interface\\Buttons\\WHITE8X8"); stripe:SetVertexColor(1, 1, 1, 0.04)
                stripe:SetPoint("TOPLEFT", 4, y); stripe:SetPoint("TOPRIGHT", -4, y); stripe:SetHeight(19)
            end
            row.his, row.mine = R.Icon(inset, 17), R.Icon(inset, 17)
            row.his:SetPoint("TOPLEFT", 8, y - 1); row.mine:SetPoint("TOPRIGHT", -8, y - 1)
            row.a = Text(inset, "GameFontHighlightSmall", 32, y - 4, 180); row.a:SetHeight(12)
            row.b = Text(inset, "GameFontHighlightSmall", 348, y - 4, 180); row.b:SetHeight(12)
            row.b:SetJustifyH("RIGHT")
            row.diff = inset:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.diff:SetPoint("TOP", 0, y - 4)
            page.rows[#page.rows + 1] = row
            y = y - 19.5
        end
    end
end

local function PaintSide(slot, link, icon, text)
    if not link then
        icon:SetItem(nil, nil, nil, empties[slot])
        text:SetText(L.INS_EMPTY); text:SetTextColor(0.4, 0.4, 0.4)
        return 0
    end
    local name, _, quality, ilvl, _, _, _, _, _, tex = GetItemInfo(link)
    icon:SetItem(link, tex or GetItemIcon(link), quality)
    text:SetText(name or "..."); text:SetTextColor(GetItemQualityColor(quality or 1))
    return ilvl or 0
end

local function PaintCompare(page)
    page.heads[1]:SetText(Hex(S.class) .. S.name .. "|r")
    page.heads[2]:SetText(Hex(select(2, UnitClass("player"))) .. L.INS_YOU .. "|r")
    for _, row in ipairs(page.rows) do
        local his = PaintSide(row.slot, S.links[row.slot], row.his, row.a)
        local mine = PaintSide(row.slot, GetInventoryItemLink("player", row.slot), row.mine, row.b)
        local d = mine - his
        local color = d > 0 and "|cff40ff60+" or d < 0 and "|cffff6050" or "|cff909090"
        row.diff:SetText(("|cffc0c0c0%d|r  %s%d|r  |cffc0c0c0%d|r"):format(his, color, d, mine))
    end
end

-------------------------------------------------------------------------------
-- Pestaña 4: JcJ
-------------------------------------------------------------------------------
local function BuildPvP(page)
    local inset = R.Inset(page, 4, -60, -4, 4)
    page.honor = Text(inset, "GameFontHighlight", 24, -24, 500); page.honor:SetSpacing(8)
    page.arena = Text(inset, "GameFontHighlight", 24, -130, 500); page.arena:SetSpacing(6)
end

local function PaintPvP(page)
    local p = S.pvp
    if not p then page.honor:SetText(L.INS_NODATA); page.arena:SetText("") return end
    local function Line(title, kills, honor)
        return "|cffffd100" .. title .. "|r   " .. L.INS_KILLS:format(kills) .. (honor and ("   " .. L.INS_HONOR:format(honor)) or "")
    end
    page.honor:SetText(Line(L.INS_TODAY, p.tk, p.th) .. "\n" .. Line(L.INS_YESTERDAY, p.yk, p.yh) .. "\n" .. Line(L.INS_LIFE, p.lk))
    local out = {}
    for _, size in ipairs({ 2, 3, 5 }) do
        local t = p.teams[size]
        out[#out + 1] = "|cffffd100" .. L.INS_ARENA:format(size, size) .. "|r"
        out[#out + 1] = t and L.INS_TEAM:format(t.name, t.rating, t.wins, t.played) or ("|cff909090" .. L.INS_NOTEAM .. "|r")
        out[#out + 1] = t and L.INS_MINE:format(t.personal, t.mine) or " "
    end
    page.arena:SetText(table.concat(out, "\n"))
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local PAGES = { { BuildGear, PaintGear }, { BuildTalents, PaintTalents }, { BuildCompare, PaintCompare }, { BuildPvP, PaintPvP } }

local function PaintState()
    local u = FindUnit()
    local near = u and CanInspect(u)
    if not S.done then win.state:SetText("|cffa0a0a0" .. L.INS_WAIT .. "|r")
    elseif near and not S.fresh then win.state:SetText("|cffa0a0a0" .. L.INS_WAIT2 .. "|r")
    elseif near then win.state:SetText("|cff40ff60" .. L.INS_LIVE .. "|r")
    else win.state:SetText("|cffffa040" .. L.INS_SAVED .. " " .. S.clock .. "|r") end
    if near then win.update:Enable() else win.update:Disable() end
end

function Paint()
    if not win or not win:IsShown() or not S then return end
    win.Title:SetText(Hex(S.class) .. S.name .. "|r" .. (S.realm and ("-" .. S.realm) or ""))
    local u = FindUnit()
    if u and UnitIsVisible(u) then
        win.Portrait:SetTexCoord(0, 1, 0, 1)
        SetPortraitTexture(win.Portrait, u)
    elseif win.portraitOf ~= S.guid then
        win.Portrait:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        win.Portrait:SetTexCoord(unpack(CLASS_ICON_TCOORDS[S.class or "WARRIOR"]))
    end
    win.portraitOf = S.guid
    win.line:SetText(("%s %s %s%s|r\n%s"):format((S.level or 0) > 0 and S.level or "??", S.race or "", Hex(S.class), S.className or "",
        S.guild and ("|cff40c040<" .. S.guild .. ">|r") or ("|cff909090" .. L.INS_NOGUILD .. "|r")))
    -- en Talentos, el sitio de los botones es para la doble especialización
    local talents = win.tab == 2 and S.specs and #S.specs > 1
    for _, x in ipairs({ win.update, win.recent, win.state }) do if talents then x:Hide() else x:Show() end end
    PaintState()
    PAGES[win.tab][2](win.pages[win.tab])
end

local function Request()
    local u = FindUnit()
    if not u or not CanInspect(u) then return end
    S.time, S.tries, S.clock = GetTime(), 0, date("%H:%M")
    S.hold, S.fresh = GetTime() + 8, nil
    NotifyInspect(u)
    Scan()
end

local function Show(card)
    S = card
    for i = #cards, 1, -1 do if cards[i].guid == card.guid then tremove(cards, i) end end
    tinsert(cards, 1, card)
    while #cards > KEEP do tremove(cards) end
    if not win:IsShown() then win:Place(); win:Show() end
    win:SelectTab(win.tab or 1)
end

local function RecentMenu(anchor)
    local list = {}
    for _, c in ipairs(cards) do
        list[#list + 1] = { text = Hex(c.class) .. c.name .. "|r", detail = c.gs and ("GS " .. c.gs) or c.clock,
                            func = function() Show(c); Request() end }
    end
    addon.Menu.Open(anchor, list, { style = "forever", minWidth = 180 })
end

local function OnUpdate(self, el)
    self.wait = (self.wait or 0) + el
    if self.wait < 1 or not S then return end
    self.wait = 0
    PaintState()
    -- el servidor no contestó, o la respuesta se la llevó otro accesorio: se vuelve a pedir
    if S.fresh or (S.tries or 0) >= 40 then return end
    local u = FindUnit()
    if not u or not CanInspect(u) then return end
    S.tries = (S.tries or 0) + 1
    if not addon:IsInspectDataFor(u) and S.tries % 2 == 0 then
        S.hold = GetTime() + 3
        NotifyInspect(u)
    end
    if not S.done or addon:IsInspectDataFor(u) then Scan() end
end

local function Build()
    win = CreateFrame("Frame", "CentinelaInspect", UIParent)
    win:SetFrameStrata("MEDIUM"); win:SetToplevel(true); win:EnableMouse(true)
    win:Hide()
    win:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen") end)
    win:SetScript("OnHide", function(self)
        if self:IsShown() then return end           -- solo se ha ocultado la interfaz entera
        PlaySound("igCharacterInfoClose")
        self.pages[1].modelOf = nil
    end)
    win:SetScript("OnUpdate", OnUpdate)
    R.Chrome(win, { width = W, height = H, title = L.INS_TITLE })
    R.Movable(win, "cenInspectPos", 16, -104)
    R.Escape(win)
    win.line = Text(win, "GameFontHighlightSmall", 62, -28, 200); win.line:SetSpacing(3)
    win.recent = FUI.CreateButton(win, L.INS_RECENT, 92, 22)
    win.recent:SetPoint("TOPRIGHT", -8, -32)
    win.recent:SetScript("OnClick", RecentMenu)
    win.update = FUI.CreateButton(win, L.INS_UPDATE, 92, 22)
    win.update:SetPoint("RIGHT", win.recent, "LEFT", -4, 0)
    win.update:SetScript("OnClick", Request)
    win.state = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.state:SetPoint("RIGHT", win.update, "LEFT", -8, 0)
    win.pages = {}
    for i, page in ipairs(PAGES) do
        local f = CreateFrame("Frame", nil, win)
        f:SetAllPoints()
        page[1](f)
        f:Hide()
        win.pages[i] = f
    end
    R.Tabs(win, { L.INS_GEAR, L.INS_TALENTS, L.INS_COMPARE, L.INS_PVP }, function(n)
        for i, f in ipairs(win.pages) do if i == n then f:Show() else f:Hide() end end
        win.pages[1].modelTime = nil                -- el modelo se vuelve a poner al volver a su pestaña
        Paint()
    end)
end

local function Open(unit)
    if not unit or not UnitIsPlayer(unit) then return end
    local guid = UnitGUID(unit)
    local card
    for _, c in ipairs(cards) do if c.guid == guid then card = c end end
    if not CanInspect(unit) then
        C:Print(L.INS_FAR:format(UnitName(unit) or "?"))
        if not card then return end
    end
    if not win then Build() end
    card = card or { guid = guid, links = {}, clock = date("%H:%M") }
    local name, realm = UnitName(unit)
    if realm == "" then realm = nil end
    card.unit, card.name, card.realm = unit, name, realm
    card.full = realm and (name .. "-" .. realm) or name
    card.race, card.raceFile = UnitRace(unit)
    card.className, card.class = UnitClass(unit)
    card.level, card.guild = UnitLevel(unit), GetGuildInfo(unit)
    Show(card)
    Request()
end

-------------------------------------------------------------------------------
-- Arranque
-------------------------------------------------------------------------------
addon:RegisterInspectDataCallback(function(owner)
    -- en el acto: un instante después, otro accesorio ya puede haber borrado la respuesta
    if win and win:IsShown() and S and owner == S.guid then Scan() end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_LOGIN" then
        if not enabled() then return end
        -- El menú, el atajo de teclado y los demás accesorios pasan todos por InspectUnit
        InspectUnit = Open
        self:RegisterEvent("INSPECT_HONOR_UPDATE")
        self:RegisterEvent("UNIT_INVENTORY_CHANGED")
        return
    end
    if not win or not win:IsShown() or not S then return end
    if event == "INSPECT_HONOR_UPDATE" then
        local u = FindUnit()
        if u and addon:IsInspectDataFor(u) then
            ReadPvP(S)
            S.hold = nil
            if win.tab == 4 then Paint() end
        end
    elseif unit and Is(unit) then
        -- se ha cambiado algo: se vuelve a pedir
        if S.full and not Busy() then addon:After(0.5, function() if win:IsShown() and S and Is(unit) then Request() end end) end
    end
end)

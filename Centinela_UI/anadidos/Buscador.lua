--[[
    Centinela UI - Buscador de grupos (3.3.5), al estilo del de retail
    Tres apartados a la izquierda:
      * Buscador de mazmorras: el de Blizzard (servidor) con roles, aleatorias de tu nivel y mazmorras concretas
      * Buscador de bandas: cola por banda con GS mínimo; empareja por GS parecido (ver Grupos.lua)
      * Grupos personalizados: buscar anuncios, solicitar, crear el tuyo y ver solicitudes
    Sustituye a la ventana de Blizzard (LFDParentFrame). /buscador la abre; "/buscador blizzard" vuelve a la original.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI
local G = addon.Groups

local F = {}
addon.Finder = F

local W, H, NAV_W, ROW_H = 940, 610, 210, 22
local ROLE_TEX = "Interface\\LFGFrame\\UI-LFG-ICON-ROLES"
local ROLES = { { "TANK", TANK }, { "HEALER", HEALER }, { "DAMAGER", DAMAGER } }

local isES = GetLocale() == "esES" or GetLocale() == "esMX"
local T = isES and {
    LEADER = "Líder", ROLES = "Puedo hacer de:", FIRST = "Primera del día:", NEXT = "Siguientes:",
    DONE = "Ya hecha hoy", LOCKED = "No disponible", NONE = "Elige al menos una mazmorra.",
    NOROLE = "Elige al menos un rol.", QUEUED = "En cola", NOTQUEUED = "No estás en cola.",
    FOUND = "Encontrados", PROPOSAL = "¡Grupo listo!", ROLECHECK = "Comprobando roles...",
    INPARTY = "En un grupo del buscador",
    BLIZZ_ON = "Buscador: se usa la ventana de Blizzard.", BLIZZ_OFF = "Buscador: se usa la ventana de Centinela.",
    REASONS = { "Expansión insuficiente", "Nivel demasiado bajo", "Nivel demasiado alto", "Equipo insuficiente",
                "Equipo demasiado alto", "Bloqueado por banda" },
    NAV_DUNGEON = "Buscador de mazmorras", NAV_DUNGEON_SUB = "Mazmorras con el buscador del servidor",
    NAV_RAID = "Buscador de bandas", NAV_RAID_SUB = "Bandas de WotLK emparejadas por GS",
    NAV_PREMADE = "Grupos personalizados", NAV_PREMADE_SUB = "Busca un grupo o crea el tuyo",
    YOUR_GS = "Tu GS: %s   Nivel de objeto: %d", MIN_GS = "GS mínimo: %d", IN_QUEUE = "En cola ahora: %d tanques, %d sanadores, %d de daño",
    RAID_HELP = "Apúntate con tus roles. Cuando haya bastantes jugadores con un GS parecido al tuyo se forma la banda sola: te llega la invitación y se acepta sola. La banda arranca con los tanques, los sanadores y la mitad del daño, sigue sumando gente de la cola y al llenarse se cierra.\n\nSolo empareja con jugadores que lleven Centinela.",
    FORMING_BY = "%s está formando esta banda (GS %d).", JOIN_RAID = "Buscar banda", LEAVE_RAID = "Salir de la cola", CLOSE_RAID = "Cerrar la banda",
    BROWSE = "Buscar grupo", MINE = "Mi grupo", SEARCH = "Buscar", REFRESH = "Actualizar", APPLY = "Solicitar", APPLIED = "Solicitado",
    INVITED = "Invitado", DECLINED = "Rechazado", CANCEL = "Cancelar", NO_GROUPS = "No hay anuncios. Pulsa Actualizar o crea tu grupo.",
    TITLE = "Título", NOTE = "Nota", NEED = "Faltan", CREATE = "Publicar grupo", DELIST = "Quitar anuncio",
    APPLICANTS = "Solicitudes", NO_APPLICANTS = "Aún no hay solicitudes.", INVITE = "Invitar", DECLINE = "Rechazar",
    LEADER_BY = "%s  ·  líder %s  ·  GS mín. %d", MEMBERS = "%d/%d", LISTED = "Tu anuncio está publicado.",
    PICK_ACT = "Elige la actividad", ONLY_MINE = "Solo los que puedo",
} or {
    LEADER = "Leader", ROLES = "I can fulfill the role of:", FIRST = "First of the day:", NEXT = "Afterwards:",
    DONE = "Done today", LOCKED = "Unavailable", NONE = "Choose at least one dungeon.",
    NOROLE = "Choose at least one role.", QUEUED = "Queued", NOTQUEUED = "You are not queued.",
    FOUND = "Found", PROPOSAL = "Group ready!", ROLECHECK = "Checking roles...",
    INPARTY = "In a Dungeon Finder group",
    BLIZZ_ON = "Finder: using Blizzard's window.", BLIZZ_OFF = "Finder: using the Centinela window.",
    REASONS = { "Expansion too low", "Level too low", "Level too high", "Gear too low", "Gear too high", "Raid locked" },
    NAV_DUNGEON = "Dungeon Finder", NAV_DUNGEON_SUB = "Dungeons with the server finder",
    NAV_RAID = "Raid Finder", NAV_RAID_SUB = "WotLK raids matched by GS",
    NAV_PREMADE = "Premade Groups", NAV_PREMADE_SUB = "Find a group or create your own",
    YOUR_GS = "Your GS: %s   Item level: %d", MIN_GS = "Minimum GS: %d", IN_QUEUE = "Queued now: %d tanks, %d healers, %d damage",
    RAID_HELP = "Queue with your roles. When there are enough players with a GS close to yours the raid forms by itself: the invite arrives and is accepted for you. It starts with the tanks, the healers and half the damage, keeps adding players from the queue and closes when full.\n\nOnly matches players who run Centinela.",
    FORMING_BY = "%s is forming this raid (GS %d).", JOIN_RAID = "Find raid", LEAVE_RAID = "Leave queue", CLOSE_RAID = "Close the raid",
    BROWSE = "Find a group", MINE = "My group", SEARCH = "Search", REFRESH = "Refresh", APPLY = "Apply", APPLIED = "Applied",
    INVITED = "Invited", DECLINED = "Declined", CANCEL = "Cancel", NO_GROUPS = "No listings. Press Refresh or create your group.",
    TITLE = "Title", NOTE = "Note", NEED = "Need", CREATE = "List group", DELIST = "Delist",
    APPLICANTS = "Applicants", NO_APPLICANTS = "No applicants yet.", INVITE = "Invite", DECLINE = "Decline",
    LEADER_BY = "%s  ·  leader %s  ·  min GS %d", MEMBERS = "%d/%d", LISTED = "Your group is listed.",
    PICK_ACT = "Choose the activity", ONLY_MINE = "Only those I can join",
}

local function cfg()
    local p = addon.db and addon.db.profile
    if not p then return { picked = {} } end
    p.cenFinder = p.cenFinder or { enabled = true, picked = {} }
    p.cenFinder.picked = p.cenFinder.picked or {}
    return p.cenFinder
end
local function enabled() return cfg().enabled ~= false end

local function Shown(f, v) if v then f:Show() else f:Hide() end end
local function Enabled(b, v) if v then b:Enable() else b:Disable() end end
local function ClassColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
end
local function RoleIcon(parent, size)
    local t = parent:CreateTexture(nil, "OVERLAY")
    t:SetTexture(ROLE_TEX); t:SetWidth(size); t:SetHeight(size)
    return t
end

-- Lista con desplazamiento y barra Forever
local function MakeScroll(parent, name)
    local sf = CreateFrame("ScrollFrame", name, parent)
    sf.child = CreateFrame("Frame", nil, sf)
    sf.child:SetHeight(1)
    sf:SetScrollChild(sf.child)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnSizeChanged", function(self, w) self.child:SetWidth(math.max(1, w)) end)
    FUI.CreateScrollBar(parent, { scrollFrame = sf, step = ROW_H * 3 })
    return sf
end

-------------------------------------------------------------------------------
-- Datos del buscador de mazmorras
-------------------------------------------------------------------------------
local choiceInfo, order, locks = {}, {}, {}
local selected            -- id de la aleatoria elegida o "specific"

local function Refresh()
    choiceInfo = GetLFDChoiceInfo(choiceInfo) or choiceInfo
    order = GetLFDChoiceOrder(order) or order
    locks = GetLFDChoiceLockedState(locks) or locks
end

-- La misma regla de Blizzard: nivel dentro del margen y expansión de la cuenta
local function LevelFits(minLevel, maxLevel, expansion)
    local lvl = UnitLevel("player")
    return lvl >= (minLevel or 0) and lvl <= (maxLevel or 100) and (EXPANSION_LEVEL or 2) >= (expansion or 0)
end

local function Visible(id)
    local i = choiceInfo[id]
    return i ~= nil and LevelFits(i[3], i[4], i[8])
end

local function Picked(id)
    local v = cfg().picked[id]
    return v == nil or v == true
end

local function SpecificRows()
    local under = {}
    for _, id in ipairs(order) do
        if id < 0 then under[id] = {}
        elseif Visible(id) then
            local g = choiceInfo[id][9]
            if g and under[g] then table.insert(under[g], id) end
        end
    end
    local out = {}
    for _, id in ipairs(order) do
        if id < 0 and under[id] and #under[id] > 0 then
            out[#out + 1] = { id = id, header = true }
            for _, d in ipairs(under[id]) do out[#out + 1] = { id = d } end
        end
    end
    return out
end

-------------------------------------------------------------------------------
-- Ventana
-------------------------------------------------------------------------------
local frame, roleButtons, leaderBox, gsText = nil, {}, nil, nil
local pages, navButtons = {}, {}
local current = "dungeon"

local function MyRoles()
    local _, tank, healer, dps = GetLFGRoles()
    return { TANK = tank and true or nil, HEALER = healer and true or nil, DAMAGER = dps and true or nil }
end

local function SaveRoles()
    SetLFGRoles(leaderBox:GetChecked() and true or false, roleButtons.TANK.check:GetChecked() and true or false,
        roleButtons.HEALER.check:GetChecked() and true or false, roleButtons.DAMAGER.check:GetChecked() and true or false)
end

local function LoadRoles()
    local leader, tank, healer, dps = GetLFGRoles()
    leaderBox:SetChecked(leader)
    roleButtons.TANK.check:SetChecked(tank)
    roleButtons.HEALER.check:SetChecked(healer)
    roleButtons.DAMAGER.check:SetChecked(dps)
    local canTank, canHeal, canDps = true, true, true
    if GetAvailableRoles then canTank, canHeal, canDps = GetAvailableRoles() end
    local can = { TANK = canTank, HEALER = canHeal, DAMAGER = canDps }
    for role, b in pairs(roleButtons) do
        b.available = can[role]
        if can[role] then b.check:Enable(); b.icon:SetDesaturated(false); b:SetAlpha(1)
        else b.check:Disable(); b.check:SetChecked(false); b.icon:SetDesaturated(true); b:SetAlpha(0.45) end
    end
    if G then
        local gs, ilvl = G.GearScore()
        gsText:SetText(string.format(T.YOUR_GS, "|cffffd100" .. gs .. "|r", ilvl))
    end
end

-------------------------------------------------------------------------------
-- Página: buscador de mazmorras
-------------------------------------------------------------------------------
local D = {}

local function Money(c)
    if not c or c <= 0 then return "" end
    return GetCoinTextureString and GetCoinTextureString(c) or tostring(c)
end

local rewardIcons = {}
function D.UpdateRandom(id)
    local detail = D.detail
    local name, _, _, _, _, _, _, _, _, _, difficulty, _, description = GetLFGDungeonInfo(id)
    detail.title:SetText(name or "")
    detail.desc:SetText(description or "")
    local done, moneyBase, moneyVar, xpBase, xpVar, numRewards = GetLFGDungeonRewards(id)
    local randoms = 4 - GetNumPartyMembers()
    local money, xp = (moneyBase or 0) + (moneyVar or 0) * randoms, (xpBase or 0) + (xpVar or 0) * randoms
    local lines = { "|cffffd100" .. (done and T.NEXT or T.FIRST) .. "|r" }
    if done then lines[#lines + 1] = "|cff999999" .. T.DONE .. "|r" end
    if money > 0 then lines[#lines + 1] = Money(money) end
    if xp > 0 then lines[#lines + 1] = string.format("%d %s", xp, XP or "XP") end
    detail.reward:SetText(table.concat(lines, "\n"))
    for i = 1, math.max(numRewards or 0, #rewardIcons) do
        local b = rewardIcons[i]
        if i <= (numRewards or 0) then
            if not b then
                b = CreateFrame("Button", nil, detail)
                b:SetWidth(36); b:SetHeight(36)
                b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetAllPoints()
                b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal"); b.count:SetPoint("BOTTOMRIGHT", -2, 2)
                b:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetLFGDungeonReward(self.dungeon, self.index)
                    GameTooltip:Show()
                end)
                b:SetScript("OnLeave", GameTooltip_Hide)
                rewardIcons[i] = b
            end
            local _, tex, num = GetLFGDungeonRewardInfo(id, i)
            b.icon:SetTexture(tex); b.count:SetText((num or 0) > 1 and num or "")
            b.dungeon, b.index = id, i
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", detail.reward, "BOTTOMLEFT", (i - 1) * 42, -10)
            b:Show()
        elseif b then
            b:Hide()
        end
    end
    Shown(detail.heroic, difficulty and difficulty > 0)
end

local specRows = {}
function D.SpecRow(i)
    local r = specRows[i]
    if r then return r end
    local child = D.specific.child
    r = CreateFrame("Button", nil, child)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    r:SetPoint("RIGHT", child, "RIGHT", 0, 0)
    r.check = FUI.CreateCheckbox(r, "", function(checked, cb)
        local row = cb:GetParent()
        if not row.id then return end
        if row.header then
            for _, x in ipairs(SpecificRows()) do
                if not x.header and choiceInfo[x.id][9] == row.id then cfg().picked[x.id] = checked and true or false end
            end
        else
            cfg().picked[row.id] = checked and true or false
        end
        D.UpdateSpecific()
    end)
    r.check:SetPoint("LEFT", 4, 0)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
    r.name:SetJustifyH("LEFT")
    r.level = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.level:SetPoint("RIGHT", -8, 0)
    r.lock = r:CreateTexture(nil, "OVERLAY")
    r.lock:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK")
    r.lock:SetWidth(14); r.lock:SetHeight(16)
    r.lock:SetPoint("LEFT", 8, 0)
    r:SetScript("OnEnter", function(self)
        if not self.lockReason then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(self.name:GetText() or "")
        GameTooltip:AddLine(self.lockReason, 1, 0.3, 0.3, true)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", GameTooltip_Hide)
    specRows[i] = r
    return r
end

function D.UpdateSpecific()
    local rows = SpecificRows()
    local mode = GetLFGMode()
    local busy = mode == "queued" or mode == "rolecheck" or mode == "proposal" or not LFD_IsEmpowered()
    for i, row in ipairs(rows) do
        local r = D.SpecRow(i)
        local info = choiceInfo[row.id] or {}
        r.id, r.header, r.lockReason = row.id, row.header, nil
        r.name:SetText(info[1] or "?")
        if row.header then
            r.name:SetFontObject(GameFontNormal)
            r.level:SetText("")
            local all = true
            for _, x in ipairs(rows) do
                if not x.header and (choiceInfo[x.id] or {})[9] == row.id and not locks[x.id] and not Picked(x.id) then all = false end
            end
            r.check:SetChecked(all); r.check:Show(); r.lock:Hide()
            r.name:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
            r.name:SetTextColor(1, 0.82, 0)
        else
            r.name:SetFontObject(GameFontHighlight)
            local lo, hi = info[6] or info[3], info[7] or info[4]
            r.level:SetText(lo and hi and (lo == hi and lo or (lo .. "-" .. hi)) or "")
            local lock = locks[row.id]
            if lock then
                r.check:Hide(); r.lock:Show()
                r.lockReason = T.REASONS[lock] or T.LOCKED
                r.name:SetTextColor(0.5, 0.5, 0.5)
            else
                r.check:Show(); r.lock:Hide()
                r.check:SetChecked(Picked(row.id))
                r.name:SetTextColor(1, 1, 1)
            end
            r.name:SetPoint("LEFT", r.check, "RIGHT", 14, 0)
        end
        Enabled(r.check, not busy)
        r:Show()
    end
    for i = #rows + 1, #specRows do specRows[i]:Hide() end
    D.specific.child:SetHeight(math.max(1, #rows * ROW_H))
end

function D.Select(key)
    selected = key
    for _, b in ipairs(D.list) do b:SetSelected(b.key == key) end
    if key == "specific" then
        D.detail:Hide(); D.specific:Show(); D.UpdateSpecific()
    elseif key then
        D.specific:Hide(); D.detail:Show(); D.UpdateRandom(key)
    end
    D.UpdateStatus()
end

-- Aleatorias: solo las que tocan a tu nivel (las de Clásico y Burning Crusade desaparecen al pasar de expansión)
function D.BuildList()
    for _, b in ipairs(D.list) do b:Hide() end
    local keys = {}
    for i = 1, GetNumRandomDungeons() do
        local id, name = GetLFGRandomDungeonInfo(i)
        if id then
            local _, _, minLevel, maxLevel, _, _, _, expansion = GetLFGDungeonInfo(id)
            if LevelFits(minLevel, maxLevel, expansion) then
                keys[#keys + 1] = { key = id, text = name, off = not IsLFGDungeonJoinable(id) }
            end
        end
    end
    keys[#keys + 1] = { key = "specific", text = SPECIFIC_DUNGEONS }
    for i, k in ipairs(keys) do
        local b = D.list[i]
        if not b then
            b = FUI.CreateCategoryButton(D.listPanel)
            b:SetWidth(D.LIST_W - 14)
            b:SetLabelLeft(10)
            b:SetScript("OnClick", function(self) if not self.off then D.Select(self.key) end end)
            D.list[i] = b
        end
        b.key, b.off = k.key, k.off
        b:SetText(k.off and ("|cff808080" .. k.text .. "|r") or k.text)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", D.listPanel, "TOPLEFT", 7, -10 - (i - 1) * 22)
        b:Show()
    end
    local ok = selected == "specific"
    for _, k in ipairs(keys) do if k.key == selected and not k.off then ok = true end end
    if not ok then
        selected = nil
        for _, k in ipairs(keys) do if not k.off and k.key ~= "specific" then selected = k.key; break end end
        selected = selected or "specific"
    end
end

function D.UpdateStatus()
    if not D.page then return end
    local mode = GetLFGMode()
    local text
    if mode == "queued" then
        local hasData, _, tankNeeds, healerNeeds, dpsNeeds, _, instanceName, _, _, _, _, myWait, queuedTime = GetLFGQueueStats()
        if hasData then
            local found = string.format("%s: |cff66ccff%d/1|r %s  |cff66ff66%d/1|r %s  |cffff6666%d/3|r %s", T.FOUND,
                1 - (tankNeeds or 1), TANK, 1 - (healerNeeds or 1), HEALER, 3 - (dpsNeeds or 3), DAMAGER)
            local elapsed = GetTime() - (queuedTime or GetTime())
            text = (instanceName and (instanceName .. "\n") or "") .. found .. "\n" ..
                string.format(TIME_IN_QUEUE, elapsed >= 60 and SecondsToTime(elapsed) or LESS_THAN_ONE_MINUTE)
            if myWait and myWait > 0 then text = text .. "   " .. string.format(LFG_STATISTIC_AVERAGE_WAIT, SecondsToTime(myWait, false, false, 1)) end
        else
            text = T.QUEUED
        end
    elseif mode == "proposal" then text = T.PROPOSAL
    elseif mode == "rolecheck" then text = T.ROLECHECK
    elseif mode == "lfgparty" or mode == "abandonedInDungeon" then text = T.INPARTY
    else text = T.NOTQUEUED end
    D.status:SetText(text)
    local queued = mode == "queued" or mode == "listed"
    D.join:SetText(queued and LEAVE_QUEUE or FIND_A_GROUP)
    Enabled(D.join, queued or (LFD_IsEmpowered() and mode ~= "proposal" and mode ~= "rolecheck"))
    if selected == "specific" and D.specific:IsShown() then D.UpdateSpecific() end
end

function D.Join()
    local mode = GetLFGMode()
    if mode == "queued" or mode == "listed" then LeaveLFG() return end
    local _, tank, healer, dps = GetLFGRoles()
    if not (tank or healer or dps) then UIErrorsFrame:AddMessage(T.NOROLE, 1, 0.1, 0.1) return end
    ClearAllLFGDungeons()
    if selected == "specific" then
        local n = 0
        for _, row in ipairs(SpecificRows()) do
            if not row.header and not locks[row.id] and Picked(row.id) then SetLFGDungeon(row.id); n = n + 1 end
        end
        if n == 0 then UIErrorsFrame:AddMessage(T.NONE, 1, 0.1, 0.1) return end
    elseif selected then
        SetLFGDungeon(selected)
    end
    JoinLFG()
end

function D.Create(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetAllPoints(parent)
    D.page, D.list, D.LIST_W = p, {}, 220
    D.listPanel = FUI.CreateInnerFrame(p)
    D.listPanel:SetPoint("TOPLEFT", 0, 0)
    D.listPanel:SetPoint("BOTTOMLEFT", 0, 62)
    D.listPanel:SetWidth(D.LIST_W)

    local right = CreateFrame("Frame", nil, p)
    right:SetPoint("TOPLEFT", D.listPanel, "TOPRIGHT", 10, 0)
    right:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 62)
    FUI.AttachBoxBorder(right)
    local detail = CreateFrame("Frame", nil, right)
    detail:SetAllPoints(right)
    detail.title = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    detail.title:SetPoint("TOPLEFT", 30, -14); detail.title:SetPoint("RIGHT", -14, 0); detail.title:SetJustifyH("LEFT")
    detail.heroic = detail:CreateTexture(nil, "OVERLAY")
    detail.heroic:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-HEROIC")
    detail.heroic:SetWidth(16); detail.heroic:SetHeight(20)
    detail.heroic:SetTexCoord(0, 0.5, 0, 0.625)
    detail.heroic:SetPoint("RIGHT", detail.title, "LEFT", -2, 0)
    detail.desc = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    detail.desc:SetPoint("TOPLEFT", 16, -42); detail.desc:SetPoint("RIGHT", -16, 0)
    detail.desc:SetJustifyH("LEFT"); detail.desc:SetJustifyV("TOP")
    detail.reward = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    detail.reward:SetPoint("TOPLEFT", detail.desc, "BOTTOMLEFT", 0, -14); detail.reward:SetJustifyH("LEFT")
    D.detail = detail

    D.specific = MakeScroll(right, "CentinelaUIFinderSpecific")
    D.specific:SetPoint("TOPLEFT", 6, -8)
    D.specific:SetPoint("BOTTOMRIGHT", -26, 8)
    D.specific:Hide()

    D.status = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    D.status:SetPoint("BOTTOMLEFT", 8, 8)
    D.status:SetPoint("RIGHT", p, "RIGHT", -200, 0)
    D.status:SetJustifyH("LEFT"); D.status:SetJustifyV("BOTTOM")
    D.join = FUI.CreateButton(p, FIND_A_GROUP, 180, 28)
    D.join:SetPoint("BOTTOMRIGHT", -6, 14)
    D.join:SetScript("OnClick", D.Join)
    return p
end

function D.Show()
    if RequestLFDPlayerLockInfo then RequestLFDPlayerLockInfo() end
    Refresh(); D.BuildList(); D.Select(selected)
end

-------------------------------------------------------------------------------
-- Página: buscador de bandas
-------------------------------------------------------------------------------
local R = { list = {} }

function R.Select(key)
    R.selected = key
    for _, b in ipairs(R.list) do b:SetSelected(b.key == key) end
    R.Update()
end

function R.Update()
    if not R.page or not G then return end
    local key = R.selected
    local a = G.BY_KEY[key]
    if not a then return end
    local gs, ilvl = G.GearScore()
    R.title:SetText(a.name)
    local col = gs >= a.gs and "|cff33ff33" or "|cffff4040"
    local counts = { TANK = 0, HEALER = 0, DAMAGER = 0 }
    for _, e in pairs(G.queued[key] or {}) do
        if e.gs >= a.gs then
            for _, r in ipairs({ "TANK", "HEALER", "DAMAGER" }) do if e.roles:find(r:sub(1, 1)) then counts[r] = counts[r] + 1 end end
        end
    end
    local q = G.myQueue
    if q and q.act == key and not G.org then
        for r in pairs(q.roles) do counts[r] = counts[r] + 1 end
    end
    local comp = G.Comp(a.size)
    local lines = {
        string.format(T.MIN_GS, a.gs) .. "     " .. col .. string.format(T.YOUR_GS, gs, ilvl) .. "|r",
        string.format("%d %s  ·  %d %s, %d %s, %d %s", a.size, PLAYERS or "", comp.TANK, TANK, comp.HEALER, HEALER, comp.DAMAGER, DAMAGER),
        string.format(T.IN_QUEUE, counts.TANK, counts.HEALER, counts.DAMAGER),
    }
    local f = G.forming[key]
    if f and GetTime() - f.t < 80 then lines[#lines + 1] = "|cffffd100" .. string.format(T.FORMING_BY, f.name, f.gs) .. "|r" end
    R.info:SetText(table.concat(lines, "\n\n"))
    R.status:SetText(G.status or "")
    if G.org then
        R.join:SetText(T.CLOSE_RAID); Enabled(R.join, true)
    elseif q then
        R.join:SetText(T.LEAVE_RAID); Enabled(R.join, true)
    else
        R.join:SetText(T.JOIN_RAID); Enabled(R.join, gs >= a.gs)
    end
    for _, b in ipairs(R.list) do
        local x = G.BY_KEY[b.key]
        b:SetText((q and q.act == b.key and "|cff33ff33> |r" or "") .. x.name .. "  |cff999999" .. x.gs .. "|r")
    end
end

function R.Join()
    if not G then return end
    if G.org then G:CloseRaid() return end
    if G.myQueue then G:LeaveQueue() return end
    local ok, err = G:Queue(R.selected, MyRoles())
    if not ok and err then UIErrorsFrame:AddMessage(err, 1, 0.1, 0.1) end
    R.Update()
end

function R.Create(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetAllPoints(parent)
    R.page = p
    local listPanel = FUI.CreateInnerFrame(p)
    listPanel:SetPoint("TOPLEFT", 0, 0)
    listPanel:SetPoint("BOTTOMLEFT", 0, 62)
    listPanel:SetWidth(300)
    local scroll = MakeScroll(listPanel, "CentinelaUIFinderRaids")
    scroll:SetPoint("TOPLEFT", 6, -8)
    scroll:SetPoint("BOTTOMRIGHT", -24, 8)
    local i = 0
    for _, a in ipairs(G and G.ACTS or {}) do
        if a.raid then
            i = i + 1
            local b = FUI.CreateCategoryButton(scroll.child)
            b:SetWidth(262); b:SetLabelLeft(8)
            b:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
            b.key = a.key
            b:SetScript("OnClick", function(self) R.Select(self.key) end)
            R.list[#R.list + 1] = b
        end
    end
    scroll.child:SetHeight(i * 22)

    local right = CreateFrame("Frame", nil, p)
    right:SetPoint("TOPLEFT", listPanel, "TOPRIGHT", 10, 0)
    right:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", 0, 62)
    FUI.AttachBoxBorder(right)
    R.title = right:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    R.title:SetPoint("TOPLEFT", 16, -14); R.title:SetPoint("RIGHT", -16, 0); R.title:SetJustifyH("LEFT")
    R.info = right:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    R.info:SetPoint("TOPLEFT", 16, -48); R.info:SetPoint("RIGHT", -16, 0); R.info:SetJustifyH("LEFT")
    local help = right:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    help:SetPoint("BOTTOMLEFT", 16, 14); help:SetPoint("RIGHT", -16, 0); help:SetJustifyH("LEFT")
    help:SetTextColor(0.75, 0.75, 0.75)
    help:SetText(T.RAID_HELP)

    R.status = p:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    R.status:SetPoint("BOTTOMLEFT", 8, 8)
    R.status:SetPoint("RIGHT", p, "RIGHT", -200, 0)
    R.status:SetJustifyH("LEFT"); R.status:SetJustifyV("BOTTOM")
    R.join = FUI.CreateButton(p, T.JOIN_RAID, 180, 28)
    R.join:SetPoint("BOTTOMRIGHT", -6, 14)
    R.join:SetScript("OnClick", R.Join)
    R.selected = (G and G.myQueue and G.myQueue.act) or "ICC10N"
    return p
end

function R.Show() R.Select(R.selected) end

-------------------------------------------------------------------------------
-- Página: grupos personalizados
-------------------------------------------------------------------------------
local P = { rows = {}, appRows = {}, actButtons = {} }

local function NeedIcons(row, need)
    for i, r in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
        local ic, tx = row.need[i], row.needText[i]
        ic:SetTexCoord(GetTexCoordsForRole(r))
        local n = need[r] or 0
        tx:SetText(n > 0 and n or "")
        ic:SetDesaturated(n <= 0); ic:SetAlpha(n > 0 and 1 or 0.35)
    end
end

function P.Row(i)
    local r = P.rows[i]
    if r then return r end
    local child = P.scroll.child
    r = CreateFrame("Frame", nil, child)
    r:SetHeight(46)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * 48)
    r:SetPoint("RIGHT", child, "RIGHT", 0, 0)
    FUI.AttachBoxBorder(r, { 0, 0, 0, 0.25 })
    r.title = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.title:SetPoint("TOPLEFT", 12, -8); r.title:SetPoint("RIGHT", -290, 0); r.title:SetJustifyH("LEFT")
    r.sub = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.sub:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -4); r.sub:SetPoint("RIGHT", -290, 0); r.sub:SetJustifyH("LEFT")
    r.sub:SetTextColor(0.75, 0.75, 0.75)
    r.members = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.members:SetPoint("RIGHT", -230, 0)
    r.need, r.needText = {}, {}
    for k = 1, 3 do
        local ic = RoleIcon(r, 18)
        ic:SetPoint("RIGHT", -200 + (k - 1) * 30 - 60, 0)
        local tx = r:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        tx:SetPoint("LEFT", ic, "RIGHT", 1, 0)
        r.need[k], r.needText[k] = ic, tx
    end
    r.button = FUI.CreateButton(r, T.APPLY, 110, 24)
    r.button:SetPoint("RIGHT", -8, 0)
    r.button:SetScript("OnClick", function(self)
        local gid = self:GetParent().gid
        local state = G.applied[gid]
        if state == "pending" then G:CancelApply(gid) else G:Apply(gid, MyRoles(), "") end
    end)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        local l = G.listings[self.gid]
        if not l or l.note == "" then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(l.title ~= "" and l.title or G.BY_KEY[l.act].name, 1, 0.82, 0)
        GameTooltip:AddLine(l.note, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", GameTooltip_Hide)
    P.rows[i] = r
    return r
end

function P.UpdateBrowse()
    local q = (P.search:GetText() or ""):lower()
    if q == SEARCH:lower() or q == T.SEARCH:lower() then q = "" end
    local gs = G.GearScore()
    local list = {}
    for _, l in pairs(G.listings) do
        local a = G.BY_KEY[l.act]
        local hay = (l.title .. " " .. a.name .. " " .. l.leader):lower()
        if (q == "" or hay:find(q, 1, true)) and (not P.onlyMine:GetChecked() or gs >= l.minGs) then list[#list + 1] = l end
    end
    table.sort(list, function(a, b) return a.t > b.t end)
    for i, l in ipairs(list) do
        local r = P.Row(i)
        local a = G.BY_KEY[l.act]
        r.gid = l.gid
        r.title:SetText(l.title ~= "" and l.title or a.name)
        r.sub:SetText(string.format(T.LEADER_BY, a.name, l.leader, l.minGs))
        r.members:SetText(string.format(T.MEMBERS, l.cur, l.max))
        NeedIcons(r, l.need)
        local state = G.applied[l.gid]
        r.button:SetText(state == "pending" and T.CANCEL or state == "invited" and T.INVITED or state == "declined" and T.DECLINED or T.APPLY)
        Enabled(r.button, state ~= "invited" and state ~= "declined" and gs >= l.minGs and not G.myListing)
        r:Show()
    end
    for i = #list + 1, #P.rows do P.rows[i]:Hide() end
    P.scroll.child:SetHeight(math.max(1, #list * 48))
    Shown(P.empty, #list == 0)
end

function P.AppRow(i)
    local r = P.appRows[i]
    if r then return r end
    local child = P.appScroll.child
    r = CreateFrame("Frame", nil, child)
    r:SetHeight(30)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * 32)
    r:SetPoint("RIGHT", child, "RIGHT", 0, 0)
    FUI.AttachBoxBorder(r, { 0, 0, 0, 0.25 })
    r.role = RoleIcon(r, 20)
    r.role:SetPoint("LEFT", 8, 0)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.role, "RIGHT", 6, 0); r.name:SetWidth(150); r.name:SetJustifyH("LEFT")
    r.gs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.gs:SetPoint("LEFT", r.name, "RIGHT", 6, 0); r.gs:SetWidth(120); r.gs:SetJustifyH("LEFT")
    r.comment = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.comment:SetPoint("LEFT", r.gs, "RIGHT", 6, 0); r.comment:SetPoint("RIGHT", -200, 0); r.comment:SetJustifyH("LEFT")
    r.invite = FUI.CreateButton(r, T.INVITE, 90, 22)
    r.invite:SetPoint("RIGHT", -100, 0)
    r.invite:SetScript("OnClick", function(self) G:InviteApplicant(self:GetParent().who) end)
    r.decline = FUI.CreateButton(r, T.DECLINE, 90, 22)
    r.decline:SetPoint("RIGHT", -6, 0)
    r.decline:SetScript("OnClick", function(self) G:DeclineApplicant(self:GetParent().who) end)
    P.appRows[i] = r
    return r
end

function P.UpdateMine()
    local l = G.myListing
    Shown(P.form, not l)
    Shown(P.listed, l ~= nil)
    if not l then
        for _, b in ipairs(P.actButtons) do b:SetSelected(b.key == P.act) end
        local a = G.BY_KEY[P.act]
        P.actName:SetText(a and a.name or T.PICK_ACT)
        Enabled(P.create, a ~= nil)
        return
    end
    local a = G.BY_KEY[l.act]
    P.listedTitle:SetText((l.title ~= "" and l.title or a.name) .. "  |cff999999(" .. a.name .. ")|r")
    P.listedInfo:SetText(T.LISTED .. "   " .. string.format(T.MEMBERS, GetNumRaidMembers() > 0 and GetNumRaidMembers() or GetNumPartyMembers() + 1, l.max) ..
        "   " .. T.NEED .. ": " .. l.need.TANK .. " " .. TANK .. ", " .. l.need.HEALER .. " " .. HEALER .. ", " .. l.need.DAMAGER .. " " .. DAMAGER)
    local names = {}
    for name in pairs(G.applicants) do names[#names + 1] = name end
    table.sort(names, function(x, y) return G.applicants[x].t < G.applicants[y].t end)
    for i, name in ipairs(names) do
        local ap = G.applicants[name]
        local r = P.AppRow(i)
        r.who = name
        local first = ap.roles:sub(1, 1)
        local role = (first == "T" and "TANK") or (first == "H" and "HEALER") or "DAMAGER"
        r.role:SetTexCoord(GetTexCoordsForRole(role))
        r.name:SetText(ClassColor(ap.class) .. name .. "|r")
        r.gs:SetText("GS " .. ap.gs .. "  |cff999999" .. ap.ilvl .. "|r")
        r.comment:SetText(ap.comment or "")
        r.invite:SetText(ap.status == "invited" and T.INVITED or T.INVITE)
        Enabled(r.invite, ap.status ~= "invited")
        r:Show()
    end
    for i = #names + 1, #P.appRows do P.appRows[i]:Hide() end
    P.appScroll.child:SetHeight(math.max(1, #names * 32))
    Shown(P.noApps, #names == 0)
end

function P.Tab(which)
    P.view = which
    P.tabBrowse:SetSelected(which == "browse"); P.tabMine:SetSelected(which == "mine")
    -- (4.2) las pestañas siempre por encima de las cajas de debajo (antes quedaban tapadas por el fondo)
    local lvl = P.page:GetFrameLevel() + 12
    P.tabBrowse:SetFrameLevel(lvl); P.tabMine:SetFrameLevel(lvl)
    Shown(P.browse, which == "browse"); Shown(P.mine, which == "mine")
    if which == "browse" then G:RequestListings(); P.UpdateBrowse() else P.UpdateMine() end
end

local function Field(parent, label, width)
    local l = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    l:SetText(label); l:SetJustifyH("LEFT")
    local e = FUI.CreateEditBox(parent, width, 24)
    e:SetAutoFocus(false)
    e:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -4)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnEnterPressed", e.ClearFocus)
    return l, e
end

function P.Create(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetAllPoints(parent)
    P.page = p
    P.tabBrowse = FUI.CreateTab(p); P.tabBrowse:SetTabText(T.BROWSE)
    P.tabBrowse:SetPoint("TOPLEFT", 6, 0)
    P.tabBrowse:SetScript("OnClick", function() P.Tab("browse") end)
    P.tabMine = FUI.CreateTab(p); P.tabMine:SetTabText(T.MINE)
    P.tabMine:SetPoint("LEFT", P.tabBrowse, "RIGHT", 4, 0)
    P.tabMine:SetScript("OnClick", function() P.Tab("mine") end)

    -- Buscar grupo
    local browse = CreateFrame("Frame", nil, p)
    browse:SetPoint("TOPLEFT", 0, -36); browse:SetPoint("BOTTOMRIGHT", 0, 0)
    P.browse = browse
    P.search = FUI.CreateSearchBox(browse, 260, T.SEARCH)
    P.search:SetHeight(22)
    P.search:SetPoint("TOPLEFT", 6, -4)
    P.search:HookScript("OnTextChanged", function() P.UpdateBrowse() end)
    P.onlyMine = FUI.CreateCheckbox(browse, T.ONLY_MINE, function() P.UpdateBrowse() end)
    P.onlyMine:SetPoint("LEFT", P.search, "RIGHT", 16, 0)
    local refresh = FUI.CreateButton(browse, T.REFRESH, 120, 24)
    refresh:SetPoint("TOPRIGHT", -6, -3)
    refresh:SetScript("OnClick", function() G.lastRequest = nil; G:RequestListings() end)
    local box = FUI.CreateInnerFrame(browse)
    box:SetPoint("TOPLEFT", 0, -34); box:SetPoint("BOTTOMRIGHT", 0, 0)
    P.scroll = MakeScroll(box, "CentinelaUIFinderGroups")
    P.scroll:SetPoint("TOPLEFT", 8, -8); P.scroll:SetPoint("BOTTOMRIGHT", -26, 8)
    P.empty = box:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    P.empty:SetPoint("CENTER"); P.empty:SetText(T.NO_GROUPS)

    -- Mi grupo
    local mine = CreateFrame("Frame", nil, p)
    mine:SetPoint("TOPLEFT", 0, -36); mine:SetPoint("BOTTOMRIGHT", 0, 0)
    P.mine = mine
    local form = CreateFrame("Frame", nil, mine)
    form:SetAllPoints(mine)
    P.form = form
    local acts = FUI.CreateInnerFrame(form)
    acts:SetPoint("TOPLEFT", 0, 0); acts:SetPoint("BOTTOMLEFT", 0, 0); acts:SetWidth(300)
    local as = MakeScroll(acts, "CentinelaUIFinderActs")
    as:SetPoint("TOPLEFT", 6, -8); as:SetPoint("BOTTOMRIGHT", -24, 8)
    for i, a in ipairs(G and G.ACTS or {}) do
        local b = FUI.CreateCategoryButton(as.child)
        b:SetWidth(262); b:SetLabelLeft(8)
        b:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
        b.key = a.key
        b:SetText(a.name)
        b:SetScript("OnClick", function(self)
            P.act = self.key
            local x = G.BY_KEY[self.key]
            local c = G.Comp(x.size)
            P.minGs:SetText(tostring(x.gs)); P.tank:SetText(tostring(c.TANK)); P.heal:SetText(tostring(c.HEALER)); P.dps:SetText(tostring(c.DAMAGER))
            P.UpdateMine()
        end)
        P.actButtons[i] = b
    end
    as.child:SetHeight(#P.actButtons * 22)

    local fr = CreateFrame("Frame", nil, form)
    fr:SetPoint("TOPLEFT", acts, "TOPRIGHT", 10, 0); fr:SetPoint("BOTTOMRIGHT", 0, 0)
    FUI.AttachBoxBorder(fr)
    P.actName = fr:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    P.actName:SetPoint("TOPLEFT", 16, -14)
    local l1, title = Field(fr, T.TITLE, 360); l1:SetPoint("TOPLEFT", 16, -50)
    title:SetMaxLetters(40)
    local l2, note = Field(fr, T.NOTE, 360); l2:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
    note:SetMaxLetters(70)
    local l3, minGs = Field(fr, string.format(T.MIN_GS, 0):gsub("%d+", ""):gsub(":%s*$", ""), 90); l3:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -12)
    minGs:SetNumeric(true); minGs:SetMaxLetters(4)
    local l4, tank = Field(fr, TANK, 50); l4:SetPoint("TOPLEFT", minGs, "BOTTOMLEFT", 0, -12)
    local l5, heal = Field(fr, HEALER, 50); l5:SetPoint("LEFT", l4, "RIGHT", 70, 0)
    local l6, dps = Field(fr, DAMAGER, 50); l6:SetPoint("LEFT", l5, "RIGHT", 70, 0)
    for _, e in ipairs({ tank, heal, dps }) do e:SetNumeric(true); e:SetMaxLetters(2) end
    P.title, P.note, P.minGs, P.tank, P.heal, P.dps = title, note, minGs, tank, heal, dps
    P.create = FUI.CreateButton(fr, T.CREATE, 180, 28)
    P.create:SetPoint("BOTTOMRIGHT", -14, 14)
    P.create:SetScript("OnClick", function()
        G:CreateListing({ act = P.act, title = title:GetText(), note = note:GetText(), minGs = tonumber(minGs:GetText()) or 0,
                          tank = tonumber(tank:GetText()) or 0, heal = tonumber(heal:GetText()) or 0, dps = tonumber(dps:GetText()) or 0 })
        P.UpdateMine()
    end)

    local listed = CreateFrame("Frame", nil, mine)
    listed:SetAllPoints(mine)
    P.listed = listed
    P.listedTitle = listed:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    P.listedTitle:SetPoint("TOPLEFT", 8, -6); P.listedTitle:SetPoint("RIGHT", -200, 0); P.listedTitle:SetJustifyH("LEFT")
    P.listedInfo = listed:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    P.listedInfo:SetPoint("TOPLEFT", P.listedTitle, "BOTTOMLEFT", 0, -6); P.listedInfo:SetJustifyH("LEFT")
    local delist = FUI.CreateButton(listed, T.DELIST, 170, 26)
    delist:SetPoint("TOPRIGHT", -6, -4)
    delist:SetScript("OnClick", function() G:Delist(); P.UpdateMine() end)
    local appBox = FUI.CreateInnerFrame(listed)
    appBox:SetPoint("TOPLEFT", 0, -58); appBox:SetPoint("BOTTOMRIGHT", 0, 0)
    local appTitle = appBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    appTitle:SetPoint("TOPLEFT", 14, -10); appTitle:SetText(T.APPLICANTS)
    P.appScroll = MakeScroll(appBox, "CentinelaUIFinderApplicants")
    P.appScroll:SetPoint("TOPLEFT", 8, -30); P.appScroll:SetPoint("BOTTOMRIGHT", -26, 8)
    P.noApps = appBox:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    P.noApps:SetPoint("CENTER"); P.noApps:SetText(T.NO_APPLICANTS)
    return p
end

function P.Show() P.Tab(P.view or (G.myListing and "mine" or "browse")) end
function P.Update() if P.view == "mine" then P.UpdateMine() else P.UpdateBrowse() end end

-------------------------------------------------------------------------------
-- Marco y navegación
-------------------------------------------------------------------------------
local PAGES = {
    { key = "dungeon", mod = D, icon = "Interface\\Icons\\INV_Misc_GroupLooking", title = "NAV_DUNGEON" },
    { key = "raid", mod = R, icon = "Interface\\Icons\\Achievement_Boss_LichKing", title = "NAV_RAID", needs = true },
    { key = "premade", mod = P, icon = "Interface\\Icons\\INV_Misc_GroupNeedMore", title = "NAV_PREMADE", needs = true },
}

local function SelectPage(key)
    current = key
    for _, def in ipairs(PAGES) do
        local on = def.key == key
        Shown(pages[def.key], on)
        local b = navButtons[def.key]
        if b then Shown(b.selected, on) end
    end
    for _, def in ipairs(PAGES) do if def.key == key and def.mod.Show then def.mod.Show() end end
end

local function NavButton(parent, def, i)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(76)
    b:SetPoint("TOPLEFT", 8, -10 - (i - 1) * 84)
    b:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
    FUI.AttachBoxBorder(b, { 0.05, 0.05, 0.06, 0.85 })
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetWidth(52); b.icon:SetHeight(52); b.icon:SetPoint("LEFT", 10, 0)
    b.icon:SetTexture(def.icon); b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.ring = b:CreateTexture(nil, "OVERLAY")
    b.ring:SetTexture("Interface\\AddOns\\Centinela_UI\\Media\\forever_ring")
    b.ring:SetPoint("TOPLEFT", b.icon, "TOPLEFT", -7, 7); b.ring:SetPoint("BOTTOMRIGHT", b.icon, "BOTTOMRIGHT", 7, -7)
    b.title = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.title:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 12, -6); b.title:SetPoint("RIGHT", -8, 0); b.title:SetJustifyH("LEFT")
    b.title:SetText(T[def.title])
    b.sub = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.sub:SetPoint("TOPLEFT", b.title, "BOTTOMLEFT", 0, -4); b.sub:SetPoint("RIGHT", -8, 0); b.sub:SetJustifyH("LEFT")
    b.sub:SetText(T[def.title .. "_SUB"]); b.sub:SetTextColor(0.8, 0.8, 0.8)
    b.selected = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.selected:SetTexture("Interface\\Buttons\\WHITE8X8")
    b.selected:SetPoint("TOPLEFT", 3, -3); b.selected:SetPoint("BOTTOMRIGHT", -3, 3)
    b.selected:SetVertexColor(0.95, 0.75, 0.25, 0.18)
    b.selected:Hide()
    b:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
    b:GetHighlightTexture():SetAlpha(0.25)
    if def.needs and not G then b:Disable(); b:SetAlpha(0.5) end
    b:SetScript("OnClick", function() PlaySound("igMainMenuOptionCheckBoxOn"); SelectPage(def.key) end)
    navButtons[def.key] = b
    return b
end

local function Create()
    frame = FUI.CreateWindow("CentinelaUIFinder", UIParent, { title = LOOKING_FOR_DUNGEON, width = W, height = H })
    frame:SetWidth(W); frame:SetHeight(H)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    tinsert(UISpecialFrames, "CentinelaUIFinder")
    local content = frame.Content

    local nav = FUI.CreateInnerFrame(content)
    nav:SetPoint("TOPLEFT", 6, -6); nav:SetPoint("BOTTOMLEFT", 6, 6); nav:SetWidth(NAV_W)
    for i, def in ipairs(PAGES) do NavButton(nav, def, i) end

    local main = CreateFrame("Frame", nil, content)
    main:SetPoint("TOPLEFT", nav, "TOPRIGHT", 12, 0)
    main:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -8, 6)

    -- Roles (comunes a los tres apartados)
    local rolesBox = CreateFrame("Frame", nil, main)
    rolesBox:SetPoint("TOPLEFT", 0, 0); rolesBox:SetPoint("TOPRIGHT", 0, 0); rolesBox:SetHeight(76)
    local rt = rolesBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rt:SetPoint("TOPLEFT", 6, -2); rt:SetText(T.ROLES)
    gsText = rolesBox:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    gsText:SetPoint("TOPRIGHT", -6, -2)
    for i, r in ipairs(ROLES) do
        local b = CreateFrame("Frame", nil, rolesBox)
        b:SetWidth(130); b:SetHeight(54)
        b:SetPoint("TOPLEFT", 6 + (i - 1) * 140, -18)
        b.icon = RoleIcon(b, 46); b.icon:SetPoint("LEFT")
        b.icon:SetTexCoord(GetTexCoordsForRole(r[1]))
        b.check = FUI.CreateCheckbox(b, r[2], function() SaveRoles() end)
        b.check:SetPoint("LEFT", b.icon, "RIGHT", 2, 0)
        roleButtons[r[1]] = b
    end
    leaderBox = FUI.CreateCheckbox(rolesBox, T.LEADER, function() SaveRoles() end)
    leaderBox:SetPoint("TOPLEFT", 6 + 3 * 140, -34)
    local div = FUI.CreateDivider(main)
    div:SetPoint("TOPLEFT", rolesBox, "BOTTOMLEFT", 0, -2)
    div:SetPoint("TOPRIGHT", rolesBox, "BOTTOMRIGHT", 0, -2)

    local holder = CreateFrame("Frame", nil, main)
    holder:SetPoint("TOPLEFT", rolesBox, "BOTTOMLEFT", 0, -12)
    holder:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", 0, 0)
    pages.dungeon = D.Create(holder)
    if G then
        pages.raid = R.Create(holder)
        pages.premade = P.Create(holder)
        G:On(function()
            if not frame or not frame:IsShown() then return end
            if current == "raid" then R.Update() elseif current == "premade" then P.Update() end
        end)
    end

    frame:SetScript("OnShow", function()
        LoadRoles()
        SelectPage(current)
        PlaySound("igCharacterInfoOpen")
    end)
    frame:SetScript("OnHide", function() PlaySound("igCharacterInfoClose") end)
    frame:SetScript("OnUpdate", function(self, e)
        self.acc = (self.acc or 0) + e
        if self.acc > 1 then
            self.acc = 0
            if current == "dungeon" then D.UpdateStatus() end
        end
    end)
    FUI.EnforceLayering(frame)
end

function F:Toggle(page)
    if not frame then Create() end
    if page and pages[page] then
        current = page
        if frame:IsShown() then SelectPage(page) return end
    elseif frame:IsShown() then
        frame:Hide() return
    end
    frame:Show()
end
function F:Show(page) if not frame then Create() end if page then current = page end frame:Show() end
function F:Hide() if frame then frame:Hide() end end

-------------------------------------------------------------------------------
-- Sustituir la ventana de Blizzard
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        for _, e in ipairs({ "LFG_UPDATE", "LFG_QUEUE_STATUS_UPDATE", "LFG_LOCK_INFO_RECEIVED", "LFG_ROLE_UPDATE",
                             "LFG_UPDATE_RANDOM_INFO", "PARTY_MEMBERS_CHANGED", "PLAYER_LEVEL_UP", "LFG_ROLE_CHECK_SHOW",
                             "LFG_ROLE_CHECK_HIDE", "LFG_PROPOSAL_SHOW", "LFG_PROPOSAL_FAILED", "LFG_PROPOSAL_SUCCEEDED",
                             "PLAYER_EQUIPMENT_CHANGED" }) do
            self:RegisterEvent(e)
        end
        if LFDParentFrame then
            LFDParentFrame:HookScript("OnShow", function(p)
                if not enabled() or p.fromGossip then return end
                -- cerrarla dentro de su propio ShowUIPanel volvería a entrar al gestor de ventanas: un fotograma después
                addon:After(0, function()
                    if not LFDParentFrame:IsShown() or InCombatLockdown() then return end
                    HideUIPanel(LFDParentFrame)
                    F:Toggle()
                end)
            end)
        end
        return
    end
    if not frame or not frame:IsShown() then return end
    if event == "PLAYER_EQUIPMENT_CHANGED" then
        LoadRoles(); if current == "raid" then R.Update() end
    elseif current ~= "dungeon" then
        return
    elseif event == "LFG_LOCK_INFO_RECEIVED" or event == "PLAYER_LEVEL_UP" or event == "LFG_UPDATE_RANDOM_INFO" then
        Refresh(); D.BuildList(); D.Select(selected)
    elseif event == "LFG_ROLE_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
        LoadRoles(); D.UpdateStatus()
        if selected ~= "specific" and selected then D.UpdateRandom(selected) end
    else
        D.UpdateStatus()
    end
end)

-- con Wargames Buscador de Bandas activo, /buscador es suyo; esta ventana sigue en /finder y en su botón
SLASH_CENTINELAUIINDER1 = "/finder"
if not (addon.CUI and addon.CUI.AddonActive and addon.CUI.AddonActive("WargamesBuscadorBandas")) then
    SLASH_CENTINELAUIINDER2 = "/buscador"
end
SlashCmdList.CENTINELAUIINDER = function(msg)
    msg = (msg or ""):lower()
    if msg:find("blizz") then
        cfg().enabled = not enabled()
        print("|cff33ccffCentinela|r " .. (enabled() and T.BLIZZ_OFF or T.BLIZZ_ON))
        return
    end
    if msg:find("banda") or msg:find("raid") then F:Show("raid") return end
    if msg:find("grupo") or msg:find("group") then F:Show("premade") return end
    F:Toggle()
end

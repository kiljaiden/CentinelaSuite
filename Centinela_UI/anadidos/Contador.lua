--[[
    Centinela UI - Contador de cola (3.3.5)
    Un marco pequeño con el diseño Forever que sale mientras estás en cola en el buscador de mazmorras
    (el del servidor) o en el buscador de bandas de Centinela (Grupos.lua):
      * reloj grande con el tiempo en cola y, debajo, la espera media del servidor
      * tanques, sanadores y daño encontrados (mazmorras) o la banda que buscas con tu GS (bandas)
      * comprobación de roles y «¡Grupo listo!» con brillo y sonido
    Clic: abre el buscador en su apartado. Clic derecho: salir de la cola. Mayús + arrastrar: moverlo.
    Se apaga con cenQueueTimer = false en el perfil de Forever.
]]
local addon = Centinela_UI
if not addon or not addon.ForeverUI then return end
local FUI = addon.ForeverUI

local isES = GetLocale() == "esES" or GetLocale() == "esMX"
local T = isES and {
    DUNGEON = "Buscador de mazmorras", RAID = "Buscador de bandas", QUEUED = "En cola", ROLECHECK = "Comprobando roles...",
    PROPOSAL = "¡Grupo listo!", AVG = "Espera media: %s", NOAVG = "Calculando la espera...", FOUND = "Encontrados",
    HINT = "Clic: abrir el buscador\nClic derecho: salir de la cola\nMayús + arrastrar: mover", GS = "Tu GS %d · mín. %d",
} or {
    DUNGEON = "Dungeon Finder", RAID = "Raid Finder", QUEUED = "Queued", ROLECHECK = "Checking roles...",
    PROPOSAL = "Group ready!", AVG = "Average wait: %s", NOAVG = "Estimating wait...", FOUND = "Found",
    HINT = "Click: open the finder\nRight-click: leave the queue\nShift + drag: move", GS = "Your GS %d · min. %d",
}
local ROLE_TEX = "Interface\\LFGFrame\\UI-LFG-ICON-ROLES"

local function cfg()
    local p = addon.db and addon.db.profile
    return p or {}
end
local function enabled() return cfg().cenQueueTimer ~= false end

local function Clock(s)
    s = math.max(0, math.floor(s or 0))
    if s >= 3600 then return string.format("%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60) end
    return string.format("%d:%02d", s / 60, s % 60)
end

-------------------------------------------------------------------------------
-- Marco
-------------------------------------------------------------------------------
local f = CreateFrame("Button", "CentinelaUIQueueTimer", UIParent)
f:SetWidth(230); f:SetHeight(86)
f:SetPoint("TOP", UIParent, "TOP", 0, -150)
f:SetFrameStrata("MEDIUM")
f:SetClampedToScreen(true); f:SetMovable(true)
f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
f:RegisterForDrag("LeftButton")
f:Hide()
FUI.AttachBoxBorder(f, { 0.035, 0.032, 0.03, 0.94 })

f.icon = f:CreateTexture(nil, "ARTWORK")
f.icon:SetWidth(40); f.icon:SetHeight(40); f.icon:SetPoint("TOPLEFT", 10, -10)
f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
f.ring = f:CreateTexture(nil, "OVERLAY")
f.ring:SetTexture("Interface\\AddOns\\Centinela_UI\\Media\\forever_ring")
f.ring:SetPoint("TOPLEFT", f.icon, "TOPLEFT", -6, 6); f.ring:SetPoint("BOTTOMRIGHT", f.icon, "BOTTOMRIGHT", 6, -6)

f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
f.title:SetPoint("TOPLEFT", f.icon, "TOPRIGHT", 10, 1); f.title:SetPoint("RIGHT", -8, 0); f.title:SetJustifyH("LEFT")
f.clock = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
f.clock:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -2)
f.clock:SetFont(STANDARD_TEXT_FONT, 22, "OUTLINE")
f.state = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
f.state:SetPoint("LEFT", f.clock, "RIGHT", 8, -2); f.state:SetPoint("RIGHT", -8, 0); f.state:SetJustifyH("LEFT")
f.sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
f.sub:SetPoint("BOTTOMLEFT", 12, 10); f.sub:SetJustifyH("LEFT"); f.sub:SetTextColor(0.8, 0.8, 0.8)

-- tanques, sanadores y daño encontrados
f.roles = {}
for i, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
    local r = CreateFrame("Frame", nil, f)
    r:SetWidth(40); r:SetHeight(18)
    r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8 - (3 - i) * 42, 8)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetTexture(ROLE_TEX)
    r.icon:SetWidth(18); r.icon:SetHeight(18); r.icon:SetPoint("LEFT")
    r.icon:SetTexCoord(GetTexCoordsForRole(role))
    r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.text:SetPoint("LEFT", r.icon, "RIGHT", 2, 0)
    f.roles[role] = r
end

-- brillo de «¡Grupo listo!»
f.glow = f:CreateTexture(nil, "BACKGROUND", nil, 2)
f.glow:SetTexture("Interface\\Buttons\\WHITE8X8"); f.glow:SetBlendMode("ADD")
f.glow:SetPoint("TOPLEFT", 2, -2); f.glow:SetPoint("BOTTOMRIGHT", -2, 2)
f.glow:SetVertexColor(1, 0.82, 0.25, 0); f.glow:Hide()

f:SetScript("OnDragStart", function(self) if IsShiftKeyDown() then self:StartMoving() end end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    cfg().cenQueueTimerPos = { p, rp, x, y }
end)
f:SetScript("OnClick", function(self, button)
    if button == "RightButton" then
        if self.kind == "raid" and addon.Groups then addon.Groups:LeaveQueue()
        elseif GetLFGMode() == "queued" or GetLFGMode() == "listed" then LeaveLFG() end
        return
    end
    if addon.Finder then addon.Finder:Show(self.kind == "raid" and "raid" or "dungeon") end
end)
f:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:AddLine(self.title:GetText() or "", 1, 0.82, 0)
    GameTooltip:AddLine(T.HINT, 0.9, 0.9, 0.9)
    GameTooltip:Show()
end)
f:SetScript("OnLeave", function() GameTooltip:Hide() end)

-------------------------------------------------------------------------------
-- Estado
-------------------------------------------------------------------------------
local lastMode
local function RolesShown(on) for _, r in pairs(f.roles) do if on then r:Show() else r:Hide() end end end

local function Update()
    if not enabled() then f:Hide() return end
    local mode = GetLFGMode and GetLFGMode()
    local G = addon.Groups
    local raid = G and G.myQueue
    if mode == "queued" or mode == "rolecheck" or mode == "proposal" then
        f.kind = "dungeon"
        f.icon:SetTexture("Interface\\Icons\\INV_Misc_GroupLooking")
        f.title:SetText(T.DUNGEON)
        local hasData, _, tankNeeds, healerNeeds, dpsNeeds, _, instanceName, averageWait, _, _, _, myWait, queuedTime = GetLFGQueueStats()
        local wait = (myWait and myWait > 0 and myWait) or (averageWait and averageWait > 0 and averageWait)
        if mode == "proposal" then
            f.clock:SetText(T.PROPOSAL); f.clock:SetTextColor(0.4, 1, 0.4); f.state:SetText("")
        elseif mode == "rolecheck" then
            f.clock:SetText(T.ROLECHECK); f.clock:SetTextColor(1, 0.82, 0); f.state:SetText("")
        else
            f.clock:SetText(Clock(GetTime() - (queuedTime or f.since or GetTime()))); f.clock:SetTextColor(1, 1, 1)
            f.state:SetText(T.QUEUED)
        end
        f.sub:SetText(wait and string.format(T.AVG, Clock(wait)) or (instanceName or T.NOAVG))
        if hasData then
            f.roles.TANK.text:SetText((1 - (tankNeeds or 1)) .. "/1")
            f.roles.HEALER.text:SetText((1 - (healerNeeds or 1)) .. "/1")
            f.roles.DAMAGER.text:SetText((3 - (dpsNeeds or 3)) .. "/3")
            RolesShown(true)
        else
            RolesShown(false)
        end
        if mode == "proposal" and lastMode ~= "proposal" then
            PlaySoundFile("Sound\\Interface\\ReadyCheck.wav")
            f.glow:Show(); f.pulse = 0
        elseif mode ~= "proposal" then
            f.glow:Hide(); f.pulse = nil
        end
        lastMode = mode
        if not f:IsShown() then f.since = f.since or GetTime(); f:Show() end
        return
    end
    lastMode = mode
    if raid then
        f.kind = "raid"
        local a = G.BY_KEY and G.BY_KEY[raid.act]
        f.icon:SetTexture("Interface\\Icons\\Achievement_Boss_LichKing")
        f.title:SetText(T.RAID .. (a and (" · " .. a.name) or ""))
        f.clock:SetText(Clock(GetTime() - (raid.since or GetTime()))); f.clock:SetTextColor(1, 1, 1)
        f.state:SetText(T.QUEUED)
        local gs = G.GearScore and G.GearScore() or 0
        f.sub:SetText(a and string.format(T.GS, gs, a.gs or 0) or (G.status or ""))
        RolesShown(false)
        f.glow:Hide()
        if not f:IsShown() then f:Show() end
        return
    end
    f.since = nil
    f:Hide()
end
addon.QueueTimer = { Update = Update, frame = f }

local acc = 0
f:SetScript("OnUpdate", function(self, e)
    acc = acc + e
    if self.pulse then
        self.pulse = self.pulse + e
        self.glow:SetVertexColor(1, 0.82, 0.25, 0.10 + 0.10 * math.sin(self.pulse * 6))
    end
    if acc >= 0.5 then acc = 0; Update() end
end)

-- el OnUpdate solo corre con el marco visible: los eventos lo encienden
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "LFG_UPDATE", "LFG_QUEUE_STATUS_UPDATE", "LFG_ROLE_CHECK_SHOW", "LFG_ROLE_CHECK_HIDE",
                     "LFG_PROPOSAL_SHOW", "LFG_PROPOSAL_FAILED", "LFG_PROPOSAL_SUCCEEDED", "PARTY_MEMBERS_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        local pos = cfg().cenQueueTimerPos
        if pos then f:ClearAllPoints(); f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) end
        if addon.Groups and addon.Groups.On then addon.Groups:On(Update) end
    end
    Update()
end)

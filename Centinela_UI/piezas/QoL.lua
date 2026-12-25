--[[
    Centinela Suite - Mejoras (3.8)
    Pequenas ayudas de juego reunidas en un modulo, cada una con su interruptor:
      * comerciante: reparar (con fondos de hermandad), vender basura, aviso de durabilidad baja
      * comodidad: rellenar la confirmacion de borrar, botin rapido, saltar cinematicas, camara lejana,
        ocultar errores rojos, "Entrenar todo" en el instructor
      * grupo: aceptar invitaciones de amigos y hermandad, resurrecciones e invocaciones; liberar en campos de batalla;
        avisar de las muertes del grupo
      * avisos en pantalla: entrar y salir de combate, Ansia de sangre / Heroismo, vida baja (bordes rojos),
        cruz en el centro de la pantalla y anillo alrededor del cursor
    Ideas tomadas de EllesmereUI (QoL) y la interfaz Forever (aviso de poca vida, aceptar, cámara); codigo propio.
]]
local C = Centinela_UI.Piezas
local L = C.L
local CreateFrame = C.API.CreateFrame
local GetContainerNumSlots, GetContainerItemLink, GetContainerItemInfo, UseContainerItem =
    C.API.GetContainerNumSlots, C.API.GetContainerItemLink, C.API.GetContainerItemInfo, C.API.UseContainerItem
local GetItemInfo, UnitBuff = C.API.GetItemInfo, C.API.UnitBuff
local GetNumPartyMembers, GetNumRaidMembers = C.API.GetNumPartyMembers, C.API.GetNumRaidMembers
local GetNumFriends, GetFriendInfo = C.API.GetNumFriends, C.API.GetFriendInfo

local Q = { ready = false }
C.QoL = Q

local function db() return C.db.qol end
local function on(k) local d = db(); return d.enabled and C.db.enabled and d[k] end
local function Money(c) return C.API.GetCoinTextureString and C.API.GetCoinTextureString(c) or tostring(c) end

-------------------------------------------------------------------------------
-- Texto de aviso en el centro (combate, Ansia de sangre, durabilidad...)
-------------------------------------------------------------------------------
local alert
local function Alert(text, r, g, b, hold)
    if not alert then return end
    local d = db()
    C.Media:Style(alert.text, d, d.alertSize)
    alert.text:SetText(text)
    alert.text:SetTextColor(r or 1, g or 1, b or 1)
    alert.t, alert.hold = 0, hold or 1.2
    alert:SetAlpha(1)
    alert:Show()
end
Q.Alert = Alert

local function BuildAlert()
    alert = CreateFrame("Frame", "CentinelaQoLAlert", C:Holder("qol"))
    alert:SetWidth(360); alert:SetHeight(40)
    alert:SetFrameStrata("HIGH")
    alert.text = alert:CreateFontString(nil, "OVERLAY")
    alert.text:SetPoint("CENTER")
    alert:Hide()
    alert:SetScript("OnUpdate", function(self, el)
        self.t = self.t + el
        if self.t > self.hold then
            local a = 1 - (self.t - self.hold) / 0.6
            if a <= 0 then self:Hide() else self:SetAlpha(a) end
        end
    end)
end

-------------------------------------------------------------------------------
-- Comerciante
-------------------------------------------------------------------------------
local function Repair()
    if not on("repair") or not CanMerchantRepair or not CanMerchantRepair() then return end
    local cost, can = GetRepairAllCost()
    if not cost or cost <= 0 or not can then return end
    local d = db()
    if d.repairGuild and CanGuildBankRepair and CanGuildBankRepair() then
        local limit = GetGuildBankWithdrawMoney and GetGuildBankWithdrawMoney() or 0
        if limit == -1 or limit >= cost then
            RepairAllItems(1)
            C:Print(string.format(L.QOL_REPAIRED_GUILD, Money(cost)))
            return
        end
    end
    if GetMoney() >= cost then
        RepairAllItems()
        C:Print(string.format(L.QOL_REPAIRED, Money(cost)))
    else
        C:Print(L.QOL_REPAIR_NO_MONEY)
    end
end

-- La venta va de 10 en 10 cada 0,2 s: el servidor descarta las ventas que llegan de golpe
local sellQueue, selling = {}, false
local function SellStep()
    if not MerchantFrame or not MerchantFrame:IsShown() then wipe(sellQueue); selling = false; return end
    for _ = 1, 10 do
        local e = table.remove(sellQueue, 1)
        if not e then selling = false; return end
        if GetContainerItemLink(e[1], e[2]) == e[3] then UseContainerItem(e[1], e[2]) end
    end
    C:Schedule(0.2, SellStep, Q)
end

local function SellJunk(force, manual)
    if not force then
        if not on("sellJunk") then return end
        local b = C.db.bags
        if b and b.enabled and b.autoSellJunk then return end   -- lo piden las bolsas al abrir el comerciante
    end
    wipe(sellQueue)
    local total, n = 0, 0
    for bag = 0, 4 do
        for slot = 1, GetContainerNumSlots(bag) or 0 do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local _, _, quality, _, _, _, _, _, _, _, price = GetItemInfo(link)
                if quality == 0 and (price or 0) > 0 then
                    local _, count = GetContainerItemInfo(bag, slot)
                    total = total + price * (count or 1)
                    n = n + 1
                    sellQueue[#sellQueue + 1] = { bag, slot, link }
                end
            end
        end
    end
    if n == 0 then if manual and L.BAGS_NO_JUNK then C:Print(L.BAGS_NO_JUNK) end return end
    C:Print(string.format(L.QOL_SOLD, n, Money(total)))
    if not selling then selling = true; SellStep() end
end

local DURA_SLOTS = { 1, 3, 5, 6, 7, 8, 9, 10, 16, 17, 18 }
local function LowestDurability()
    local low
    for _, s in ipairs(DURA_SLOTS) do
        local cur, max = GetInventoryItemDurability(s)
        if cur and max and max > 0 then
            local p = cur / max
            if not low or p < low then low = p end
        end
    end
    return low
end

local lastDuraWarn = 0
local function CheckDurability()
    if not on("durability") or InCombatLockdown() then return end
    local low = LowestDurability()
    if not low or low * 100 > db().durabilityPct then return end
    if GetTime() - lastDuraWarn < 300 then return end
    lastDuraWarn = GetTime()
    local pct = math.floor(low * 100 + 0.5)
    Alert(string.format(L.QOL_DURA_ALERT, pct), 1, pct <= 10 and 0.2 or 0.7, 0.2, 3)
    C:Print(string.format(L.QOL_DURA_ALERT, pct))
end
Q.LowestDurability = LowestDurability
Q.SellJunk = SellJunk

-------------------------------------------------------------------------------
-- Comodidad
-------------------------------------------------------------------------------
local function FillDelete(popup)
    if not on("deleteFill") then return end
    local eb = popup and (popup.editBox or _G[popup:GetName() .. "EditBox"])
    if eb and DELETE_ITEM_CONFIRM_STRING then eb:SetText(DELETE_ITEM_CONFIRM_STRING) end
end

local function HookDeletePopup()
    local p = StaticPopupDialogs and StaticPopupDialogs.DELETE_GOOD_ITEM
    if not p or p.cenHooked then return end
    p.cenHooked = true
    local orig = p.OnShow
    p.OnShow = function(self, ...)
        if orig then orig(self, ...) end
        FillDelete(self)
    end
end

local function QuickLoot()
    if not on("quickLoot") then return end
    if IsModifiedClick and IsModifiedClick("AUTOLOOTTOGGLE") then return end
    if GetCVar and GetCVar("autoLootDefault") == "1" then return end   -- el juego ya lo hace
    for i = GetNumLootItems(), 1, -1 do LootSlot(i) end
end

local errorsHidden = false
local function ApplyErrors()
    if not UIErrorsFrame then return end
    local mode = (db().enabled and C.db.enabled) and db().hideErrors or "never"
    local hide = mode == "always" or (mode == "combat" and InCombatLockdown())
    if hide == errorsHidden then return end
    errorsHidden = hide
    if hide then UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE") else UIErrorsFrame:RegisterEvent("UI_ERROR_MESSAGE") end
end

local function SkipCinematic()
    if not on("skipCinematics") then return end
    if IsModifierKeyDown and IsModifierKeyDown() then return end   -- con una tecla pulsada se ve
    if CinematicFrame and CinematicFrame:IsShown() and CinematicFrame_CancelCinematic then
        CinematicFrame_CancelCinematic()
    elseif StopCinematic then
        StopCinematic()
    end
end

local function SkipMovie()
    if not on("skipCinematics") or not MovieFrame or not MovieFrame:IsShown() then return end
    if IsModifierKeyDown and IsModifierKeyDown() then return end
    if GameMovieFinished then GameMovieFinished() end
    MovieFrame:Hide()
end

local function ApplyCamera()
    if not on("maxCamera") or not SetCVar then return end
    pcall(SetCVar, "cameraDistanceMaxFactor", tostring(db().cameraFactor))
    if C.API.toc and C.API.toc < 40000 then pcall(SetCVar, "cameraDistanceMax", "50") end
end

-- Boton "Entrenar todo" en el instructor de clase
local function TrainAll()
    if not GetNumTrainerServices or not BuyTrainerService then return end
    local n, cost = 0, 0
    for i = 1, GetNumTrainerServices() do
        local _, _, kind = GetTrainerServiceInfo(i)
        if kind == "available" then
            local c = GetTrainerServiceCost(i) or 0
            if GetMoney() - cost >= c then cost = cost + c; n = n + 1; BuyTrainerService(i) end
        end
    end
    if n > 0 then C:Print(string.format(L.QOL_TRAINED, n, Money(cost))) end
end

local trainBtn
local function TrainerButton()
    if not ClassTrainerFrame or trainBtn then
        if trainBtn then if on("trainAll") then trainBtn:Show() else trainBtn:Hide() end end
        return
    end
    trainBtn = CreateFrame("Button", "CentinelaTrainAll", ClassTrainerFrame, "UIPanelButtonTemplate")
    trainBtn:SetWidth(100); trainBtn:SetHeight(22)
    local anchor = ClassTrainerTrainButton or ClassTrainerFrameCloseButton
    if ClassTrainerTrainButton then trainBtn:SetPoint("RIGHT", anchor, "LEFT", -4, 0)
    else trainBtn:SetPoint("TOPRIGHT", ClassTrainerFrame, "TOPRIGHT", -40, -40) end
    trainBtn:SetText(L.QOL_TRAIN_ALL)
    trainBtn:SetScript("OnClick", TrainAll)
    if not on("trainAll") then trainBtn:Hide() end
end

-------------------------------------------------------------------------------
-- Grupo
-------------------------------------------------------------------------------
local function IsFriendOrGuild(name)
    if not name then return false end
    name = name:match("^[^-]+") or name
    for i = 1, GetNumFriends and GetNumFriends() or 0 do
        if GetFriendInfo(i) == name then return true end
    end
    if IsInGuild() and GetNumGuildMembers then
        for i = 1, GetNumGuildMembers(true) do
            local n = GetGuildRosterInfo(i)
            if n and (n:match("^[^-]+") or n) == name then return true end
        end
    end
    return false
end

local function OnInvite(_, name)
    if not on("acceptInvites") then return end
    if (GetNumPartyMembers() or 0) > 0 or (GetNumRaidMembers() or 0) > 0 then return end
    if not IsFriendOrGuild(name) then return end
    AcceptGroup()
    C:Schedule(0.1, function()
        if StaticPopup_Hide then StaticPopup_Hide("PARTY_INVITE") end
        if StaticPopup_Hide then StaticPopup_Hide("PARTY_INVITE_XREALM") end
    end, Q)
    C:Print(string.format(L.QOL_INVITE_ACCEPTED, name))
end

local function OnResurrect(_, name)
    if not on("acceptRes") then return end
    -- en combate el lanzador puede estar ocupado; los resucitadores automaticos (piedra de alma) se dejan al jugador
    if UnitAffectingCombat(name or "") and not db().acceptResCombat then return end
    C:Schedule(0.3, function()
        if AcceptResurrect then AcceptResurrect() end
        if StaticPopup_Hide then StaticPopup_Hide("RESURRECT") StaticPopup_Hide("RESURRECT_NO_SICKNESS") StaticPopup_Hide("RESURRECT_NO_TIMER") end
    end, Q)
end

local function OnSummon()
    if not on("acceptSummon") or UnitAffectingCombat("player") then return end
    C:Schedule(db().summonDelay, function()
        if UnitAffectingCombat("player") then return end
        if ConfirmSummon then ConfirmSummon() end
        if StaticPopup_Hide then StaticPopup_Hide("CONFIRM_SUMMON") end
    end, Q)
end

local function OnDead()
    if not on("autoRelease") then return end
    local _, kind = IsInInstance()
    local pvp = kind == "pvp" or (GetZonePVPInfo and GetZonePVPInfo() == "combat")
    if not pvp then return end
    if HasSoulstone and HasSoulstone() then return end
    C:Schedule(0.5, function() if UnitIsDead("player") and RepopMe then RepopMe() end end, Q)
end

local function OnGroupDeath(name)
    if not on("deaths") then return end
    if name == UnitName("player") then return end
    local _, class = UnitClass(name)
    local col = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    local shown = col and string.format("|cff%02x%02x%02x%s|r", col.r * 255, col.g * 255, col.b * 255, name) or name
    local d = db()
    if d.deathsAlert then Alert(string.format(L.QOL_DEATH, shown), 1, 0.3, 0.3, 1.5) end
    if d.deathsChat == "self" then
        C:Print(string.format(L.QOL_DEATH, shown))
    elseif d.deathsChat == "group" then
        local ch = (GetNumRaidMembers() or 0) > 0 and "RAID" or ((GetNumPartyMembers() or 0) > 0 and "PARTY")
        if ch then SendChatMessage(string.format(L.QOL_DEATH, name), ch) end
    end
end

-------------------------------------------------------------------------------
-- Avisos: combate, Ansia de sangre, vida baja
-------------------------------------------------------------------------------
local function OnCombat(enter)
    ApplyErrors()
    if not on("combatAlert") then return end
    local d = db()
    if enter then Alert(L.QOL_COMBAT_IN, d.combatInColor[1], d.combatInColor[2], d.combatInColor[3])
    else Alert(L.QOL_COMBAT_OUT, d.combatOutColor[1], d.combatOutColor[2], d.combatOutColor[3]) end
end

-- Heroismo, Ansia de sangre y sus equivalentes (los que no existen en un cliente se ignoran)
local LUST_IDS = { 2825, 32182, 80353, 90355, 160452, 264667, 390386, 178207, 230935, 256740 }
local lustNames, hadLust
local function LustNames()
    if lustNames then return lustNames end
    lustNames = {}
    for _, id in ipairs(LUST_IDS) do local n = GetSpellInfo(id); if n then lustNames[n] = true end end
    return lustNames
end

local function CheckLust()
    if not on("lust") then hadLust = false return end
    local names, has = LustNames(), false
    for i = 1, 40 do
        local n = UnitBuff("player", i)
        if not n then break end
        if names[n] then has = true; break end
    end
    if has and not hadLust then
        Alert(L.QOL_LUST, 1, 0.45, 0.1, 2.5)
        if db().lustSound then PlaySoundFile("Sound\\Spells\\BloodLust_Player_Cast_Head.wav") end
    end
    hadLust = has
end

-- Bordes rojos con latido cuando la vida baja del umbral
local lowFrame
local function BuildLowHealth()
    lowFrame = CreateFrame("Frame", "CentinelaLowHealth", UIParent)
    lowFrame:SetAllPoints(UIParent)
    lowFrame:SetFrameStrata("BACKGROUND")
    lowFrame.tex = lowFrame:CreateTexture(nil, "BACKGROUND")
    lowFrame.tex:SetAllPoints()
    lowFrame.tex:SetTexture("Interface\\FullScreenTextures\\LowHealth")
    lowFrame.tex:SetBlendMode("ADD")
    lowFrame.tex:SetVertexColor(1, 0.1, 0.1, 1)
    lowFrame:Hide()
    lowFrame.t = 0
    lowFrame:SetScript("OnUpdate", function(self, el)
        self.t = self.t + el
        self:SetAlpha(0.45 + 0.4 * math.abs(math.sin(self.t * 3)))
    end)
end

local function CheckHealth()
    if not lowFrame then return end
    local max = UnitHealthMax("player") or 0
    local low = on("lowHealth") and max > 0 and not UnitIsDeadOrGhost("player")
        and UnitHealth("player") / max * 100 <= db().lowHealthPct
    if low then if not lowFrame:IsShown() then lowFrame.t = 0; lowFrame:Show() end else lowFrame:Hide() end
end

-------------------------------------------------------------------------------
-- Cruz en pantalla y anillo del cursor
-------------------------------------------------------------------------------
local cross, ring
local function BuildCross()
    cross = CreateFrame("Frame", "CentinelaCrosshair", UIParent)
    cross:SetWidth(1); cross:SetHeight(1)
    cross:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    cross:SetFrameStrata("BACKGROUND")
    cross.h = cross:CreateTexture(nil, "OVERLAY"); cross.h:SetTexture("Interface\\Buttons\\WHITE8X8")
    cross.v = cross:CreateTexture(nil, "OVERLAY"); cross.v:SetTexture("Interface\\Buttons\\WHITE8X8")
    cross.h:SetPoint("CENTER"); cross.v:SetPoint("CENTER")
    cross:Hide()
end

local function BuildRing()
    ring = CreateFrame("Frame", "CentinelaCursorRing", UIParent)
    ring:SetFrameStrata("TOOLTIP")
    ring.tex = ring:CreateTexture(nil, "OVERLAY")
    ring.tex:SetAllPoints()
    ring.tex:SetTexture(C.Media.ADDON_PATH .. "ring")
    ring:Hide()
    ring:SetScript("OnUpdate", function(self)
        local x, y = GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
    end)
end

local function ApplyOverlays()
    local d = db()
    local fight = InCombatLockdown() or UnitAffectingCombat("player")
    if cross then
        local show = on("crosshair") and (d.crossWhen == "always" or fight)
        local c = d.crossColor
        cross.h:SetWidth(d.crossSize * 2); cross.h:SetHeight(d.crossThick)
        cross.v:SetWidth(d.crossThick); cross.v:SetHeight(d.crossSize * 2)
        cross.h:SetVertexColor(c[1], c[2], c[3], d.crossAlpha); cross.v:SetVertexColor(c[1], c[2], c[3], d.crossAlpha)
        if show then cross:Show() else cross:Hide() end
    end
    if ring then
        local show = on("cursorRing") and (d.ringWhen == "always" or fight)
        local c = d.ringColor
        ring:SetWidth(d.ringSize); ring:SetHeight(d.ringSize)
        if d.ringClass then
            local _, class = UnitClass("player")
            local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
            if cc then c = { cc.r, cc.g, cc.b } end
        end
        ring.tex:SetVertexColor(c[1], c[2], c[3], d.ringAlpha)
        if show then ring:Show() else ring:Hide() end
    end
end

-------------------------------------------------------------------------------
-- Ajustes
-------------------------------------------------------------------------------
function Q:Apply()
    if not Q.ready then return end
    ApplyErrors()
    ApplyCamera()
    ApplyOverlays()
    CheckHealth()
    TrainerButton()
    if alert then C:ApplyPoint(alert, db().alertPoint) end
end

function Q:ResetPosition()
    db().alertPoint = { unpack(C.defaults.qol.alertPoint) }
    Q:Apply()
end

function Q:TestAlert() Alert(L.QOL_COMBAT_IN, 1, 0.3, 0.3, 2) end

function Q:Init()
    if Q.ready then return end
    Q.ready = true
    BuildAlert(); BuildLowHealth(); BuildCross(); BuildRing()
    alert:SetMovable(true); alert:SetClampedToScreen(true)
    HookDeletePopup()

    C:RegisterEvent("MERCHANT_SHOW", function() Repair(); SellJunk() end)   -- sin argumentos: los de un evento no cuentan
    C:RegisterEvent("MERCHANT_CLOSED", function() wipe(sellQueue); selling = false end)
    C:RegisterEvent("UPDATE_INVENTORY_DURABILITY", function() C:Schedule(1, CheckDurability, Q) end)
    C:RegisterEvent("LOOT_OPENED", QuickLoot)
    C:RegisterEvent("CINEMATIC_START", function() C:Schedule(0.1, SkipCinematic, Q) end)
    C:RegisterEvent("PLAY_MOVIE", function() C:Schedule(0.1, SkipMovie, Q) end)
    C:RegisterEvent("PARTY_INVITE_REQUEST", OnInvite)
    C:RegisterEvent("RESURRECT_REQUEST", OnResurrect)
    C:RegisterEvent("CONFIRM_SUMMON", OnSummon)
    C:RegisterEvent("PLAYER_DEAD", OnDead)
    C:RegisterEvent("PLAYER_REGEN_DISABLED", function() OnCombat(true); ApplyOverlays() end)
    C:RegisterEvent("PLAYER_REGEN_ENABLED", function() OnCombat(false); ApplyOverlays() end)
    C:RegisterEvent("UNIT_AURA", function(_, unit) if unit == "player" then CheckLust() end end)
    C:RegisterEvent("UNIT_HEALTH", function(_, unit) if unit == "player" then CheckHealth() end end)
    C:RegisterEvent("UNIT_MAXHEALTH", function(_, unit) if unit == "player" then CheckHealth() end end)
    C:RegisterEvent("PLAYER_ENTERING_WORLD", function() C:Schedule(2, function() Q:Apply(); CheckDurability() end, Q) end)
    C:RegisterEvent("TRAINER_SHOW", function() C:Schedule(0, TrainerButton, Q) end)
    C:RegisterEvent("ADDON_LOADED", function(_, name) if name == "Blizzard_TrainerUI" then C:Schedule(0, TrainerButton, Q) end end)
    C:OnGroupDeath(OnGroupDeath)
    Q:Apply()
end

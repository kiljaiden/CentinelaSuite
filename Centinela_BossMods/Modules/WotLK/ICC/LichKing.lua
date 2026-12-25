-- Centinela 6: ICC_LichKing (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_LichKing", "ICC", function()
local UnitDebuff, GetNumRaidMembers = C.API.UnitDebuff, C.API.GetNumRaidMembers
local L = C.L
local mod = C:NewMod("ICC_LichKing")
mod:SetInstance("ICC", "trono")
local d_lichking = C.PanelSettings(mod, { showDefile = true, showDefileVictims = true, showValkyrs = true, showGrabbed = true, defileKeep = 32, showSpheres = true, sphereKeep = 20, width = 220, maxLines = 16, hideEmpty = true, point = { "RIGHT", "RIGHT", -260, -80 } },
    {  })
local d_lktrap = C.PanelSettings(mod, { keep = 2, width = 210, maxLines = 14, point = { "LEFT", "LEFT", 260, -60 } },
    {  })

mod:SetBerserk(900)
mod:SetLocale({
    enUS = { VALKYR = "Val'kyr Shadowguard" },
    esES = { VALKYR = "Val'kyr Guardia de las Sombras" },
})

local LK = 36597
local INFEST        = { 70541, 73779, 73780, 73781 }
local NECROTIC      = { 70337, 73912, 73913, 73914 }
local SHAMBLING     = 70372
local GHOULS        = 70358
local SHAMBLING_ENRAGE = { 72143, 72146, 72147, 72148 }
local SHADOW_TRAP   = 73539
local REMORSELESS   = { 68981, 74270, 74271, 74272 }
local RAGING_SPIRIT = 69200
local QUAKE         = 72262
local VALKYR        = 69037
local SOUL_REAPER   = { 69409, 73797, 73798, 73799 }
local DEFILE        = 72762
local DEFILE_DAMAGE = { 72754, 73708, 73709, 73710 }
local HARVEST_SOUL  = { 68980, 74325, 74326, 74327 }
local VILE_SPIRITS  = 70498
local FURY          = 72350
local ICE_SPHERE    = 69103   -- nombre (Esfera de hielo); icono 69712
local ICE_SPHERE_CID = 36633
local REAPER_CD, REAPER_DEBUFF = 30.5, 5.1

local warnInfest     = mod:NewAnnounce("cast", 70541)
local warnNecrotic   = mod:NewAnnounce("target", 70337)
local warnShambling  = mod:NewAnnounce("adds", SHAMBLING)
local warnGhouls     = mod:NewAnnounce("adds", GHOULS)
local warnEnrage     = mod:NewAnnounce("spell", 72143)
local warnTrap       = mod:NewAnnounce("target", SHADOW_TRAP)
local warnTransition = mod:NewAnnounce("custom", nil, { key = "warn_transition", text = function() return C.L.TRANSITION end })
local warnTransSoon  = mod:NewAnnounce("soon", nil, { key = "warn_transition_soon", text = function() return C.L.TRANSITION end })
local warnPhase      = mod:NewAnnounce("phase")
local warnSpirit     = mod:NewAnnounce("target", RAGING_SPIRIT)
local warnValkyr     = mod:NewAnnounce("adds", VALKYR, { text = function(m) return m.L.VALKYR end })
local warnGrab       = mod:NewAnnounce("target", VALKYR, { key = "warn_valkyr_grab", text = function(m) return m.L.VALKYR end })
local warnReaper     = mod:NewAnnounce("target", 69409)
local warnDefile     = mod:NewAnnounce("target", DEFILE)
local warnDefileSoon = mod:NewAnnounce("soon", DEFILE)
local warnHarvest    = mod:NewAnnounce("target", 68980)
local warnVileSpirits = mod:NewAnnounce("spell", VILE_SPIRITS)
local warnFurySoon   = mod:NewAnnounce("soon", FURY)
local specNecrotic   = mod:NewSpecial("you", 70337)
local specTrap       = mod:NewSpecial("near", SHADOW_TRAP)
local specDefile     = mod:NewSpecial("run", DEFILE)
local specDefileNear = mod:NewSpecial("near", DEFILE, { key = "spec_near_defile" })
local specDefileMove = mod:NewSpecial("move", DEFILE, { key = "spec_move_defile" })
local specReaperTaunt = mod:NewSpecial("taunt", 69409)
local specEnrage     = mod:NewSpecial("dispel", 72143, { default = false })
local specValkyr     = mod:NewSpecial("switch", VALKYR, { text = function(m) return m.L.VALKYR end, default = false })
local specGrabbed    = mod:NewSpecial("you", VALKYR, { key = "spec_valkyr_you", text = function(m) return m.L.VALKYR end })
local timerInfest    = mod:NewTimer("cd", 22.5, 70541)
local timerNecrotic  = mod:NewTimer("cd", 30, 70337)
local timerNecroticOn = mod:NewTimer("target", 15, 70337)
local timerShambling = mod:NewTimer("next", 60, SHAMBLING)
local timerGhouls    = mod:NewTimer("next", 30, GHOULS)
local timerTrap      = mod:NewTimer("cd", 15.5, SHADOW_TRAP)
local timerPhase     = mod:NewTimer("phase", 60, nil, { icon = "Interface\\Icons\\Spell_Frost_IceStorm" })
local timerSpirit    = mod:NewTimer("cd", 20, RAGING_SPIRIT)
local timerValkyr    = mod:NewTimer("next", 45, VALKYR, { text = function(m) return m.L.VALKYR end })
local timerReaper    = mod:NewTimer("cd", REAPER_CD, 69409)
local warnSphere     = mod:NewAnnounce("target", ICE_SPHERE)
local specSphere     = mod:NewSpecial("you", ICE_SPHERE)
local timerDefile    = mod:NewTimer("cd", 32.5, DEFILE)
local timerHarvest   = mod:NewTimer("cd", 75, 68980)
local timerVileSpirits = mod:NewTimer("cd", 30.5, VILE_SPIRITS)
local sayNecrotic    = mod:NewSay(70337)
local sayDefile      = mod:NewSay(DEFILE)
local sayTrap        = mod:NewSay(SHADOW_TRAP)
mod:AddOption("announce_grabs", false, function() return L.LK_OPT_ANNOUNCE_GRABS end, "misc", VALKYR)
mod:AddOption("icon_defile", false, function() return L.LK_OPT_ICON_DEFILE end, "misc", DEFILE)

-- Registro de fallos
mod:AddFail("defile", 72754)
mod:AddFail("trap", 73529)
mod:AddFail("shockwave", 72149)
mod:AddFail("spiritburst", 70503)
mod:AddFail("iceburst", 69108)

mod:OnHealth(LK, 73, function(self) warnTransSoon:Show() end)
mod:OnHealth(LK, 43, function(self) warnTransSoon:Show() end)
mod:OnHealth(LK, 13, function(self) warnFurySoon:Show() end)

-------------------------------------------------------------------------------
-- Rastreador: Profanar (objetivo exacto, golpes y a quien) y Val'kyrs (% de vida y a quien agarran)
-------------------------------------------------------------------------------
local lk = { defileCount = 0, defile = nil, defileTargets = {}, valks = {}, order = {}, grabbed = {}, grabs = {}, wave = 0,
             spheres = {}, sphereOrder = {}, sphereCount = 0 }
local reaper = { n = 0 }

local function ResetTracker()
    lk.defileCount, lk.defile, lk.defileTargets = 0, nil, {}
    lk.valks, lk.order, lk.grabbed, lk.grabs, lk.wave = {}, {}, {}, {}, 0
    lk.spheres, lk.sphereOrder, lk.sphereCount = {}, {}, 0
    reaper.n, reaper.tank = 0, nil
end

-------------------------------------------------------------------------------
-- Segador de almas (1.8): barra de reutilizacion propia, aviso a los sanadores unos segundos antes y duracion
-- del perjuicio en el tanque. Todo su aspecto en /cen segador.
-------------------------------------------------------------------------------
local REAPER_RGB = { 0.65, 0.25, 0.95 }
-- (6.0) el rastreador suelto del Segador desaparece: barra normal del jefe y estos ajustes fijos
local REAPER_D = { warnAt = 5, warnWho = "healers", announce = "off" }
local function rd() return REAPER_D end
local timerReaperDebuff = mod:NewTimer("target", REAPER_DEBUFF, 69409, { key = "timer_reaper_debuff" })
local function IsHealer(name, unit)
    if C.RaidWatch and C.RaidWatch.IsHealer then return C.RaidWatch:IsHealer(name, unit) end
    if UnitGroupRolesAssigned then local _, healer = UnitGroupRolesAssigned(unit); return healer and true or false end
    return false
end

local function HealerTargets()
    local list = {}
    for _, u in ipairs(C:GetGroupUnits()) do
        local n = UnitName(u)
        if n and n ~= UnitName("player") and IsHealer(n, u) then list[#list + 1] = n end
    end
    return list
end

local function ReaperWarn(self)
    local d = rd()
    local me = UnitName("player")
    local tank = self:GetBossTarget(LK) or reaper.tank
    local who = d.warnWho
    if who == "all" or (who == "healers" and (IsHealer(me, "player") or me == tank)) then
        local text = tank and string.format(L.REAPER_HEAL_SOON, d.warnAt, C.ClassColorName(tank)) or string.format(L.REAPER_HEAL_SOON_TANK, d.warnAt)
        C.ShowSpecialText(self, text, C.SpellIcon(69409), self:PickSound(69409, "special"))
    end
    local ann = d.announce
    if ann == "off" or GetNumRaidMembers() == 0 or not C:IsLeaderOrAssist() then return end
    local text = string.format(L.REAPER_HEAL_CHAT, C.SpellName(69409), d.warnAt, tank or L.REAPER_THE_TANK)
    if ann == "raid" then
        SendChatMessage(text, "RAID")
    elseif ann == "rw" then
        SendChatMessage(text, "RAID_WARNING")
    elseif ann == "healers" then
        for _, n in ipairs(HealerTargets()) do SendChatMessage(text, "WHISPER", nil, n) end
    end
end

local function StartReaperCD(self, dur)
    reaper.nextAt = GetTime() + dur
    timerReaper:Start(dur)
    self:Unschedule(ReaperWarn)
    local at = dur - rd().warnAt
    if at > 0 then self:Schedule(at, ReaperWarn) end
end

local function StopReaper(self)
    timerReaperDebuff:Stop()
    self:Unschedule(ReaperWarn)
    timerReaper:Stop()
end

C.CircleSource(mod, "lkreaper", 69409, { label = function() return string.format(L.HM_SRC_TANK, C.SpellName(69409)) end, default = false })
C.CircleSource(mod, "lkspheres", 69712, { label = function() return C.SpellName(ICE_SPHERE) end })


-------------------------------------------------------------------------------
-- Esferas de hielo de la interfase (1.8): a quien persigue cada una. El objetivo se lee del objetivo de la
-- esfera cuando alguien del grupo la tiene seleccionada, del raton o de su placa de nombre, y se comparte
-- con los demas Centinela de la banda.
-------------------------------------------------------------------------------
local plateUnits = {}
if type(C_NamePlate) == "table" then
    C:RegisterEvent("NAME_PLATE_UNIT_ADDED", function(_, unit) if unit then plateUnits[unit] = true end end)
    C:RegisterEvent("NAME_PLATE_UNIT_REMOVED", function(_, unit) if unit then plateUnits[unit] = nil end end)
end

local function MarkSphere(target)
    C.HeadMarks:Set("lkspheres", target, { icon = 69712, color = { 0.45, 0.85, 1 }, keep = 6, label = C.SpellName(ICE_SPHERE) })
end
-- Quita el circulo de alguien si ya no le persigue ninguna esfera viva
local function UnmarkSphere(target)
    for _, s in pairs(lk.spheres) do if s.target == target and not s.dead then return end end
    C.HeadMarks:Remove("lkspheres", target)
end
local function AddSphere(self, guid, target, fromSync)
    if not guid or guid == "" or not target then return end
    local s = lk.spheres[guid]
    if s then                                   -- ya conocida: sigue viva, o ha cambiado de victima
        if s.dead then return end
        s.seen = GetTime()
        if s.target == target then MarkSphere(target) return end
        local old = s.target
        s.target = target
        UnmarkSphere(old)
    else
        lk.sphereCount = lk.sphereCount + 1
        lk.spheres[guid] = { n = lk.sphereCount, target = target, at = GetTime(), seen = GetTime() }
        lk.sphereOrder[#lk.sphereOrder + 1] = guid
    end
    warnSphere:CombinedShow(0.5, target)
    if target == UnitName("player") then specSphere:Show() end
    MarkSphere(target)
    if not fromSync and C.Sync and C.Sync.Send then C.Sync:Send("LKS", guid, target) end
end

local function CheckSphere(self, unit)
    local guid = UnitExists(unit) and UnitGUID(unit)
    if guid and C.GetCID(guid) == ICE_SPHERE_CID and not UnitIsDead(unit) then
        local target = UnitName(unit .. "target")
        if target then AddSphere(self, guid, target) end
    end
end

local function ScanSpheres(self)
    if not self.inCombat then return end
    for _, u in ipairs({ "target", "focus", "mouseover" }) do CheckSphere(self, u) end
    for _, u in ipairs(C:GetGroupTargets()) do CheckSphere(self, u) end
    for u in pairs(plateUnits) do CheckSphere(self, u) end
    -- al acabar la interfase quedan esferas sueltas: se siguen hasta que mueran
    local live = self.transition
    for _, s in pairs(lk.spheres) do
        if not s.dead and GetTime() - s.seen < 20 then
            live = true
            if GetTime() - s.seen > 1 and GetTime() - s.seen < 12 then MarkSphere(s.target) end      -- nadie la mira ahora: sigue en pie
        end
    end
    if live then self:Schedule(0.15, ScanSpheres) end
end

if C.Sync and C.Sync.handlers then
    C.Sync.handlers.LKS = function(_, guid, target)
        if mod.inCombat then AddSphere(mod, guid, target, true) end
    end
end

-- Vida de cada Val'kyr y a quien lleva (el vehiculo de un jugador ocupa su unidad de mascota)
local function UpdateValks(self)
    local now = GetTime()
    for name, g in pairs(lk.grabbed) do
        local unit = C.GroupUnitByName(name)
        if unit then
            local v = lk.valks[UnitGUID(C.PetUnit(unit)) or ""]
            if v then v.target, g.mapped = name, true end
        end
    end
    for i = #lk.order, 1, -1 do
        local guid = lk.order[i]
        local v = lk.valks[guid]
        local unit = C.FindUnitByGUID(guid)
        if unit then
            local max = UnitHealthMax(unit)
            if UnitIsDead(unit) then v.dead = true elseif max and max > 0 then v.hp = UnitHealth(unit) / max * 100 end
        end
        -- heroico: se van al 50%
        if self:IsHeroic() and v.hp and v.hp <= 50 and not v.leftAt then v.leftAt = now end
        if v.dead or now - v.at > 75 or (v.leftAt and now - v.leftAt > 6) then
            lk.valks[guid] = nil
            table.remove(lk.order, i)
        end
    end
end

local function Grab(self, name)
    if lk.grabbed[name] then return end
    lk.grabbed[name] = { at = GetTime() }
    lk.grabs[name] = (lk.grabs[name] or 0) + 1
    warnGrab:CombinedShow(0.6, name)
    if name == UnitName("player") then specGrabbed:Show() end
    if self:GetOption("announce_grabs") and C:IsLeaderOrAssist() and GetNumRaidMembers() > 0 then
        SendChatMessage(string.format(L.LK_GRAB_CHAT, self.L.VALKYR, name), "RAID")
    end
    UpdateValks(self)
end

local function ScanGrabs(self)
    if not UnitInVehicle then return end
    for _, u in ipairs(C:GetGroupUnits()) do
        local name = UnitName(u)
        if name and UnitInVehicle(u) then
            Grab(self, name)
        elseif name and lk.grabbed[name] and GetTime() - lk.grabbed[name].at > 2 then
            lk.grabbed[name] = nil
        end
    end
end

local function TrackerLines(out, d, data, heroic)
    local now = GetTime()
    local df = data.defile
    if d.showDefile and df and now - df.at < d.defileKeep then
        out[#out + 1] = { string.format(L.LK_DEFILE_N, df.n), "", header = true }
        local r, g, b = C.PanelUtil.ClassColor(df.target or "")
        out[#out + 1] = { df.target or "?", (df.hits > 0 and "|cffff4444" or "|cff55ff55") .. string.format(L.LK_DEFILE_HITS, df.hits) .. "|r",
                          r, g, b, icon = C.SpellIcon(DEFILE), pct = math.max(0, 1 - (now - df.at) / 30), barColor = { 0.6, 0.2, 0.8 } }
        if d.showDefileVictims then
            local list = {}
            for name, n in pairs(df.victims) do list[#list + 1] = { name = name, n = n } end
            table.sort(list, function(a, b2) if a.n ~= b2.n then return a.n > b2.n end return a.name < b2.name end)
            for _, v in ipairs(list) do
                local vr, vg, vb = C.PanelUtil.ClassColor(v.name)
                out[#out + 1] = { "  " .. v.name, "|cffff7777x" .. v.n .. "|r", vr, vg, vb }
            end
        end
    end
    if d.showValkyrs and #data.order > 0 then
        out[#out + 1] = { string.format(L.LK_VALKYR_WAVE, data.wave), "", header = true }
        for i, guid in ipairs(data.order) do
            local v = data.valks[guid]
            local left = string.format("%d. %s", v.n or i, v.target or "|cff888888-|r")
            local hpText = v.hp and string.format("%.0f%%", v.hp) or "?"
            local leaving = heroic and v.hp and v.hp <= 55
            local r, g, b = 1, 1, 1
            if v.target then r, g, b = C.PanelUtil.ClassColor(v.target) end
            out[#out + 1] = { left, (leaving and "|cff55ff55" or "|cffffcc33") .. hpText .. "|r", r, g, b,
                              pct = (v.hp or 100) / 100, barColor = leaving and { 0.3, 1, 0.3 } or { 1, 0.6, 0.2 }, icon = C.SpellIcon(71844) }
        end
    end
    if d.showSpheres then
        local list = {}
        for _, guid in ipairs(data.sphereOrder or {}) do
            local s = data.spheres[guid]
            if s and not s.dead and now - s.at < d.sphereKeep then list[#list + 1] = s end
        end
        if #list > 0 then out[#out + 1] = { string.format(L.LK_SPHERES, #list), "", header = true } end
        for _, s in ipairs(list) do
            local r, g, b = C.PanelUtil.ClassColor(s.target)
            out[#out + 1] = { string.format("%d. %s", s.n, s.target), string.format("%d s", now - s.at), r, g, b,
                              icon = C.SpellIcon(69712), pct = math.max(0, 1 - (now - s.at) / d.sphereKeep), barColor = { 0.45, 0.85, 1 } }
        end
    end
    if d.showGrabbed then
        local shown = 0
        for name, g in pairs(data.grabbed) do
            if not g.mapped or not d.showValkyrs then
                if shown == 0 then out[#out + 1] = { L.LK_GRABBED, "", header = true } end
                shown = shown + 1
                local r, gg, b = C.PanelUtil.ClassColor(name)
                out[#out + 1] = { name, string.format("%d s", now - g.at), r, gg, b }
            end
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "lichking")
local panelUpdate_lichking = function(out, d)
        if #lk.order > 0 or next(lk.grabbed) then UpdateValks(mod) end
        TrackerLines(out, d, lk, mod:IsHeroic())
    end
C.BossPanel(mod, C.L.PANEL_lichking, function(out) panelUpdate_lichking(out, d_lichking) end)

mod.phaseText = function(self)
    if self.transition then return L.TRANSITION end
    return string.format(L.WARN_phase, tostring(self.phase or 1))
end
mod:SetStopwatchInfo(function(self, out)
    local parts = {}
    if #lk.order > 0 then parts[#parts + 1] = string.format(L.LK_SW_VALKYRS, #lk.order) end
    if lk.defileCount > 0 then parts[#parts + 1] = string.format(L.LK_SW_DEFILES, lk.defileCount) end
    if #parts > 0 then out[#out + 1] = table.concat(parts, "  ·  ") end
end)

function mod:OnFailReport(add)
    local list = {}
    for name, n in pairs(lk.grabs) do list[#list + 1] = { name = name, n = n } end
    if #list > 0 then
        table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
        local parts = {}
        for _, e in ipairs(list) do parts[#parts + 1] = C.ColorName(e.name) .. (e.n > 1 and (" x" .. e.n) or "") end
        add("|cff66ccff" .. string.format(L.LK_NOTE_GRABS, self.L.VALKYR) .. "|r " .. table.concat(parts, ", "))
    end
    if #lk.defileTargets > 0 then
        local parts = {}
        for i, t in ipairs(lk.defileTargets) do
            parts[#parts + 1] = i .. ". " .. C.ColorName(t.name) .. (t.hits > 0 and (" |cffff7777(" .. t.hits .. ")|r") or "")
        end
        add("|cff66ccff" .. L.LK_NOTE_DEFILES .. "|r " .. table.concat(parts, ", "))
    end
end

for _, ev in ipairs({ "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE" }) do
    C:RegisterEvent(ev, function(event, unit)
        if not mod.inCombat or not unit or (mod.phase or 1) < 2 then return end
        if not (UnitInRaid(unit) or unit == "player" or unit:match("^party%d$")) then return end
        local name = UnitName(unit)
        if not name then return end
        if event == "UNIT_ENTERED_VEHICLE" then Grab(mod, name) else lk.grabbed[name] = nil end
    end)
end

-------------------------------------------------------------------------------
-- Encuentro
-------------------------------------------------------------------------------
function mod:OnCombatStart(delay)
    self.phase = 1
    self.transition = false
    ResetTracker()
    -- (6.3) medido en el registro de UltimoWoW (34 combates)
    timerInfest:Start(6 - delay)
    timerGhouls:Start(11 - delay)
    timerShambling:Start(16 - delay)
    timerNecrotic:Start(31 - delay)
    if self:IsHeroic() then timerTrap:Start(17 - delay) end
end

local function StopPhaseTimers(self)
    timerInfest:Stop(); timerNecrotic:Stop(); timerShambling:Stop(); timerGhouls:Stop()
    timerTrap:Stop(); timerValkyr:Stop(); timerReaper:Stop(); timerDefile:Stop()
    timerVileSpirits:Stop(); timerHarvest:Stop()
    warnDefileSoon:Cancel()
    if self then StopReaper(self) end
end

function mod:OnCombatEnd()
    C.HeadMarks:Clear("lkreaper"); C.HeadMarks:Clear("lkspheres")
end

-- Fase 1 ---------------------------------------------------------------
mod:On("SPELL_CAST_START", INFEST, function(self)
    warnInfest:Show()
    timerInfest:Start()
end)

mod:On("SPELL_CAST_SUCCESS", NECROTIC, function(self, args)
    warnNecrotic:Show(args.destName)
    timerNecrotic:Start()
    timerNecroticOn:Start(nil, args.destName)
    if args:IsPlayer() then specNecrotic:Show(); sayNecrotic:Say() end
end)

mod:On("SPELL_CAST_START", SHAMBLING, function(self)
    warnShambling:Show()
    timerShambling:Start()
end)

mod:On("SPELL_CAST_START", GHOULS, function(self)
    warnGhouls:Show()
    timerGhouls:Start()
end)

mod:On("SPELL_AURA_APPLIED", SHAMBLING_ENRAGE, function(self, args)
    warnEnrage:Show()
    specEnrage:Show(args.destName)
end)

mod:On("SPELL_CAST_START", SHADOW_TRAP, function(self)
    timerTrap:Start()
    self:ChaseBossTarget(LK, 0.9, function(_, target)
        warnTrap:Show(target)
        if target == UnitName("player") then specTrap:Show(); sayTrap:Say() end
    end)
end)

-- Transiciones -----------------------------------------------------------
mod:On("SPELL_CAST_START", REMORSELESS, function(self)
    if not self:Throttle("transition", 30) then return end
    self.transition = true
    StopPhaseTimers(self)
    self:Unschedule(ScanSpheres)
    ScanSpheres(self)
    warnTransition:Show()
    timerPhase:Start(62.5)
    timerSpirit:Start(6)
end)

mod:On("SPELL_CAST_SUCCESS", RAGING_SPIRIT, function(self, args)
    warnSpirit:Show(args.destName)
    timerSpirit:Start((self.phase or 1) >= 2 and 17 or 22)
end)

mod:On("SPELL_CAST_START", QUAKE, function(self)
    self.phase = self.phase + 1
    self.transition = false
    timerSpirit:Stop()
    timerPhase:Stop()
    warnPhase:Show(self.phase)
    if self.phase == 2 then
        timerValkyr:Start(20)
        timerInfest:Start(14)
        StartReaperCD(self, 20)
        timerDefile:Start(38)
        warnDefileSoon:Schedule(33)
    elseif self.phase == 3 then
        timerHarvest:Start(14)
        -- en heroico lo primero es la espada: los demás tiempos los pone Recolectar almas
        if not self:IsHeroic() then
            timerVileSpirits:Start(20)
            StartReaperCD(self, 25.5)
            timerDefile:Start(38)
            warnDefileSoon:Schedule(33)
        end
    end
end)

-- Fase 2 ---------------------------------------------------------------
mod:On("SPELL_SUMMON", VALKYR, function(self, args)
    if self:Throttle("valkyr", 10) then
        warnValkyr:Show()
        specValkyr:Show()
        timerValkyr:Start()
        -- oleada nueva: se olvidan las anteriores y se busca a quien agarran durante 10 s
        lk.wave = lk.wave + 1
        lk.valks, lk.order, lk.grabbed = {}, {}, {}
        for i = 1, 20 do self:Schedule(i * 0.5, ScanGrabs) end
    end
    local guid = args.destGUID
    if guid and guid ~= "" and not lk.valks[guid] then
        lk.order[#lk.order + 1] = guid
        lk.valks[guid] = { n = #lk.order, at = GetTime() }
    end
end)

mod:On("UNIT_DIED", nil, function(self, args)
    local v = lk.valks[args.destGUID or ""]
    if v then v.dead = true; UpdateValks(self) end
    local s = lk.spheres[args.destGUID or ""]
    if s and not s.dead then
        s.dead = true
        UnmarkSphere(s.target)
    end
end)

mod:On("SPELL_CAST_SUCCESS", SOUL_REAPER, function(self, args)
    warnReaper:Show(args.destName)
    reaper.n, reaper.tank = reaper.n + 1, args.destName
    timerReaperDebuff:Start(nil, args.destName)
    C.HeadMarks:Set("lkreaper", args.destName, { icon = 69409, color = REAPER_RGB, duration = REAPER_DEBUFF, label = C.SpellName(69409) })
    StartReaperCD(self, REAPER_CD)
    if not args:IsPlayer() and C.IsTank("player") then specReaperTaunt:Show(args.destName) end
end)

-- Profanar: el Rey Exanime se gira hacia su objetivo justo al empezar a lanzar. Se mira su objetivo cada 0,03 s
-- (hasta 0,45 s) descartando al tanque, que es a quien mira mientras tanto.
mod:On("SPELL_CAST_START", DEFILE, function(self)
    timerDefile:Start()
    warnDefileSoon:Cancel()
    warnDefileSoon:Schedule(27.5)
    lk.defileCount = lk.defileCount + 1
    local n = lk.defileCount
    lk.defile = { n = n, at = GetTime(), hits = 0, victims = {} }
    lk.defileTargets[n] = { name = "?", hits = 0 }
    self:ChaseBossTarget(LK, 1.9, function(_, target, unit)
        if lk.defile and lk.defile.n == n then lk.defile.target = target end
        lk.defileTargets[n].name = target
        warnDefile:Show(target)
        if target == UnitName("player") then
            specDefile:Show(); sayDefile:Say()
        elseif unit and CheckInteractDistance and CheckInteractDistance(unit, 2) then
            specDefileNear:Show()
        end
        if self:GetOption("icon_defile") and C:IsLeaderOrAssist() and GetNumRaidMembers() > 0 then
            SetRaidTarget(target, 8)
            self:Schedule(8, function() if GetRaidTargetIndex(target) == 8 then SetRaidTarget(target, 0) end end)
        end
    end, true)
end)

-- Cada golpe de Profanar la hace crecer: se cuenta quien lo recibe
mod:On("SPELL_DAMAGE", DEFILE_DAMAGE, function(self, args)
    local df = lk.defile
    if df and args:IsDestTypePlayer() then
        df.hits = df.hits + 1
        df.victims[args.destName] = (df.victims[args.destName] or 0) + 1
        local t = lk.defileTargets[df.n]
        if t then t.hits = t.hits + 1 end
    end
    if args:IsPlayer() then specDefileMove:Show() end
end)

-- Fase 3 ---------------------------------------------------------------
mod:On("SPELL_AURA_APPLIED", HARVEST_SOUL, function(self, args)
    warnHarvest:Show(args.destName)
    timerHarvest:Start()
end)

mod:On("SPELL_CAST_SUCCESS", VILE_SPIRITS, function(self)
    warnVileSpirits:Show()
    timerVileSpirits:Start()
    lk.vileAt = GetTime()
end)

-------------------------------------------------------------------------------
-- (6.3) Dentro de la espada: cuenta atrás en la barra central y tiempos de la salida, medidos en el registro de
-- UltimoWoW (16 salidas en 25 heroico), contados desde Recolectar almas:
--   +6,3 entráis · +48 salís · +49 Profanar · Segador entre +56 y +72 (no sigue una regla: se avisa el más temprano)
--   Espíritus viles: 82,5 s después de los anteriores; si no hubo, +58,4 · siguiente Recolectar almas desde +105
-- Normal: entra un solo jugador, con 60 s para acabar; fuera el combate sigue igual.
-------------------------------------------------------------------------------
local HARVEST_SOULS = { 73654, 74295, 74296, 74297 }
local RESTORE_SOUL, TERENAS = 73650, 36823
local fm = {}
local warnSouls = mod:NewAnnounce("spell", 73654)

mod:On("SPELL_CAST_SUCCESS", HARVEST_SOULS, function(self)
    if not self:Throttle("harvestsouls", 20) then return end
    local now = GetTime()
    StopPhaseTimers(self)
    self:HoldWipe(60)
    warnSouls:Show()
    wipe(fm)
    fm.enter, fm.exit = now + 6.3, now + 48
    timerDefile:Start(49)
    warnDefileSoon:Schedule(44)
    StartReaperCD(self, 56)
    local vile = lk.vileAt and lk.vileAt + 82.5 - now or 58.4
    if vile < 49 or vile > 90 then vile = 58.4 end
    timerVileSpirits:Start(vile)
    timerHarvest:Start(105)
end)
mod:On("SPELL_CAST_START", RESTORE_SOUL, function()
    local now = GetTime()
    fm.enter, fm.exit, fm.solo = fm.enter or now, now + 40, nil
end)

mod:On("SPELL_AURA_APPLIED", HARVEST_SOUL, function(_, args)
    if args:IsPlayer() then fm.mineAt, fm.zone = GetTime(), GetSubZoneText() end
end)
mod:On("SPELL_AURA_REMOVED", HARVEST_SOUL, function(_, args)
    local now = GetTime()
    -- menos de 4,5 s: lo quitó una inmunidad, no entras
    if not args:IsPlayer() or not fm.mineAt or now - fm.mineAt < 4.5 or UnitIsDeadOrGhost("player") then return end
    fm.enter, fm.exit, fm.solo, fm.moved = now, now + 60, true, nil
end)

C.EncounterBarPanel(mod, {
    key = "frostmourne", icon = "INV_Sword_122",
    title = function() return L.LK_FM_SOLO end,
    active = function() return mod.inCombat and fm.exit ~= nil end,
    defaults = {},
    update = function(s, _, now)
        if now < fm.enter then return false end
        local rem = fm.exit - now
        if rem <= 0 or UnitIsDeadOrGhost("player") then fm.exit = nil; return false end
        s.center = L.LK_FM_OUT
        if fm.solo then
            local zone = GetSubZoneText()
            if zone ~= fm.zone then fm.moved = true
            elseif fm.moved then fm.exit = nil; return false end      -- ya has vuelto
            s.center = L.LK_FM_SOLO
            -- si Terenas muere, mueres con él
            local unit = mod:FindUnitByCID(TERENAS)
            local max = unit and UnitHealthMax(unit) or 0
            if max > 0 then s.center = string.format("%s: %s %d%%", L.LK_FM_SOLO, UnitName(unit), UnitHealth(unit) / max * 100) end
        end
        s.value, s.max = rem, fm.exit - fm.enter
        s.valueText, s.big, s.bigWarn = "", string.format("%d", math.ceil(rem)), rem <= 6
        s.color = rem <= 6 and { 1, 0.35, 0.2 } or { 0.35, 0.7, 1 }
        s.leftIcon = FURY
    end,
})

-- Furia de Agonia de Escarcha (10%): toda la banda muere y revive tras la escena. No es un wipe.
mod:On("SPELL_CAST_START", FURY, function(self)
    self:HoldWipe(200)
    fm.exit = nil
    StopPhaseTimers(self)
end)

-------------------------------------------------------------------------------
-- (2.3) Como los WeakAuras de NoM0Re: marca sobre la cabeza de quien recibe Profanar / Trampa de las Sombras y
-- de quien lleva Plaga necrotica. Detector de "vuelo" (Shadow Trap Flight Detector): quien sale despedido por la
-- trampa (73529) se anuncia por el canal elegido. Panel de la trampa: objetivo de cada una y a quien lanzo.
-------------------------------------------------------------------------------
local TRAP_HIT = 73529
local traps, trapN = {}, 0

C.CircleSource(mod, "lkdefile", DEFILE, { label = function() return C.SpellName(DEFILE) end })
C.CircleSource(mod, "lktrap", SHADOW_TRAP, { label = function() return C.SpellName(SHADOW_TRAP) end })
C.CircleSource(mod, "lknecrotic", 70337, { label = function() return C.SpellName(70337) end })

mod:AddOption("trap_announce", false, function() return L.LK_OPT_TRAP_ANNOUNCE end, "announce", TRAP_HIT)
local function TrapChannel() return mod:GetOption("trap_channel") or "auto" end

-- Canales: auto (banda o grupo), say, yell, raid, party, self (solo en tu chat)
local function Announce(msg)
    local ch = TrapChannel()
    if ch == "self" then C:Print(msg) return end
    if ch == "auto" then ch = C:GetGroupChannel() end
    if not ch then C:Print(msg) return end
    SendChatMessage(msg, ch:upper())
end

mod:On("SPELL_CAST_START", DEFILE, function(self)
    -- se sigue su mirada durante todo el lanzamiento (2 s): si cambia de victima, el circulo cambia con ella
    local fin, quien = GetTime() + 2, nil
    C.HeadMarks:Clear("lkdefile")
    self:ChaseBossTarget(LK, 1.9, function(_, target)
        if quien then C.HeadMarks:Remove("lkdefile", quien) end
        quien = target
        C.HeadMarks:Set("lkdefile", target, { icon = DEFILE, color = { 0.6, 0.2, 0.85 }, duration = math.max(1.5, fin - GetTime() + 1.5), label = C.SpellName(DEFILE) })
    end, true)
end)

mod:On("SPELL_CAST_START", SHADOW_TRAP, function(self)
    trapN = trapN + 1
    local n = trapN
    traps[n] = { n = n, at = GetTime(), target = "?", hits = {} }
    for i = n - 5, 1, -1 do traps[i] = nil end
    local quien
    self:ChaseBossTarget(LK, 0.9, function(_, target)      -- 0,5 s de lanzamiento + lo que tarde en llegar
        if traps[n] then traps[n].target = target end
        if quien then C.HeadMarks:Remove("lktrap", quien) end
        quien = target
        C.HeadMarks:Set("lktrap", target, { icon = SHADOW_TRAP, color = { 0.75, 0.55, 1 }, duration = 3.5, label = C.SpellName(SHADOW_TRAP) })
    end)
end)

mod:On({ "SPELL_DAMAGE", "SPELL_AURA_APPLIED", "SPELL_MISSED" }, TRAP_HIT, function(self, args)
    local name = args.destName
    if not name or not args:IsDestTypePlayer() then return end
    local t = traps[trapN]
    if not t or GetTime() - t.at > 15 then
        trapN = trapN + 1
        t = { n = trapN, at = GetTime(), target = "?", hits = {} }
        traps[trapN] = t
    end
    if t.hits[name] then return end
    t.hits[name] = { name = name, at = GetTime() }
    t.order = t.order or {}
    t.order[#t.order + 1] = name
    if self:GetOption("trap_announce") then
        Announce(string.format(L.LK_TRAP_FLEW, name))
    end
end)

mod:On("UNIT_DIED", nil, function(self, args)
    for _, t in pairs(traps) do
        local h = t.hits[args.destName or ""]
        if h and GetTime() - h.at < 15 then h.dead = true end
    end
end)

mod:On("SPELL_AURA_APPLIED", NECROTIC, function(self, args)
    local unit = C.GroupUnitByName(args.destName)
    local expires, duration
    if unit then
        local _, _, _, _, _, dur, exp = UnitDebuff(unit, C.SpellName(70337) or "")
        if exp and exp > 0 then expires, duration = exp, dur end
    end
    C.HeadMarks:Set("lknecrotic", args.destName, { icon = 70337, color = { 0.3, 0.85, 0.3 }, expires = expires,
                                                   duration = duration or 15, label = C.SpellName(70337) })
end)
mod:On("SPELL_AURA_REMOVED", NECROTIC, function(self, args) C.HeadMarks:Remove("lknecrotic", args.destName) end)

local function TrapLines(out, _, list)
    for _, t in ipairs(list) do
        local hits = t.order or {}
        out[#out + 1] = { string.format(L.LK_TRAP_N, t.n), (#hits > 0 and "|cffff4444" or "|cff55ff55") ..
                          string.format(L.LK_TRAP_HITS, #hits) .. "|r", header = true }
        local r, g, b = C.PanelUtil.ClassColor(t.target)
        out[#out + 1] = { t.target or "?", L.LK_TRAP_TARGET, r, g, b, icon = C.SpellIcon(SHADOW_TRAP) }
        for _, name in ipairs(hits) do
            local h = t.hits[name]
            local hr, hg, hb = C.PanelUtil.ClassColor(name)
            out[#out + 1] = { "  " .. name, h.dead and ("|cffff4444" .. L.TR_DEAD .. "|r") or ("|cffffcc33" .. L.LK_TRAP_FLY .. "|r"),
                              hr, hg, hb, icon = C.SpellIcon(TRAP_HIT) }
        end
    end
end

-- (6.0) panel del jefe (antes: panel suelto "lktrap")
local panelUpdate_lktrap = function(out, d)
        local list = {}
        for i = trapN, math.max(1, trapN - (d.keep or 2) + 1), -1 do if traps[i] then list[#list + 1] = traps[i] end end
        if #list > 0 then TrapLines(out, d, list) end
    end
C.BossPanel(mod, C.L.PANEL_lktrap, function(out) panelUpdate_lktrap(out, d_lktrap) end)

-- Cuenta atras de voz en las habilidades que matan
timerDefile.opts.countdown = true
timerHarvest.opts.countdown = true
timerTrap.opts.countdown = true

local prevStartLK = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(traps); trapN = 0
    wipe(fm); lk.vileAt = nil
    C.HeadMarks:Clear("lkdefile"); C.HeadMarks:Clear("lknecrotic")
    C.HeadMarks:Clear("lktrap")
    prevStartLK(self, delay)
    self:WatchBossGaze(LK)
end
local prevEndLK = mod.OnCombatEnd
function mod:OnCombatEnd()
    C.HeadMarks:Clear("lkdefile"); C.HeadMarks:Clear("lknecrotic")
    if prevEndLK then prevEndLK(self) end
end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(70541, { default = false, kind = "cast", key = "infest", ids = { 70541, 73779, 73780, 73781 }, dur = 2, color = { 1, 0.75, 0.2 } })
mod:Circle(72262, { default = false, kind = "cast", key = "quake", ids = { 72262 }, dur = 1.5, color = { 1, 0.75, 0.2 } })
mod:Circle(68981, { default = false, kind = "cast", key = "winter", ids = { 68981, 74270, 74271, 74272 }, dur = 2.5, color = { 1, 0.75, 0.2 } })
mod:Circle(72350, { default = false, kind = "cast", key = "fury", ids = { 72350 }, dur = 10, color = { 1, 0.75, 0.2 } })
mod:Circle(68980, { default = true, kind = "aura", key = "harvest", ids = { 68980, 74325, 74326, 74327 }, color = { 0.6, 0.4, 1 } })
mod:Circle(73654, { default = false, kind = "cast", key = "harvests", ids = { 73654, 74295, 74296, 74297 }, dur = 5, color = { 1, 0.75, 0.2 } })
mod:Circle(69242, { default = true, kind = "aura", key = "shriek", ids = { 69242, 73800, 73801, 73802 }, color = { 0.4, 0.75, 1 } })
mod:Circle(73650, { default = false, kind = "cast", key = "restore", ids = { 73650 }, dur = 40, color = { 0.4, 0.75, 1 } })
end)

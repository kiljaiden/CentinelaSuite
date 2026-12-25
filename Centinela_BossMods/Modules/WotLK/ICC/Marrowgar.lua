-- Centinela 6: ICC_Marrowgar (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ICC_Marrowgar", "ICC", function()
local mod = C:NewMod("ICC_Marrowgar")
mod:SetInstance("ICC", "inferior")

mod:SetBerserk(600)

local BONE_SPIKE = { 69057, 70826, 72088, 72089, 73144, 73145 }
local COLDFLAME  = { 69146, 70823, 70824, 70825 }
local BONE_STORM = 69076
local IMPALED    = { 69065, 72669, 72670 }

local warnBoneSpike     = mod:NewAnnounce("cast", 69057)
local warnImpaled       = mod:NewAnnounce("target", 69065)
local warnBoneStorm     = mod:NewAnnounce("spell", BONE_STORM)
local warnBoneStormSoon = mod:NewAnnounce("soon", BONE_STORM)
local specBoneStorm     = mod:NewSpecial("run", BONE_STORM)
local specColdflame     = mod:NewSpecial("move", 69146)
local timerBoneSpike    = mod:NewTimer("cd", 15, 69057)
local timerBoneStorm    = mod:NewTimer("cd", 90, BONE_STORM)
local timerBoneStormOn  = mod:NewTimer("active", 20, BONE_STORM)

function mod:OnCombatStart(delay)
    timerBoneSpike:Start(11 - delay)
    timerBoneStorm:Start(45 - delay)
    warnBoneStormSoon:Schedule(40 - delay)
end

mod:On("SPELL_CAST_START", BONE_SPIKE, function(self)
    warnBoneSpike:Show()
    timerBoneSpike:Start()
end)

mod:On("SPELL_AURA_APPLIED", IMPALED, function(self, args)
    warnImpaled:CombinedShow(0.4, args.destName)
end)

mod:On("SPELL_CAST_START", BONE_STORM, function(self)
    warnBoneStorm:Show()
    specBoneStorm:Show()
    timerBoneStorm:Start()
    warnBoneStormSoon:Schedule(85)
end)

mod:On("SPELL_AURA_APPLIED", BONE_STORM, function(self)
    -- En heroico dura mas y sigue lanzando Cementerio de huesos
    timerBoneStormOn:Start(self:IsHeroic() and 30 or 20)
    if not self:IsHeroic() then timerBoneSpike:Stop() end
end)

mod:On("SPELL_AURA_REMOVED", BONE_STORM, function(self)
    timerBoneStormOn:Stop()
    if not self:IsHeroic() then timerBoneSpike:Start(15) end
end)

mod:On({ "SPELL_AURA_APPLIED", "SPELL_DAMAGE" }, COLDFLAME, function(self, args)
    if args:IsPlayer() then specColdflame:Show() end
end)

-- Registro de fallos
mod:AddFail("coldflame", 69146)

-------------------------------------------------------------------------------
-- (2.3) Rastreador de puas: quien esta empalado, cuanto lleva y la vida de su pua.
-- La pua la invoca el propio empalado (SPELL_SUMMON 69062/72669/72670: origen = jugador, destino = pua).
-------------------------------------------------------------------------------
local L = C.L
local SPIKE_SUMMON = { 69062, 72669, 72670 }
local spikes = {}        -- guid de la pua -> { name =, at =, hp =, dead = }
local order = {}         -- guids en orden de aparicion
local timerBoned = mod:NewTimer("custom", 8, 69065, { key = "timer_boned", default = false,
                                text = function() return L.MARROW_BONED end })
local warnSpikeFree = mod:NewAnnounce("ended", 69065, { key = "warn_spike_free", default = false })
mod:AddOption("icon_impale", false, function() return L.MARROW_OPT_ICON end, "misc", 69065)

-- (6.0) circulo sobre el empalado y panel del jefe (antes: fuente de circulos y panel suelto "marrowspikes")
C.CircleSource(mod, "marrowspikes", 69065, { label = function() return C.SpellName(69065) end, kind = "after" })

local d = C.PanelSettings(mod, { showFreed = true, showTime = true },
    { showFreed = function() return L.MARROW_OPT_showFreed end, showTime = function() return L.MARROW_OPT_showTime end })

local function SpikeLines(out, d, list, now)
    local alive = 0
    for _, sp in ipairs(list) do if not sp.dead then alive = alive + 1 end end
    out[#out + 1] = { string.format(L.MARROW_SPIKES, alive), "", header = true }
    for _, sp in ipairs(list) do
        if d.showFreed or not sp.dead then
            local r, g, b = C.PanelUtil.ClassColor(sp.name)
            local secs = math.floor((sp.freedAt or now) - sp.at)
            local right
            if sp.dead then right = "|cff55ff55" .. L.MARROW_FREE .. "|r " .. secs .. "s"
            else
                local hp = sp.hp and (C.PanelUtil.PctColor(sp.hp, 30, 70) .. string.format("%.0f%%", sp.hp) .. "|r") or "?"
                right = (d.showTime and (secs .. "s  ") or "") .. hp
            end
            out[#out + 1] = { sp.name, right, r, g, b, icon = C.SpellIcon(69065),
                              pct = (not sp.dead and sp.hp) and sp.hp / 100 or nil, barColor = { 0.85, 0.8, 0.65 } }
        end
    end
end

C.BossPanel(mod, L.PANEL_marrowspikes, function(out, now)
    now = now or GetTime()
    local list = {}
    for _, guid in ipairs(order) do
        local sp = spikes[guid]
        if sp then
            if not sp.dead then
                local unit = C.FindUnitByGUID(guid)
                if unit then
                    local max = UnitHealthMax(unit)
                    if max and max > 0 then sp.hp = UnitHealth(unit) / max * 100 end
                end
            end
            if not sp.dead or now - (sp.freedAt or now) < 20 then list[#list + 1] = sp end
        end
    end
    if #list > 0 then SpikeLines(out, d, list, now) end
end)

local nextIcon = 8
mod:On("SPELL_SUMMON", SPIKE_SUMMON, function(self, args)
    local guid, name = args.destGUID, args.sourceName
    if not guid or not name then return end
    if not spikes[guid] then order[#order + 1] = guid end
    spikes[guid] = { name = name, at = GetTime() }
    timerBoned:Start()
    C.HeadMarks:Set("marrowspikes", name, { icon = 69065, color = { 0.9, 0.85, 0.7 }, keep = 60, label = C.SpellName(69065) })
    if self:GetOption("icon_impale") and C:IsLeaderOrAssist() then
        SetRaidTarget(name, nextIcon)
        nextIcon = nextIcon > 1 and nextIcon - 1 or 8
    end
end)

local function Free(guid)
    local sp = spikes[guid]
    if not sp or sp.dead then return end
    sp.dead, sp.freedAt = true, GetTime()
    C.HeadMarks:Remove("marrowspikes", sp.name)
    warnSpikeFree:Show()
    if mod:GetOption("icon_impale") and C:IsLeaderOrAssist() then
        for i = 1, 8 do if GetRaidTargetIndex(sp.name) == i then SetRaidTarget(sp.name, 0) end end
    end
end

mod:On("UNIT_DIED", nil, function(self, args)
    if spikes[args.destGUID or ""] then Free(args.destGUID) end
    -- el empalado muere: su pua deja de importar
    for guid, sp in pairs(spikes) do if sp.name == args.destName and not sp.dead then Free(guid) end end
end)

mod:On("SPELL_AURA_REMOVED", IMPALED, function(self, args)
    for guid, sp in pairs(spikes) do if sp.name == args.destName and not sp.dead then Free(guid) end end
end)

local prevStart = mod.OnCombatStart
function mod:OnCombatStart(delay)
    wipe(spikes); wipe(order); nextIcon = 8
    C.HeadMarks:Clear("marrowspikes")
    prevStart(self, delay)
end
function mod:OnCombatEnd() C.HeadMarks:Clear("marrowspikes") end

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(69076, { default = false, kind = "after", key = "bonestorm", ids = { 69076 }, dur = 20, color = { 1, 0.75, 0.2 } })
end)

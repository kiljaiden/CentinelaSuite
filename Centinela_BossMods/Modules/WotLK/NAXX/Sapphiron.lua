-- Centinela 6: NAXX_Sapphiron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/FrostwyrmLair/Sapphiron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Sapphiron", "NAXX", function()
local mod = C:NewMod("NAXX_Sapphiron")
mod:SetInstance("NAXX", "escarcha")
mod:SetBerserk(900)
mod:SetYells({
    enUS = { EmoteBreath = "takes a deep breath.", AirPhase = "Sapphiron lifts off into the air!" },
    esES = { EmoteBreath = "respira hondo.", AirPhase = "¡Sapphiron se eleva en el aire!" },
})
mod:SetLocale({
    enUS = { WarningAirPhaseSoon = "Air phase in 10 seconds", TimerAir = "Air phase", WarningAirPhaseNow = "Air phase", TimerLanding = "Landing" },
    esES = { WarningAirPhaseSoon = "Fase aérea en 10 s", TimerAir = "Fase aérea", WarningAirPhaseNow = "Fase aérea", TimerLanding = "Fase en tierra" },
})

local warn1 = mod:NewAnnounce("spell", 28542)
local warn2 = mod:NewAnnounce("soon", 28542)
local warn3 = mod:NewAnnounce("custom", nil, { key = "custom_WarningAirPhaseSoon", text = function(m) return m.L.WarningAirPhaseSoon end })
local warn4 = mod:NewAnnounce("spell", 28560)
local spec5 = mod:NewSpecial("move", 28547)
local timer6 = mod:NewTimer("cd", 24, 28542)
local timer7 = mod:NewTimer("custom", 60, nil, { key = "custom_TimerAir", text = function(m) return m.L.TimerAir end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer8 = mod:NewTimer("next", 7, 28560)
local timer9 = mod:NewTimer("cd", 8.74, 55696)
local warn10 = mod:NewAnnounce("custom", nil, { key = "custom_WarningAirPhaseNow", text = function(m) return m.L.WarningAirPhaseNow end })
local warn11 = mod:NewAnnounce("target", 28522)
local spec12 = mod:NewSpecial("spell", 28524)
local say13 = mod:NewSay(28522)
local timer14 = mod:NewTimer("custom", 24.2, nil, { key = "custom_TimerLanding", text = function(m) return m.L.TimerLanding end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer15 = mod:NewTimer("cast", 8, 28524)

function mod:OnCombatStart(delay)
    local args = nil
    warn2:Schedule(6.5 - delay)
    timer6:Start(11.92 - delay)
    timer8:Start(6.1 - delay)
    timer9:Start(8.74 - delay)
    warn3:Schedule(38.4 - delay)
    timer7:Start(48.4 - delay)
    timer6:Stop()
    timer7:Stop()
    warn10:Show()
    timer14:Start()
end

mod:On("SPELL_AURA_APPLIED", { 28522 }, function(self, args)
    warn11:CombinedShow(0.5, args and args.destName)
    if args:IsPlayer() then say13:Say() end
end)

mod:On("SPELL_AURA_APPLIED", { 28547, 55699 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 1) then spec5:Show() end
end)

mod:On("SPELL_CAST_START", { 28524 }, function(self, args)
    timer15:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 28542, 55665 }, function(self, args)
    warn1:Show()
    warn2:Schedule(18.5)
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 28560 }, function(self, args)
    warn4:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 55696 }, function(self, args)
    timer9:Start()
end)

mod:OnEmote("EmoteBreath", function(self)
    local args = nil
    timer15:Start()
    spec12:Show()
end)

mod:OnEmote("AirPhase", function(self)
    local args = nil
    timer6:Stop()
    timer7:Stop()
    warn10:Show()
    timer14:Start()
end)
end)

-- Centinela 6: NAXX_KelThuzad (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/FrostwyrmLair/Kel'Thuzad.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_KelThuzad", "NAXX", function()
local mod = C:NewMod("NAXX_KelThuzad")
mod:SetInstance("NAXX", "escarcha")
mod:SetYells({
    enUS = { YellPhase3 = "Master, I require aid!", YellGuardians = "Very well. Warriors of the frozen wastes, rise up! I command you to fight, kill and die for your master! Let none survive!" },
    esES = { YellPhase3 = "¡Maestro, necesito ayuda!", YellGuardians = "Muy bien. ¡Guerreros del desierto helado! ¡Levantaos, os ordeno luchar, matar y morir por vuestro maestro! ¡Que no sobreviva ninguno!" },
})
mod:SetLocale({
    enUS = { specwarnP2Soon = "Kel'Thuzad engages in 10 Seconds", TimerPhase2 = "Phase 2" },
    esES = { specwarnP2Soon = "Fase 2 en 10 s", TimerPhase2 = "Fase 2" },
})

local warn1 = mod:NewAnnounce("target", 27810)
local warn2 = mod:NewAnnounce("target", 27819)
local warn3 = mod:NewAnnounce("soon", 28410)
local warn4 = mod:NewAnnounce("phase", nil, { key = "phase3_4", text = "3" })
local spec5 = mod:NewSpecial("custom", nil, { key = "custom_specwarnP2Soon", text = function(m) return m.L.specwarnP2Soon end })
local spec6 = mod:NewSpecial("run", 27819)
local spec7 = mod:NewSpecial("near", 27819)
local say8 = mod:NewSay(27819)
local spec9 = mod:NewSpecial("you", 27810)
local spec10 = mod:NewSpecial("near", 27810)
local spec11 = mod:NewSpecial("spell", 29897, { default = C.RoleFilter("tank", "dps") })
local timer12 = mod:NewTimer("cd", 25, 27819)
local timer13 = mod:NewTimer("cd", 34.75, 27808)
local timer14 = mod:NewTimer("target", 5, 27810)
local timer15 = mod:NewTimer("cd", 16.78, 27810)
local timer16 = mod:NewTimer("active", 20, 28410)
local timer17 = mod:NewTimer("cd", 90, 28410)
local timer18 = mod:NewTimer("custom", 228, nil, { key = "custom_TimerPhase2", text = function(m) return m.L.TimerPhase2 end })

function mod:OnCombatStart(delay)
    local args = nil
    spec5:Schedule(218 - delay)
    timer18:Start()
end

mod:On("SPELL_CAST_SUCCESS", { 27810 }, function(self, args)
    timer14:Start(nil, args and args.destName)
    timer15:Start()
    if args:IsPlayer() then spec9:Show() end
    spec10:Show()
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 28410 }, function(self, args)
    if self:Throttle("timer17_Start", 2) then timer17:Start() end
    if self:Throttle("warn3_Schedule", 2) then warn3:Schedule(85) end
end)

mod:On("SPELL_CAST_SUCCESS", { 27819 }, function(self, args)
    timer12:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 27808 }, function(self, args)
    timer13:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 27819 }, function(self, args)
    if args:IsPlayer() then spec6:Show() end
    if args:IsPlayer() then say8:Say() end
    spec7:Show()
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 28410 }, function(self, args)
    if self:Throttle("timer16_Start", 2.5) then timer16:Start() end
end)

mod:OnYell("YellPhase3", function(self)
    local args = nil
    warn4:Show("3")
end)

mod:OnYell("YellGuardians", function(self)
    local args = nil
    spec11:Show()
end)
end)

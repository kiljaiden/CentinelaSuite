-- Centinela 6: ULD_Thorim (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Thorim.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Thorim", "ULD", function()
local mod = C:NewMod("ULD_Thorim")
mod:SetInstance("ULD", "guardianes")
mod:SetBerserk(300)
mod:SetYells({
    enUS = { YellHardModeActive = "Impossible!  Lord Thorim, I will bring your foes a frigid death!", YellPhase2 = "Impertinent whelps, you dare challenge me atop my pedestal? I will crush you myself!", YellPhase1 = "Interlopers! You mortals who dare to interfere with my sport will pay.... Wait--you...", YellKill = "Stay your arms! I yield!" },
    esES = { YellHardModeActive = "¡Imposible! ¡Thorim, mi señor, llevaré a tus enemigos a una muerte gélida!", YellPhase2 = "Gusanos impertinentes, ¿cómo osáis desafiarme en mi pedestal? ¡Os machacaré con mis propias manos!", YellPhase1 = "¡Intrusos! Vosotros, mortales que osáis interferir en mi diversión, pagaréis... Un momento...", YellKill = "¡Guardad las armas! ¡Me rindo!" },
})
mod:SetPullYell("YellPhase1")
mod:SetKillYell("YellKill")
mod:SetLocale({
    enUS = { TimerHardmode = "Hard mode" },
    esES = { TimerHardmode = "Modo difícil" },
})

local warn1 = mod:NewAnnounce("target", 62042)
local warn2 = mod:NewAnnounce("target", 62526)
local spec3 = mod:NewSpecial("near", 62526)
local say4 = mod:NewSay(62526)
local spec5 = mod:NewSpecial("move", 62017)
local timer6 = mod:NewTimer("cast", 2, 62042)
local timer7 = mod:NewTimer("cd", 14.2, 62042)
local warn8 = mod:NewAnnounce("phase", nil, { key = "phase2_8", text = "2" })
local warn9 = mod:NewAnnounce("spell", 62466)
local spec10 = mod:NewSpecial("spell", 62130)
local spec11 = mod:NewSpecial("taunt", 62130)
local timer12 = mod:NewTimer("cd", 15.2, 62466)
local timer13 = mod:NewTimer("cd", 19.6, 62130, { default = C.RoleFilter("tank") })
local timer14 = mod:NewTimer("next", 10.2, 64390)
local timer15 = mod:NewTimer("custom", 150, nil, { key = "custom_TimerHardmode", text = function(m) return m.L.TimerHardmode end, icon = "Interface\\Icons\\achievement_boss_thorim" })
local timer16 = mod:NewTimer("next", 10.4, 62605)
local timer17 = mod:NewTimer("cast", 2.5, 62605)
local timer18 = mod:NewTimer("cd", 8, 62604)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(40)
end

mod:On("SPELL_CAST_START", { 62042 }, function(self, args)
    timer6:Start()
    timer7:Start()
end)

mod:On("SPELL_CAST_START", { 62597, 62605 }, function(self, args)
    timer17:Start()
    timer16:Start()
end)

mod:On("SPELL_CAST_START", { 64390, 62131 }, function(self, args)
    timer14:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62466, 62279 }, function(self, args)
    warn9:Show()
    timer12:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62130 }, function(self, args)
    timer13:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62580, 62604 }, function(self, args)
    timer18:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62042 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 62507 }, function(self, args)
    timer15:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62130 }, function(self, args)
    if args:IsPlayer() then spec10:Show() end
    if not args:IsPlayer() then spec11:Show(args and args.destName) end
end)

mod:On("SPELL_AURA_APPLIED", { 62526, 62527 }, function(self, args)
    if args:IsPlayer() then say4:Say() end
    spec3:Show()
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 62279 }, function(self, args)
    warn9:Show()
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 62279 }, function(self, args)
    warn9:Show()
    timer12:Start()
end)

mod:On("SPELL_DAMAGE", { 62017 }, function(self, args)
    spec5:Show()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    warn8:Show("2")
    timer15:Stop()
    timer7:Stop()
    timer12:Start(35.6)
end)
end)

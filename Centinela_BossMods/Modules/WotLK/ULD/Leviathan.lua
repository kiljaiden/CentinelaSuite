-- Centinela 6: ULD_Leviathan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/FlameLeviathan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Leviathan", "ULD", function()
local mod = C:NewMod("ULD_Leviathan")
mod:SetInstance("ULD", "asedio")
mod:SetYells({
    enUS = { YellPull = "Hostile entities detected. Threat assessment protocol active. Primary target engaged. Time minus 30 seconds to re-evaluation." },
    esES = { YellPull = "Entidades hostiles detectadas. Protocolo de evaluación de amenaza activado. Objetivo principal fijado. Tiempo restante para re-evaluación: 30 segundos." },
})
mod:SetPullYell("YellPull")
mod:SetLocale({
    enUS = { warnNextPursueSoon = "Target change in 5 seconds", SpecialPursueWarnYou = "You are being pursued - Run away", warnWardofLife = "Ward of Life spawned" },
    esES = { warnNextPursueSoon = "Cambio de objetivo en 5 s", SpecialPursueWarnYou = "El leviatán te persigue - ¡huye!", warnWardofLife = "Guarda de vida" },
})

local warn1 = mod:NewAnnounce("target", 62297)
local warn2 = mod:NewAnnounce("custom", 62374, { key = "custom_warnNextPursueSoon", text = function(m) return m.L.warnNextPursueSoon end })
local spec3 = mod:NewSpecial("spell", 62475)
local spec4 = mod:NewSpecial("custom", nil, { key = "custom_SpecialPursueWarnYou", text = function(m) return m.L.SpecialPursueWarnYou end })
local timer5 = mod:NewTimer("active", 20, 62475)
local timer6 = mod:NewTimer("cast", 10, 62396)
local timer7 = mod:NewTimer("cd", 19.7, 62396)
local timer8 = mod:NewTimer("target", 30, 62374)
local spec9 = mod:NewSpecial("custom", nil, { key = "custom_warnWardofLife", text = function(m) return m.L.warnWardofLife end })
local timer10 = mod:NewTimer("next", 30, 62907)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(20 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 62396 }, function(self, args)
    timer6:Start()
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62475 }, function(self, args)
    timer5:Start()
    timer7:Stop()
    timer7:Start(40)
    spec3:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 62374 }, function(self, args)
    warn2:Schedule(5.4)
    timer8:Start(nil, args and args.destName)
    spec4:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 62297 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 62396 }, function(self, args)
    timer6:Stop()
end)

mod:On("SPELL_AURA_REMOVED", { 62374 }, function(self, args)
    timer8:Stop()
end)

mod:On("SPELL_SUMMON", { 62907 }, function(self, args)
    if self:Throttle("spec9_Show", 3) then spec9:Show() end
    if self:Throttle("timer10_Start", 3) then timer10:Start() end
end)
end)

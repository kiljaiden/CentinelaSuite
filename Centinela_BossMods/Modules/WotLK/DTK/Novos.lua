-- Centinela 6: DTK_Novos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/DrakTharon/NovosTheSummoner.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DTK_Novos", "DTK", function()
local mod = C:NewMod("DTK_Novos")
mod:SetInstance("DTK", "fortaleza")
mod:SetYells({
    enUS = { HandlerYell = "Bolster my defenses! Hurry, curse you!", Phase2 = "Surely you can see the futility of it all!", YellPull = "The chill you feel is the herald of your doom!", YellKill = "Your efforts... are in vain." },
    esES = { HandlerYell = "¡Refuerza mis defensas! ¡Deprisa, maldito!", Phase2 = "¡Seguro que ahora veis la inutilidad de todo ello!", YellPull = "¡El frío que sentís es el presagio de vuestro sino!", YellKill = "Vos efforts sont... vains." },
})
mod:SetPullYell("YellPull")
mod:SetKillYell("YellKill")

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local warn2 = mod:NewAnnounce("target", 59856)
local spec3 = mod:NewSpecial("dispel", 59856)
local spec4 = mod:NewSpecial("move", 59854)
local timer5 = mod:NewTimer("next", 20, 49179)
local timer6 = mod:NewTimer("cd", 20, 59856)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(25.5 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 59856 }, function(self, args)
    warn2:Show((args and args.destName))
    spec3:Show(args and args.destName)
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 59854 }, function(self, args)
    if self:Throttle("spec4_Show", 1) then spec4:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 59856 }, function(self, args)
    warn2:Show((args and args.destName))
    spec3:Show(args and args.destName)
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 59854 }, function(self, args)
    if self:Throttle("spec4_Show", 1) then spec4:Show() end
end)

mod:OnYell("HandlerYell", function(self)
    local args = nil
    timer5:Start()
end)

mod:OnYell("Phase2", function(self)
    local args = nil
    warn1:Show("2")
end)
end)

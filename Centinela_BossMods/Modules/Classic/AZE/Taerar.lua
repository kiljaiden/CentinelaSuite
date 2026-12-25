-- Centinela 6: AZE_Taerar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/Taerar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_Taerar", "AZE", function()
local mod = C:NewMod("AZE_Taerar")
mod:SetInstance("AZE")
mod:SetYells({
    enUS = { Pull = "Peace is but a fleeting dream! Let the NIGHTMARE reign!" },
    esES = { Pull = "¡La paz no es más que un sueño fugaz! ¡Que reine la PESADILLA!" },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("stack", 24818, { default = C.RoleFilter("tank") })
local spec2 = mod:NewSpecial("spell", 24814)
local timer3 = mod:NewTimer("cd", 21.9, 24814)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(21.5 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 24814 }, function(self, args)
    spec2:Show()
    timer3:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24818 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 24818 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)
end)

-- Centinela 6: AZE_Emeriss (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/Emeriss.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_Emeriss", "AZE", function()
local mod = C:NewMod("AZE_Emeriss")
mod:SetInstance("AZE")
mod:SetYells({
    enUS = { Pull = "Hope is a DISEASE of the soul! This land shall wither and die!" },
    esES = { Pull = "¡La esperanza es una ENFERMEDAD del alma! ¡Esta tierra se marchitará y morirá!" },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("stack", 24818, { default = C.RoleFilter("tank") })
local spec2 = mod:NewSpecial("spell", 24814)
local timer3 = mod:NewTimer("cd", 15.8, 24814)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(18.4 - delay)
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

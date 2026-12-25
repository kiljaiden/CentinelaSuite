-- Centinela 6: AZE_Lethon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/Lethon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_Lethon", "AZE", function()
local mod = C:NewMod("AZE_Lethon")
mod:SetInstance("AZE")
mod:SetYells({
    enUS = { Pull = "I can sense the SHADOW on your hearts. There can be no rest for the wicked!" },
    esES = { Pull = "Puedo sentir la SOMBRA en vuestros corazones. ¡No puede haber descanso para los malos!" },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("stack", 24818, { default = C.RoleFilter("tank") })
local spec2 = mod:NewSpecial("spell", 24814)
local timer3 = mod:NewTimer("cd", 16.8, 24814)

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

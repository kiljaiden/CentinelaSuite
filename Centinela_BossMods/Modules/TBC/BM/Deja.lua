-- Centinela 6: BM_Deja (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_BlackMorass/Deja.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BM_Deja", "BM", function()
local mod = C:NewMod("BM_Deja")
mod:SetInstance("BM", "recorrido")

local warn1 = mod:NewAnnounce("spell", 38539)
local spec2 = mod:NewSpecial("dispel", 31467, { default = C.RoleFilter("healer") })

mod:On("SPELL_CAST_START", { 38539, 31472 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 31467 }, function(self, args)
    spec2:Show(args and args.destName)
end)
end)

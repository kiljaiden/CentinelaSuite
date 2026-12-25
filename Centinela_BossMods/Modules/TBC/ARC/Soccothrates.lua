-- Centinela 6: ARC_Soccothrates (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Arcatraz/Soccothrates.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ARC_Soccothrates", "ARC", function()
local mod = C:NewMod("ARC_Soccothrates")
mod:SetInstance("ARC", "tramo2")

local warn1 = mod:NewAnnounce("spell", 36512)
local spec2 = mod:NewSpecial("dispel", 35759, { default = C.RoleFilter("healer") })

mod:On("SPELL_CAST_SUCCESS", { 36512 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 35759, 39006 }, function(self, args)
    spec2:Show(args and args.destName)
end)
end)

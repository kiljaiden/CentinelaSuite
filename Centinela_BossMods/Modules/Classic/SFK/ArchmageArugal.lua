-- Centinela 6: SFK_ArchmageArugal (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Shadowfangkeep/ArchmageArugal.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SFK_ArchmageArugal", "SFK", function()
local mod = C:NewMod("SFK_ArchmageArugal")
mod:SetInstance("SFK", "tramo2")

local warn1 = mod:NewAnnounce("target", 7621)
local warn2 = mod:NewAnnounce("spell", 7587)

mod:On("SPELL_CAST_SUCCESS", { 7587 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 7621 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

-- Centinela 6: SFK_FenrustheDevourer (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Shadowfangkeep/FenrustheDevourer.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SFK_FenrustheDevourer", "SFK", function()
local mod = C:NewMod("SFK_FenrustheDevourer")
mod:SetInstance("SFK", "tramo2")

local warn1 = mod:NewAnnounce("target", 7125)

mod:On("SPELL_AURA_APPLIED", { 7125 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

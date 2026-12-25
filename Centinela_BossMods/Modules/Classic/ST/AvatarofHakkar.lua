-- Centinela 6: ST_AvatarofHakkar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/SunkenTemple/AvatarofHakkar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ST_AvatarofHakkar", "ST", function()
local mod = C:NewMod("ST_AvatarofHakkar")
mod:SetInstance("ST", "tramo2")

local warn1 = mod:NewAnnounce("target", 12889)
local warn2 = mod:NewAnnounce("target", 12888)

mod:On("SPELL_AURA_APPLIED", { 12889 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 12888 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)

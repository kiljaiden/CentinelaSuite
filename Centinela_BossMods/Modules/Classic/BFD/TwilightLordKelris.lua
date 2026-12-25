-- Centinela 6: BFD_TwilightLordKelris (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackfathomDeeps/TwilightLordKelris.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BFD_TwilightLordKelris", "BFD", function()
local mod = C:NewMod("BFD_TwilightLordKelris")
mod:SetInstance("BFD", "tramo2")

local warn1 = mod:NewAnnounce("target", 8399)

mod:On("SPELL_AURA_APPLIED", { 8399 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

-- Centinela 6: BFD_Gelihast (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackfathomDeeps/Gelihast.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BFD_Gelihast", "BFD", function()
local mod = C:NewMod("BFD_Gelihast")
mod:SetInstance("BFD", "tramo1")

local warn1 = mod:NewAnnounce("target", 6533)

mod:On("SPELL_AURA_APPLIED", { 6533 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

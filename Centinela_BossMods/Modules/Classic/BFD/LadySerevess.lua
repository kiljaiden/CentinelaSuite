-- Centinela 6: BFD_LadySerevess (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackfathomDeeps/LadySerevess.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BFD_LadySerevess", "BFD", function()
local mod = C:NewMod("BFD_LadySerevess")
mod:SetInstance("BFD", "tramo1")

local warn1 = mod:NewAnnounce("target", 246)

mod:On("SPELL_AURA_APPLIED", { 246 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

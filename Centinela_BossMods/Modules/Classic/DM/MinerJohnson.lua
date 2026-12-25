-- Centinela 6: DM_MinerJohnson (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/MinerJohnson.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_MinerJohnson", "DM", function()
local mod = C:NewMod("DM_MinerJohnson")
mod:SetInstance("DM", "tramo2")

local warn1 = mod:NewAnnounce("target", 12097)

mod:On("SPELL_AURA_APPLIED", { 12097 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

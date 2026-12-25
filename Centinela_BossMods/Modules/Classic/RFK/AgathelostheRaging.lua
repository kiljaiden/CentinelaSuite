-- Centinela 6: RFK_AgathelostheRaging (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/AgathelostheRaging.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_AgathelostheRaging", "RFK", function()
local mod = C:NewMod("RFK_AgathelostheRaging")
mod:SetInstance("RFK", "tramo2")

local warn1 = mod:NewAnnounce("target", 8269)

mod:On("SPELL_AURA_APPLIED", { 8269 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

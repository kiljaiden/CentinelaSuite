-- Centinela 6: STRAT_WilleyHopebreaker (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/WilleyHopebreaker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_WilleyHopebreaker", "STRAT", function()
local mod = C:NewMod("STRAT_WilleyHopebreaker")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("spell", 17279, { default = false })

mod:On("SPELL_CAST_SUCCESS", { 17279 }, function(self, args)
    warn1:Show()
end)
end)

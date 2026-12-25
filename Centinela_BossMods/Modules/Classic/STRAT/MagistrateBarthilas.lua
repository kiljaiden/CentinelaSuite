-- Centinela 6: STRAT_MagistrateBarthilas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/MagistrateBarthilas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_MagistrateBarthilas", "STRAT", function()
local mod = C:NewMod("STRAT_MagistrateBarthilas")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("spell", 10887)
local warn2 = mod:NewAnnounce("spell", 14099)

mod:On("SPELL_CAST_SUCCESS", { 10887 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 14099 }, function(self, args)
    warn2:Show()
end)
end)

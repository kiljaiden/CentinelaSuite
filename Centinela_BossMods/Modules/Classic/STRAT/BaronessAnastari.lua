-- Centinela 6: STRAT_BaronessAnastari (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/BaronessAnastari.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_BaronessAnastari", "STRAT", function()
local mod = C:NewMod("STRAT_BaronessAnastari")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("target", 16867)
local warn2 = mod:NewAnnounce("target", 18327)
local spec3 = mod:NewSpecial("spell", 17244)

mod:On("SPELL_AURA_APPLIED", { 17244 }, function(self, args)
    spec3:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 16867 }, function(self, args)
    warn1:CombinedShow(0.5, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 18327 }, function(self, args)
    warn2:CombinedShow(0.5, args and args.destName)
end)
end)

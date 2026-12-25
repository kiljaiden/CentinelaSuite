-- Centinela 6: STRAT_MalekithePallid (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/MalekithePallid.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_MalekithePallid", "STRAT", function()
local mod = C:NewMod("STRAT_MalekithePallid")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("target", 16869)

mod:On("SPELL_AURA_APPLIED", { 16869 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

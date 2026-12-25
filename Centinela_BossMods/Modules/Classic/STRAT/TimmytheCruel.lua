-- Centinela 6: STRAT_TimmytheCruel (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/TimmytheCruel.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_TimmytheCruel", "STRAT", function()
local mod = C:NewMod("STRAT_TimmytheCruel")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("target", 8599)

mod:On("SPELL_AURA_APPLIED", { 8599 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

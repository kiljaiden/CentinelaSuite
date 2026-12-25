-- Centinela 6: STRAT_HearthsingerForresten (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/HearthsingerForresten.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_HearthsingerForresten", "STRAT", function()
local mod = C:NewMod("STRAT_HearthsingerForresten")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("target", 16798)
local spec2 = mod:NewSpecial("interrupt", 16798)

mod:On("SPELL_CAST_START", { 16798 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_AURA_APPLIED", { 16798 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

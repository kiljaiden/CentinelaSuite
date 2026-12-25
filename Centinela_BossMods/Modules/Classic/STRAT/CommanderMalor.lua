-- Centinela 6: STRAT_CommanderMalor (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/CommanderMalor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_CommanderMalor", "STRAT", function()
local mod = C:NewMod("STRAT_CommanderMalor")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("spell", 12734)
local spec2 = mod:NewSpecial("interrupt", 15245)

mod:On("SPELL_CAST_START", { 15245 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 12734 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)
end)

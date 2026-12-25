-- Centinela 6: STRAT_Balnazzar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/Balnazzar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_Balnazzar", "STRAT", function()
local mod = C:NewMod("STRAT_Balnazzar")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("target", 17405)
local warn2 = mod:NewAnnounce("spell", 13704)

mod:On("SPELL_CAST_SUCCESS", { 13704 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 17405 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

-- Centinela 6: STRAT_InstructorGalford (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/InstructorGalford.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_InstructorGalford", "STRAT", function()
local mod = C:NewMod("STRAT_InstructorGalford")
mod:SetInstance("STRAT", "viva")

local warn1 = mod:NewAnnounce("target", 17293)
local warn2 = mod:NewAnnounce("spell", 17366)

mod:On("SPELL_CAST_SUCCESS", { 17366 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 17293 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

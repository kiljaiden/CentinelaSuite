-- Centinela 6: MECH_Pathaleon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Mechanar/Pathaleon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MECH_Pathaleon", "MECH", function()
local mod = C:NewMod("MECH_Pathaleon")
mod:SetInstance("MECH", "mechanar")

local warn1 = mod:NewAnnounce("target", 35280)
local timer2 = mod:NewTimer("target", 10, 35280)

mod:On("SPELL_AURA_APPLIED", { 35280 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 35280 }, function(self, args)
    timer2:Stop(args and args.destName)
end)
end)

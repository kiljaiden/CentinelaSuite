-- Centinela 6: SM_HighInquisitorFairbanks (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/HighInquisitorFairbanks.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_HighInquisitorFairbanks", "SM", function()
local mod = C:NewMod("SM_HighInquisitorFairbanks")
mod:SetInstance("SM", "catedral")

local warn1 = mod:NewAnnounce("target", 8282)

mod:On("SPELL_AURA_APPLIED", { 8282 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

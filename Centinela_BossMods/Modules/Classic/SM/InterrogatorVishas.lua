-- Centinela 6: SM_InterrogatorVishas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/InterrogatorVishas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_InterrogatorVishas", "SM", function()
local mod = C:NewMod("SM_InterrogatorVishas")
mod:SetInstance("SM", "cementerio")

local warn1 = mod:NewAnnounce("target", 9034)

mod:On("SPELL_AURA_APPLIED", { 9034 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

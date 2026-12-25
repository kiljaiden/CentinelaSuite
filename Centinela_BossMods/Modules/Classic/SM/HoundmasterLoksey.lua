-- Centinela 6: SM_HoundmasterLoksey (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/HoundmasterLoksey.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_HoundmasterLoksey", "SM", function()
local mod = C:NewMod("SM_HoundmasterLoksey")
mod:SetInstance("SM", "biblioteca")

local warn1 = mod:NewAnnounce("target", 6742)

mod:On("SPELL_AURA_APPLIED", { 6742 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

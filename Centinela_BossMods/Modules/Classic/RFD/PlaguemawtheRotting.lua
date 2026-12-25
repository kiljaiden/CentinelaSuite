-- Centinela 6: RFD_PlaguemawtheRotting (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/PlaguemawtheRotting.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_PlaguemawtheRotting", "RFD", function()
local mod = C:NewMod("RFD_PlaguemawtheRotting")
mod:SetInstance("RFD", "tramo2")

local warn1 = mod:NewAnnounce("target", 11442)
local spec2 = mod:NewSpecial("dispel", 12946)

mod:On("SPELL_AURA_APPLIED", { 12946 }, function(self, args)
    spec2:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 11442 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

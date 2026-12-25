-- Centinela 6: BRS_GeneralDrakkisath (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/UpperBlackrockSpire/GeneralDrakkisath.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BRS_GeneralDrakkisath", "BRS", function()
local mod = C:NewMod("BRS_GeneralDrakkisath")
mod:SetInstance("BRS", "superior")

local warn1 = mod:NewAnnounce("target", 16805)
local timer2 = mod:NewTimer("target", 10, 16805)

mod:On("SPELL_AURA_APPLIED", { 16805 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 16805 }, function(self, args)
    timer2:Stop(args and args.destName)
end)
end)

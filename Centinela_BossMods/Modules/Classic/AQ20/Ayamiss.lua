-- Centinela 6: AQ20_Ayamiss (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Ayamiss.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Ayamiss", "AQ20", function()
local mod = C:NewMod("AQ20_Ayamiss")
mod:SetInstance("AQ20", "ruinas")

local warn1 = mod:NewAnnounce("target", 25725)
local warn2 = mod:NewAnnounce("target", 8269)
local timer3 = mod:NewTimer("target", 10, 25725)

mod:On("SPELL_AURA_APPLIED", { 25725 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 8269 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 25725 }, function(self, args)
    timer3:Stop(args and args.destName)
end)
end)

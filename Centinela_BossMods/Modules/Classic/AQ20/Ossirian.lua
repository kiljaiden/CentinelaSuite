-- Centinela 6: AQ20_Ossirian (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Ossirian.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Ossirian", "AQ20", function()
local mod = C:NewMod("AQ20_Ossirian")
mod:SetInstance("AQ20", "osirio")

local warn1 = mod:NewAnnounce("spell", 25176)
local warn2 = mod:NewAnnounce("target", 25189)
local timer3 = mod:NewTimer("target", 10, 25189)

mod:On("SPELL_AURA_APPLIED", { 25176 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 25189 }, function(self, args)
    warn2:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 25189 }, function(self, args)
    timer3:Stop(args and args.destName)
end)
end)

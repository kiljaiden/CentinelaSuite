-- Centinela 6: ZF_ThekatheMartyr (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/ThekatheMartyr.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_ThekatheMartyr", "ZF", function()
local mod = C:NewMod("ZF_ThekatheMartyr")
mod:SetInstance("ZF", "tramo1")

local warn1 = mod:NewAnnounce("target", 8600)
local warn2 = mod:NewAnnounce("spell", 11089)

mod:On("SPELL_CAST_SUCCESS", { 11089 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 8600 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

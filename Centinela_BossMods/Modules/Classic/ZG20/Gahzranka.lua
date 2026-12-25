-- Centinela 6: ZG20_Gahzranka (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Gahzranka.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Gahzranka", "ZG20", function()
local mod = C:NewMod("ZG20_Gahzranka")
mod:SetInstance("ZG20", "altares")

local warn1 = mod:NewAnnounce("cast", 16099)
local warn2 = mod:NewAnnounce("cast", 22421)

mod:On("SPELL_CAST_START", { 16099 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 22421 }, function(self, args)
    warn2:Show()
end)
end)

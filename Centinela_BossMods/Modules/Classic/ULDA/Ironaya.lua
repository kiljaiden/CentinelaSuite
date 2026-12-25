-- Centinela 6: ULDA_Ironaya (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/Ironaya.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_Ironaya", "ULDA", function()
local mod = C:NewMod("ULDA_Ironaya")
mod:SetInstance("ULDA", "tramo1")

local warn1 = mod:NewAnnounce("spell", 8374)
local warn2 = mod:NewAnnounce("spell", 11876)

mod:On("SPELL_CAST_SUCCESS", { 8374 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 11876 }, function(self, args)
    warn2:Show()
end)
end)

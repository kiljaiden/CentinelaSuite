-- Centinela 6: AK_Jedoga (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AhnKahet/JedogaShadowseeker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AK_Jedoga", "AK", function()
local mod = C:NewMod("AK_Jedoga")
mod:SetInstance("AK", "olvidados")

local warn1 = mod:NewAnnounce("spell", 56926)
local warn2 = mod:NewAnnounce("spell", 56855)

mod:On("SPELL_CAST_SUCCESS", { 56926, 60029 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 56855, 60030 }, function(self, args)
    warn2:Show()
end)
end)

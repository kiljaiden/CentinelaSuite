-- Centinela 6: MARA_Noxxion (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/Noxxion.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_Noxxion", "MARA", function()
local mod = C:NewMod("MARA_Noxxion")
mod:SetInstance("MARA", "tramo1")

local warn1 = mod:NewAnnounce("spell", 21707)
local warn2 = mod:NewAnnounce("spell", 10966)

mod:On("SPELL_CAST_SUCCESS", { 10966 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 21707 }, function(self, args)
    warn1:Show()
end)
end)

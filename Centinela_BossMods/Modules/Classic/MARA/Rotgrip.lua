-- Centinela 6: MARA_Rotgrip (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/Rotgrip.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_Rotgrip", "MARA", function()
local mod = C:NewMod("MARA_Rotgrip")
mod:SetInstance("MARA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 16495)

mod:On("SPELL_CAST_SUCCESS", { 16495 }, function(self, args)
    warn1:Show()
end)
end)

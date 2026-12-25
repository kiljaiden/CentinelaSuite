-- Centinela 6: SM_BloodmageThalnos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ScarletMonastery/BloodmageThalnos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SM_BloodmageThalnos", "SM", function()
local mod = C:NewMod("SM_BloodmageThalnos")
mod:SetInstance("SM", "cementerio")

local warn1 = mod:NewAnnounce("spell", 8814)
local warn2 = mod:NewAnnounce("spell", 12470)

mod:On("SPELL_CAST_START", { 8814 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 12470 }, function(self, args)
    warn2:Show()
end)
end)

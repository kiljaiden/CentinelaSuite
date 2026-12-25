-- Centinela 6: GNOMER_CrowdPummeler (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Gnomeregan/CrowdPummeler.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GNOMER_CrowdPummeler", "GNOMER", function()
local mod = C:NewMod("GNOMER_CrowdPummeler")
mod:SetInstance("GNOMER", "tramo2")

local spec1 = mod:NewSpecial("spell", 10887)

mod:On("SPELL_CAST_SUCCESS", { 10887 }, function(self, args)
    spec1:Show()
end)
end)

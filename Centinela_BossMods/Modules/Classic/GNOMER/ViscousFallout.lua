-- Centinela 6: GNOMER_ViscousFallout (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Gnomeregan/ViscousFallout.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GNOMER_ViscousFallout", "GNOMER", function()
local mod = C:NewMod("GNOMER_ViscousFallout")
mod:SetInstance("GNOMER", "tramo1")

local warn1 = mod:NewAnnounce("spell", 21687)

mod:On("SPELL_CAST_SUCCESS", { 21687 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: RFK_EarthcallerHalmgar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/EarthcallerHalmgar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_EarthcallerHalmgar", "RFK", function()
local mod = C:NewMod("RFK_EarthcallerHalmgar")
mod:SetInstance("RFK", "tramo2")

local warn1 = mod:NewAnnounce("spell", 8270)

mod:On("SPELL_CAST_SUCCESS", { 8270 }, function(self, args)
    warn1:Show()
end)
end)

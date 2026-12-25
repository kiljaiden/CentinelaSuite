-- Centinela 6: BFD_GhamooRa (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackfathomDeeps/GhamooRa.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BFD_GhamooRa", "BFD", function()
local mod = C:NewMod("BFD_GhamooRa")
mod:SetInstance("BFD", "tramo1")

local warn1 = mod:NewAnnounce("spell", 5568)

mod:On("SPELL_CAST_SUCCESS", { 5568 }, function(self, args)
    warn1:Show()
end)
end)

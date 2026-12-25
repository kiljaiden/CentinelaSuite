-- Centinela 6: WC_VerantheEverliving (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/WailingCaverns/VerantheEverliving.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("WC_VerantheEverliving", "WC", function()
local mod = C:NewMod("WC_VerantheEverliving")
mod:SetInstance("WC", "tramo2")

local warn1 = mod:NewAnnounce("spell", 8142)

mod:On("SPELL_CAST_START", { 8142 }, function(self, args)
    warn1:Show()
end)
end)

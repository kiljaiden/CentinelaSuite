-- Centinela 6: ULDA_AncientStoneKeeper (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/AncientStoneKeeper.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_AncientStoneKeeper", "ULDA", function()
local mod = C:NewMod("ULDA_AncientStoneKeeper")
mod:SetInstance("ULDA", "tramo1")

local warn1 = mod:NewAnnounce("spell", 10132)

mod:On("SPELL_CAST_SUCCESS", { 10132, 10094 }, function(self, args)
    warn1:Show()
end)
end)

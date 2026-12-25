-- Centinela 6: BFD_Akumai (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackfathomDeeps/Akumai.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BFD_Akumai", "BFD", function()
local mod = C:NewMod("BFD_Akumai")
mod:SetInstance("BFD", "tramo2")

local warn1 = mod:NewAnnounce("spell", 3490)

mod:On("SPELL_CAST_SUCCESS", { 3490 }, function(self, args)
    warn1:Show()
end)
end)

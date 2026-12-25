-- Centinela 6: MT_Yor (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_Tombs/Yor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MT_Yor", "MT", function()
local mod = C:NewMod("MT_Yor")
mod:SetInstance("MT", "tramo2")

local warn1 = mod:NewAnnounce("spell", 36405)

mod:On("SPELL_CAST_SUCCESS", { 36405 }, function(self, args)
    warn1:Show()
end)
end)

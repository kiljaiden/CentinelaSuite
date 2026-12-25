-- Centinela 6: MT_Pandemonius (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_Tombs/Pandemonius.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MT_Pandemonius", "MT", function()
local mod = C:NewMod("MT_Pandemonius")
mod:SetInstance("MT", "tramo1")

local spec1 = mod:NewSpecial("stop", 32358)
local timer2 = mod:NewTimer("active", 7, 32358)

mod:On("SPELL_CAST_START", { 32358, 38759 }, function(self, args)
    spec1:Show()
    timer2:Start()
end)
end)

-- Centinela 6: RFD_Glutton (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/Glutton.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_Glutton", "RFD", function()
local mod = C:NewMod("RFD_Glutton")
mod:SetInstance("RFD", "tramo2")

local warn1 = mod:NewAnnounce("spell", 12795)

mod:On("SPELL_CAST_SUCCESS", { 12795 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)
end)

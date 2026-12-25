-- Centinela 6: UB_Hungarfen (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Underbog/Hungarfen.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UB_Hungarfen", "UB", function()
local mod = C:NewMod("UB_Hungarfen")
mod:SetInstance("UB", "tramo1")

local warn1 = mod:NewAnnounce("spell", 31673)

mod:On("SPELL_CAST_SUCCESS", { 31673 }, function(self, args)
    warn1:Show()
end)
end)

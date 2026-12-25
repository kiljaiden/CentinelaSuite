-- Centinela 6: UB_Ghazan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Underbog/Ghazan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UB_Ghazan", "UB", function()
local mod = C:NewMod("UB_Ghazan")
mod:SetInstance("UB", "tramo1")

local warn1 = mod:NewAnnounce("spell", 15716)

mod:On("SPELL_AURA_APPLIED", { 15716 }, function(self, args)
    warn1:Show()
end)
end)

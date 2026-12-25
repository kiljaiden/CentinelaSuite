-- Centinela 6: UB_Muselek (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Underbog/Muselek.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UB_Muselek", "UB", function()
local mod = C:NewMod("UB_Muselek")
mod:SetInstance("UB", "tramo2")

local warn1 = mod:NewAnnounce("spell", 31429)
local warn2 = mod:NewAnnounce("spell", 34971)

mod:On("SPELL_AURA_APPLIED", { 31429 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 34971 }, function(self, args)
    warn2:Show()
end)
end)

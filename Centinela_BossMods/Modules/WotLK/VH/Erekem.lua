-- Centinela 6: VH_Erekem (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/VioletHold/Erekem.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VH_Erekem", "VH", function()
local mod = C:NewMod("VH_Erekem")
mod:SetInstance("VH", "celdas")

local warn1 = mod:NewAnnounce("spell", 54479)

mod:On("SPELL_AURA_APPLIED", { 54479, 59471 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: BM_Aeonus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_BlackMorass/Aeonus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BM_Aeonus", "BM", function()
local mod = C:NewMod("BM_Aeonus")
mod:SetInstance("BM", "recorrido")

local warn1 = mod:NewAnnounce("spell", 37605)
local warn2 = mod:NewAnnounce("spell", 31422)
local timer3 = mod:NewTimer("active", 4, 31422)

mod:On("SPELL_AURA_APPLIED", { 37605 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 31422 }, function(self, args)
    warn2:Show()
    timer3:Start()
end)
end)

-- Centinela 6: OHB_EpochHunter (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_OldHillsbrad/EpochHunter.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OHB_EpochHunter", "OHB", function()
local mod = C:NewMod("OHB_EpochHunter")
mod:SetInstance("OHB", "recorrido")

local warn1 = mod:NewAnnounce("spell", 31914)
local timer2 = mod:NewTimer("active", 15, 33834)

mod:On("SPELL_AURA_APPLIED", { 33834 }, function(self, args)
    timer2:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 31914 }, function(self, args)
    warn1:Show()
end)
end)

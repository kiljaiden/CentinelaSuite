-- Centinela 6: AQ20_Moam (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Moam.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Moam", "AQ20", function()
local mod = C:NewMod("AQ20_Moam")
mod:SetInstance("AQ20", "ruinas")

local warn1 = mod:NewAnnounce("spell", 25685)
local timer2 = mod:NewTimer("next", 90, 25685)
local timer3 = mod:NewTimer("active", 90, 25685)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(90 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 25685 }, function(self, args)
    warn1:Show()
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 25685 }, function(self, args)
    timer3:Stop()
    timer2:Start()
end)
end)

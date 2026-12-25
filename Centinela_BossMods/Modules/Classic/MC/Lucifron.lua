-- Centinela 6: MC_Lucifron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Lucifron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Lucifron", "MC", function()
local mod = C:NewMod("MC_Lucifron")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19702)
local warn2 = mod:NewAnnounce("spell", 19703)
local timer3 = mod:NewTimer("cd", 20.5, 19703)
local timer4 = mod:NewTimer("cd", 20, 19702)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(7 - delay)
    timer3:Start(12 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 19702 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 19703 }, function(self, args)
    warn2:Show()
    timer3:Start()
end)
end)

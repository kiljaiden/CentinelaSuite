-- Centinela 6: HYJAL_Kazrogal (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Hyjal/Kazrogal.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HYJAL_Kazrogal", "HYJAL", function()
local mod = C:NewMod("HYJAL_Kazrogal")
mod:SetInstance("HYJAL", "horda")

local warn1 = mod:NewAnnounce("count", 31447)
local warn2 = mod:NewAnnounce("spell", 31480)
local timer3 = mod:NewTimer("active", 6.2, 31447)
local timer4 = mod:NewTimer("next", 45, 31447)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(45 - delay)
end

mod:On("SPELL_CAST_START", { 31447 }, function(self, args)
    warn1:Show(self:Count("warn1"))
    timer3:Start()
    timer4:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 31480 }, function(self, args)
    warn2:Show()
end)
end)

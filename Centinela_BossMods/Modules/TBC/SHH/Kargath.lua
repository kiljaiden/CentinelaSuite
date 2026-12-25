-- Centinela 6: SHH_Kargath (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Hellfire_ShatteredHalls/Kargath.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SHH_Kargath", "SHH", function()
local mod = C:NewMod("SHH_Kargath")
mod:SetInstance("SHH", "tramo2")

local spec1 = mod:NewSpecial("spell", 30739)
local spec2 = mod:NewSpecial("spell", 35429)
local timer3 = mod:NewTimer("cd", 31, 30739)
local timer4 = mod:NewTimer("cd", 22, 35429)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(29 - delay)
    timer4:Start(11 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 30739 }, function(self, args)
    if self:Throttle("spec1_Show", 3) then spec1:Show() end
    if self:Throttle("timer3_Start", 3) then timer3:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 35429 }, function(self, args)
    spec2:Show()
    timer4:Start()
end)
end)

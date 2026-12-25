-- Centinela 6: MARA_TinkererGizlock (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/TinkererGizlock.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_TinkererGizlock", "MARA", function()
local mod = C:NewMod("MARA_TinkererGizlock")
mod:SetInstance("MARA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 21833)
local timer2 = mod:NewTimer("cd", 20.7, 21833)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(12.8 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 21833 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

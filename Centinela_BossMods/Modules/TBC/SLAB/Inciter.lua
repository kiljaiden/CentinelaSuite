-- Centinela 6: SLAB_Inciter (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_ShadowLabyrinth/Inciter.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SLAB_Inciter", "SLAB", function()
local mod = C:NewMod("SLAB_Inciter")
mod:SetInstance("SLAB", "tramo1")

local warn1 = mod:NewAnnounce("spell", 33676)
local timer2 = mod:NewTimer("active", 15, 33676)
local timer3 = mod:NewTimer("next", 40.5, 33676)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(15 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 33676 }, function(self, args)
    warn1:Show()
    timer2:Start()
    timer3:Start()
end)
end)

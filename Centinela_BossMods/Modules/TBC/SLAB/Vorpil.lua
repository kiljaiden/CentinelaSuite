-- Centinela 6: SLAB_Vorpil (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_ShadowLabyrinth/Vorpil.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SLAB_Vorpil", "SLAB", function()
local mod = C:NewMod("SLAB_Vorpil")
mod:SetInstance("SLAB", "tramo2")

local warn1 = mod:NewAnnounce("spell", 33563)
local timer2 = mod:NewTimer("next", 37, 33563)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(40 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 33563 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

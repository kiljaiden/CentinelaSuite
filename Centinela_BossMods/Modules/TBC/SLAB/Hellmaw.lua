-- Centinela 6: SLAB_Hellmaw (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_ShadowLabyrinth/Hellmaw.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SLAB_Hellmaw", "SLAB", function()
local mod = C:NewMod("SLAB_Hellmaw")
mod:SetInstance("SLAB", "tramo1")
mod:SetBerserk(180)

local warn1 = mod:NewAnnounce("spell", 33547)
local timer2 = mod:NewTimer("next", 25, 33547)

mod:On("SPELL_CAST_SUCCESS", { 33547 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

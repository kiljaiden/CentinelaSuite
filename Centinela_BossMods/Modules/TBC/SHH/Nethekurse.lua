-- Centinela 6: SHH_Nethekurse (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Hellfire_ShatteredHalls/Nethekurse.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SHH_Nethekurse", "SHH", function()
local mod = C:NewMod("SHH_Nethekurse")
mod:SetInstance("SHH", "tramo1")

local warn1 = mod:NewAnnounce("spell", 30496)
local timer2 = mod:NewTimer("next", 8.5, 30496)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(8.3 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 30496 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

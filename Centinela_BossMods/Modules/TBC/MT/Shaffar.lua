-- Centinela 6: MT_Shaffar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_Tombs/Shaffar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MT_Shaffar", "MT", function()
local mod = C:NewMod("MT_Shaffar")
mod:SetInstance("MT", "tramo2")

local spec1 = mod:NewSpecial("spell", 32371, { default = C.RoleFilter("tank", "dps") })

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 32371 }, function(self, args)
    if self:Throttle("spec1_Show", 5) then spec1:Show() end
end)
end)

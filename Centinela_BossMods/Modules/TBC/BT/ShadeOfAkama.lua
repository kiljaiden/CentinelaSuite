-- Centinela 6: BT_ShadeOfAkama (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/ShadeOfAkama.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_ShadeOfAkama", "BT", function()
local mod = C:NewMod("BT_ShadeOfAkama")
mod:SetInstance("BT", "santuario")

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 40607, 40955 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show("2") end
end)
end)

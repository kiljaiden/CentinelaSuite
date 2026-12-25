-- Centinela 6: DM_EdwinVanCleef (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/EdwinVanCleef.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_EdwinVanCleef", "DM", function()
local mod = C:NewMod("DM_EdwinVanCleef")
mod:SetInstance("DM", "tramo2")

local warn1 = mod:NewAnnounce("spell", 3391)
local warn2 = mod:NewAnnounce("spell", 5200)

mod:On("SPELL_CAST_SUCCESS", { 5200 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 3391 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: RFK_OverlordRamtusk (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/OverlordRamtusk.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_OverlordRamtusk", "RFK", function()
local mod = C:NewMod("RFK_OverlordRamtusk")
mod:SetInstance("RFK", "tramo2")

local warn1 = mod:NewAnnounce("cast", 8259)

mod:On("SPELL_CAST_START", { 8259 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
end)
end)

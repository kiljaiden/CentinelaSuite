-- Centinela 6: DTK_Tharonja (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/DrakTharon/ProphetTharonja.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DTK_Tharonja", "DTK", function()
local mod = C:NewMod("DTK_Tharonja")
mod:SetInstance("DTK", "altar")

local warn1 = mod:NewAnnounce("spell", 49548)
local warn2 = mod:NewAnnounce("soon", 49356)
local warn3 = mod:NewAnnounce("spell", 49356)

mod:On("SPELL_CAST_SUCCESS", { 49548, 59969 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 49356 }, function(self, args)
    if self:Throttle("warn2_Show", 1) then warn2:Show() end
    if self:Throttle("warn3_Schedule", 1) then warn3:Schedule(5) end
end)
end)

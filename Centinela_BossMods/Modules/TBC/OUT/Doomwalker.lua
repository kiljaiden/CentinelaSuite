-- Centinela 6: OUT_Doomwalker (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Outland/Doomwalker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OUT_Doomwalker", "OUT", function()
local mod = C:NewMod("OUT_Doomwalker")
mod:SetInstance("OUT")

local warn1 = mod:NewAnnounce("spell", 32637)
local warn2 = mod:NewAnnounce("spell", 32686)
local timer3 = mod:NewTimer("cd", 42, 32637)
local timer4 = mod:NewTimer("cd", 52, 32686)
local timer5 = mod:NewTimer("active", 8, 32686)

mod:On("SPELL_CAST_START", { 32637 }, function(self, args)
    if self:Throttle("warn1_Show", 10) then warn1:Show() end
    if self:Throttle("timer3_Show", 10) then timer3:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 32686 }, function(self, args)
    if self:Throttle("warn2_Show", 30) then warn2:Show() end
    if self:Throttle("timer5_Start", 30) then timer5:Start() end
    if self:Throttle("timer4_Show", 30) then timer4:Start() end
end)
end)

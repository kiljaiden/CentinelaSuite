-- Centinela 6: BOT_Sarannis (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Botanica/Sarannis.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BOT_Sarannis", "BOT", function()
local mod = C:NewMod("BOT_Sarannis")
mod:SetInstance("BOT", "tramo1")

local warn1 = mod:NewAnnounce("spell", 34803)
local warn2 = mod:NewAnnounce("soon", 34803)
local timer3 = mod:NewTimer("cd", 60, 34803)

function mod:OnCombatStart(delay)
    local args = nil
    if not (not self:IsHeroic()) then timer3:Start(60 - delay) end
    if not (not self:IsHeroic()) then warn2:Schedule(55 - delay) end
end

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 34803 }, function(self, args)
    if self:Throttle("timer3_Start", 3) then timer3:Start(60) end
    if self:Throttle("warn2_Schedule", 3) then warn2:Schedule(55) end
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
end)
end)

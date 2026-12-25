-- Centinela 6: NAXX_Gluth (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ConstructQuarter/Gluth.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Gluth", "NAXX", function()
local mod = C:NewMod("NAXX_Gluth")
mod:SetInstance("NAXX", "ensamblaje")
mod:SetBerserk(420)

local warn1 = mod:NewAnnounce("target", 19451)
local warn2 = mod:NewAnnounce("soon", 28374)
local warn3 = mod:NewAnnounce("spell", 28374)
local spec4 = mod:NewSpecial("dispel", 19451)
local timer5 = mod:NewTimer("active", 8, 19451)
local timer6 = mod:NewTimer("cd", 104, 28374)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(110 - delay)
    warn2:Schedule(100 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 28371 }, function(self, args)
    spec4:Show(args and args.destName)
    warn1:Show((args and args.destName))
    timer5:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 28371 }, function(self, args)
    timer5:Stop()
end)

mod:On("SPELL_DAMAGE", { 28375, 54426 }, function(self, args)
    if self:Throttle("warn3_Show", 20) then warn3:Show() end
    if self:Throttle("timer6_Start", 20) then timer6:Start() end
    if self:Throttle("warn2_Schedule", 20) then warn2:Schedule(96) end
end)
end)

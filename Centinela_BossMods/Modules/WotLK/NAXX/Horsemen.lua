-- Centinela 6: NAXX_Horsemen (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/MilitaryQuarter/Horsemen.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Horsemen", "NAXX", function()
local mod = C:NewMod("NAXX_Horsemen")
mod:SetInstance("NAXX", "militar")

local warn1 = mod:NewAnnounce("spell", 57467)
local warn2 = mod:NewAnnounce("target", 28863)
local warn3 = mod:NewAnnounce("target", 28883, { default = false })
local warn4 = mod:NewAnnounce("target", 29061)
local spec5 = mod:NewSpecial("you", 28863)
local say6 = mod:NewSay(28863)
local timer7 = mod:NewTimer("next", 16, 28833)
local timer8 = mod:NewTimer("next", 16, 28835)
local timer9 = mod:NewTimer("next", 15, 28834)
local timer10 = mod:NewTimer("next", 15, 28832)
local timer11 = mod:NewTimer("cd", 11.1, 57467)
local timer12 = mod:NewTimer("cd", 13, 28883)
local timer13 = mod:NewTimer("target", 20, 29061)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start()
    timer8:Start()
    timer9:Start()
    timer10:Start()
    timer11:Start()
    timer12:Start(10.1)
end

mod:On("SPELL_CAST_START", { 28884, 57467 }, function(self, args)
    warn1:Show()
    timer11:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 28833 }, function(self, args)
    if self:Throttle("timer7_Start", 5) then timer7:Start(15) end
end)

mod:On("SPELL_CAST_SUCCESS", { 28835 }, function(self, args)
    if self:Throttle("timer8_Start", 5) then timer8:Start(15) end
end)

mod:On("SPELL_CAST_SUCCESS", { 28834 }, function(self, args)
    if self:Throttle("timer9_Start", 5) then timer9:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 28832 }, function(self, args)
    if self:Throttle("timer10_Start", 5) then timer10:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 28863 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
    if args:IsPlayer() then say6:Say() end
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 28883, 53638, 57466, 32455 }, function(self, args)
    warn3:Show((args and args.destName))
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 29061 }, function(self, args)
    warn4:Show((args and args.destName))
    timer13:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 29061 }, function(self, args)
    timer13:Stop(args and args.destName)
end)
end)

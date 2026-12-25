-- Centinela 6: SSC_Fathomlord (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/Fathomlord.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_Fathomlord", "SSC", function()
local mod = C:NewMod("SSC_Fathomlord")
mod:SetInstance("SSC", "caverna")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("spell", 38451)
local warn2 = mod:NewAnnounce("spell", 38452)
local warn3 = mod:NewAnnounce("spell", 38455)
local spec4 = mod:NewSpecial("interrupt", 38330)
local spec5 = mod:NewSpecial("switch", 38306, { default = C.RoleFilter("dps") })
local spec6 = mod:NewSpecial("switch", 38304, { default = C.RoleFilter("dps") })
local spec7 = mod:NewSpecial("switch", 38236, { default = C.RoleFilter("dps") })
local timer8 = mod:NewTimer("next", 10, 38441, { default = C.RoleFilter("healer") })
local timer9 = mod:NewTimer("cd", 20, 38445)
local timer10 = mod:NewTimer("next", 30, 38306)
local timer11 = mod:NewTimer("next", 45, 38304)
local timer12 = mod:NewTimer("next", 60, 38236)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start(10 - delay)
    timer9:Start(20 - delay)
    timer10:Start(30 - delay)
    timer11:Start(45 - delay)
    timer12:Start(60 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 38451 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 38452 }, function(self, args)
    warn2:Show()
    timer10:Stop()
    timer11:Stop()
    timer12:Start(27)
end)

mod:On("SPELL_AURA_APPLIED", { 38455 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_START", { 38330 }, function(self, args)
    spec4:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 38445 }, function(self, args)
    timer9:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 38441 }, function(self, args)
    timer8:Start()
end)

mod:On("SPELL_SUMMON", { 38306 }, function(self, args)
    spec5:Show()
    timer10:Start()
end)

mod:On("SPELL_SUMMON", { 38304 }, function(self, args)
    spec6:Show()
    timer11:Start()
end)

mod:On("SPELL_SUMMON", { 38236 }, function(self, args)
    spec7:Show()
    timer12:Start()
end)
end)

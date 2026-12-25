-- Centinela 6: ULD_XT002 (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/XT002.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_XT002", "ULD", function()
local mod = C:NewMod("ULD_XT002")
mod:SetInstance("ULD", "asedio")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 65121)
local warn2 = mod:NewAnnounce("target", 64234)
local spec3 = mod:NewSpecial("spell", 62776)
local spec4 = mod:NewSpecial("run", 65121)
local say5 = mod:NewSay(65121)
local spec6 = mod:NewSpecial("run", 64234)
local say7 = mod:NewSay(64234)
local timer8 = mod:NewTimer("cast", C.CastTime(62776), 62776)
local timer9 = mod:NewTimer("active", 8, 62776)
local timer10 = mod:NewTimer("cd", 60, 62776)
local timer11 = mod:NewTimer("target", 9, 65121)
local timer12 = mod:NewTimer("target", 9, 64234)
local timer13 = mod:NewTimer("cast", 30, 63849)
local spec14 = mod:NewSpecial("move", 64206)

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsDiff("n10")) then timer10:Start(35 - delay) end
    if not (self:IsDiff("n10")) then timer10:Start(60 - delay) end
end

mod:On("SPELL_CAST_START", { 62776 }, function(self, args)
    spec3:Show()
    timer8:Start()
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62775 }, function(self, args)
    timer9:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 63018, 65121 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if args:IsPlayer() then say5:Say() end
    warn1:Show((args and args.destName))
    timer11:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 63024, 64234 }, function(self, args)
    if args:IsPlayer() then spec6:Show() end
    if args:IsPlayer() then say7:Say() end
    warn2:Show((args and args.destName))
    timer12:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 63849 }, function(self, args)
    timer10:Stop()
    timer9:Stop()
    timer13:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 63849 }, function(self, args)
    timer13:Stop()
    timer10:Start(35.6)
end)

mod:On("SPELL_DAMAGE", { 64208, 64206 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec14_Show", 2.5) then spec14:Show() end
end)

mod:On("SPELL_MISSED", { 64208, 64206 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec14_Show", 2.5) then spec14:Show() end
end)
end)

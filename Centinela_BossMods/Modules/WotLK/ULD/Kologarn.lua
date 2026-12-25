-- Centinela 6: ULD_Kologarn (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Kologarn.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Kologarn", "ULD", function()
local mod = C:NewMod("ULD_Kologarn")
mod:SetInstance("ULD", "antecamara")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { FocusedEyebeam = "Kologarn focuses his eyes on you!" },
    esES = { FocusedEyebeam = "sus ojos en ti" },
})

local warn1 = mod:NewAnnounce("target", 63346)
local warn2 = mod:NewAnnounce("stack", 64002, { default = C.RoleFilter("tank", "healer") })
local spec3 = mod:NewSpecial("stack", 64002)
local spec4 = mod:NewSpecial("run", 63346)
local spec5 = mod:NewSpecial("near", 63346)
local say6 = mod:NewSay(63346)
local timer7 = mod:NewTimer("target", 6, 63355)
local timer8 = mod:NewTimer("cd", 14.32, 64003, { default = C.RoleFilter("tank") })
local timer9 = mod:NewTimer("cd", 15, 63346)
local timer10 = mod:NewTimer("next", 25, 62166)
local timer11 = mod:NewTimer("next", 25, 63982)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start()
    timer9:Start(21 - delay)
    timer11:Start(18.2 - delay)
    timer10:Start(24.2 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 63356, 64003 }, function(self, args)
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62166, 63981 }, function(self, args)
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64002, 63355 }, function(self, args)
    if args:IsPlayer() then spec3:Show(args and args.amount or 1) end
    if not args:IsPlayer() then warn2:Show(args and args.destName, args and args.amount or 1) end
    warn2:Show(args and args.destName, args and args.amount or 1)
    if (self:IsDiff("n10")) then timer7:Start(nil, args and args.destName) end
end)

mod:On("SPELL_DAMAGE", { 63346, 63976 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2) then spec4:Show() end
    if not args:IsPlayer() and self:Throttle("spec5_Show", 2) then spec5:Show() end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 63983 }, function(self, args)
    timer11:Start()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 63342 }, function(self, args)
    timer9:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 64002, 63355 }, function(self, args)
    if args:IsPlayer() then spec3:Show(args and args.amount or 1) end
    if not args:IsPlayer() then warn2:Show(args and args.destName, args and args.amount or 1) end
    warn2:Show(args and args.destName, args and args.amount or 1)
    if (self:IsDiff("n10")) then timer7:Start(nil, args and args.destName) end
end)

mod:On("SPELL_MISSED", { 63346, 63976 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2) then spec4:Show() end
    if not args:IsPlayer() and self:Throttle("spec5_Show", 2) then spec5:Show() end
end)

mod:OnEmote("FocusedEyebeam", function(self)
    local args = nil
    if self:Throttle("warn1_Show", 2) then warn1:Show((args and args.destName)) end
    if self:Throttle("spec4_Show", 2) then spec4:Show() end
    if self:Throttle("say6_Yell", 2) then say6:Say() end
end)
end)

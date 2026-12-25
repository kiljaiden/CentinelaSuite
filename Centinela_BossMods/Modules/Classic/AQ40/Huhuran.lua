-- Centinela 6: AQ40_Huhuran (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Huhuran.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Huhuran", "AQ40", function()
local mod = C:NewMod("AQ40_Huhuran")
mod:SetInstance("AQ40", "templo")
mod:SetBerserk(300)

local warn1 = mod:NewAnnounce("stack", 26050, { default = C.RoleFilter("tank") })
local warn2 = mod:NewAnnounce("spell", 26053)
local warn3 = mod:NewAnnounce("spell", 26051)
local warn4 = mod:NewAnnounce("spell", 26068)
local spec5 = mod:NewSpecial("stack", 26050)
local spec6 = mod:NewSpecial("taunt", 26050)
local spec7 = mod:NewSpecial("dispel", 26051)
local timer8 = mod:NewTimer("active", 12, 26180)
local timer9 = mod:NewTimer("cd", 25, 26180)
local timer10 = mod:NewTimer("cd", 11, 26053)
local timer11 = mod:NewTimer("active", 8, 26053)
local timer12 = mod:NewTimer("cd", 11.8, 26051, { default = false })
local timer13 = mod:NewTimer("target", 30, 26050, { default = C.RoleFilter("tank") })

function mod:OnCombatStart(delay)
    local args = nil
    timer12:Start(9.6 - delay)
    timer10:Start(11 - delay)
    timer9:Start(20 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 26053 }, function(self, args)
    warn2:Show()
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 26180 }, function(self, args)
    if args:IsPlayer() then timer8:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 26053 }, function(self, args)
    if args:IsPlayer() then timer11:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 26051 }, function(self, args)
    spec7:Show(args and args.destName)
    warn3:Show()
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 26068 }, function(self, args)
    warn4:Show()
    timer9:Stop()
    timer12:Stop()
    timer10:Stop()
end)

mod:On("SPELL_AURA_APPLIED", { 26050 }, function(self, args)
    if args:IsPlayer() then timer13:Start(nil, args and args.destName) end
    if args:IsPlayer() then spec5:Show(args and args.amount or 1) end
    if args:IsPlayer() then spec6:Show(args and args.destName) end
    if args:IsPlayer() then warn1:Show(args and args.destName, args and args.amount or 1) end
end)

mod:On("SPELL_AURA_REMOVED", { 26180 }, function(self, args)
    timer8:Stop()
end)

mod:On("SPELL_AURA_REMOVED", { 26053 }, function(self, args)
    if args:IsPlayer() then timer11:Stop() end
end)

mod:On("SPELL_AURA_REMOVED", { 26050 }, function(self, args)
    if args:IsPlayer() then timer13:Stop(args and args.destName) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26180 }, function(self, args)
    if args:IsPlayer() then timer8:Start() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26053 }, function(self, args)
    if args:IsPlayer() then timer11:Start() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26051 }, function(self, args)
    spec7:Show(args and args.destName)
    warn3:Show()
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26068 }, function(self, args)
    warn4:Show()
    timer9:Stop()
    timer12:Stop()
    timer10:Stop()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26050 }, function(self, args)
    if args:IsPlayer() then timer13:Start(nil, args and args.destName) end
    if args:IsPlayer() then spec5:Show(args and args.amount or 1) end
    if args:IsPlayer() then spec6:Show(args and args.destName) end
    if args:IsPlayer() then warn1:Show(args and args.destName, args and args.amount or 1) end
end)
end)

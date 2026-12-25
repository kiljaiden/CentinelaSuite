-- Centinela 6: BT_Bloodboil (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/Bloodboil.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_Bloodboil", "BT", function()
local mod = C:NewMod("BT_Bloodboil")
mod:SetInstance("BT", "santuario")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 42005)
local warn2 = mod:NewAnnounce("stack", 40481, { default = C.RoleFilter("tank") })
local warn3 = mod:NewAnnounce("target", 40491, { default = C.RoleFilter("tank") })
local spec4 = mod:NewSpecial("stack", 42005)
local timer5 = mod:NewTimer("cd", 10, 42005)
local timer6 = mod:NewTimer("cd", 20, 40491, { default = C.RoleFilter("tank") })
local warn7 = mod:NewAnnounce("target", 40604)
local warn8 = mod:NewAnnounce("soon", 40604)
local warn9 = mod:NewAnnounce("ended", 40604)
local warn10 = mod:NewAnnounce("spell", 40508)
local spec11 = mod:NewSpecial("you", 40604)
local say12 = mod:NewSay(40604)
local timer13 = mod:NewTimer("cd", 90, 40604)
local timer14 = mod:NewTimer("active", 30, 40604)

function mod:OnCombatStart(delay)
    local args = nil
    warn8:Schedule(54.6 - delay)
    timer5:Start(9.5 - delay)
    timer6:Start(9.4 - delay)
    timer13:Start(59.6 - delay)
end

mod:On("SPELL_CAST_START", { 40508 }, function(self, args)
    warn10:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 42005 }, function(self, args)
    timer5:Start(40)
end)

mod:On("SPELL_CAST_SUCCESS", { 40491 }, function(self, args)
    timer6:Start(50)
end)

mod:On("SPELL_AURA_APPLIED", { 42005 }, function(self, args)
    warn1:CombinedShow(0.8, args and args.destName)
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_APPLIED", { 40481 }, function(self, args)
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED", { 40491 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 40594 }, function(self, args)
    timer14:Start(28)
    warn8:Schedule(85)
    timer13:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 40604 }, function(self, args)
    timer14:Start()
    if args:IsPlayer() then spec11:Show() end
    if args:IsPlayer() then say12:Say() end
    if not args:IsPlayer() then warn7:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 40594 }, function(self, args)
    warn9:Show()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 42005 }, function(self, args)
    warn1:CombinedShow(0.8, args and args.destName)
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 40481 }, function(self, args)
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 40491 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 40594 }, function(self, args)
    timer14:Start(28)
    warn8:Schedule(85)
    timer13:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 40604 }, function(self, args)
    timer14:Start()
    if args:IsPlayer() then spec11:Show() end
    if args:IsPlayer() then say12:Say() end
    if not args:IsPlayer() then warn7:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REFRESH", { 42005 }, function(self, args)
    warn1:CombinedShow(0.8, args and args.destName)
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_REFRESH", { 40481 }, function(self, args)
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_REFRESH", { 40491 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REFRESH", { 40594 }, function(self, args)
    timer14:Start(28)
    warn8:Schedule(85)
    timer13:Start()
end)

mod:On("SPELL_AURA_REFRESH", { 40604 }, function(self, args)
    timer14:Start()
    if args:IsPlayer() then spec11:Show() end
    if args:IsPlayer() then say12:Say() end
    if not args:IsPlayer() then warn7:Show((args and args.destName)) end
end)
end)

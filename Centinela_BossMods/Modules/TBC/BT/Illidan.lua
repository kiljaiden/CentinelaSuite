-- Centinela 6: BT_Illidan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/Illidan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_Illidan", "BT", function()
local mod = C:NewMod("BT_Illidan")
mod:SetInstance("BT", "cima")
mod:SetBerserk(1500)

local warn1 = mod:NewAnnounce("soon", 41032, { default = C.RoleFilter("tank") })
local warn2 = mod:NewAnnounce("spell", 40904, { default = C.RoleFilter("tank") })
local warn3 = mod:NewAnnounce("target", 41917)
local spec4 = mod:NewSpecial("spell", 41032, { default = C.RoleFilter("tank") })
local spec5 = mod:NewSpecial("taunt", 41032, { default = C.RoleFilter("tank") })
local spec6 = mod:NewSpecial("move", 40832)
local spec7 = mod:NewSpecial("you", 41917)
local timer8 = mod:NewTimer("cd", 10, 41032, { default = C.RoleFilter("tank") })
local timer9 = mod:NewTimer("cd", 35, 40904, { default = C.RoleFilter("tank") })
local timer10 = mod:NewTimer("next", 30, 40832)
local timer11 = mod:NewTimer("target", 10, 41917, { default = false })
local warn12 = mod:NewAnnounce("phase", nil, { key = "phase2_12", text = "2" })
local warn13 = mod:NewAnnounce("target", 40585)
local spec14 = mod:NewSpecial("run", 40585)
local spec15 = mod:NewSpecial("spell", 39869)
local timer16 = mod:NewTimer("target", 10, 40585, { default = false })
local timer17 = mod:NewTimer("cd", 44, 40585)
local timer18 = mod:NewTimer("cd", 30, 40018)
local warn19 = mod:NewAnnounce("target", 40932)
local warn20 = mod:NewAnnounce("spell", 41131)
local warn21 = mod:NewAnnounce("target", 41117)
local spec22 = mod:NewSpecial("switch", 41117, { default = C.RoleFilter("dps") })
local timer23 = mod:NewTimer("cd", 20, 41131)
local warn24 = mod:NewAnnounce("spell", 40683)
local timer25 = mod:NewTimer("active", 10, 40683)
local warn26 = mod:NewAnnounce("spell", 40695)
local timer27 = mod:NewTimer("active", 15, 40695)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start()
    timer10:Start()
end

mod:On("SPELL_CAST_START", { 40904 }, function(self, args)
    warn2:Show()
    timer9:Start()
end)

mod:On("SPELL_CAST_START", { 41117 }, function(self, args)
    spec22:Show()
end)

mod:On("SPELL_CAST_START", { 39849 }, function(self, args)
    timer8:Stop()
    timer10:Stop()
    warn12:Show("2")
    timer17:Start(85)
    timer18:Start()
end)

mod:On("SPELL_CAST_START", { 41032 }, function(self, args)
    warn1:Schedule(7)
    timer8:Start()
    spec4:Show()
end)

mod:On("SPELL_CAST_START", { 40832 }, function(self, args)
    timer10:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 41126 }, function(self, args)
    warn20:Show()
    timer23:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41917, 41914 }, function(self, args)
    timer11:Start(nil, args and args.destName)
    if args:IsPlayer() then spec7:Show() end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 40585 }, function(self, args)
    timer16:Start(nil, args and args.destName)
    timer17:Start()
    if args:IsPlayer() then spec14:Show() end
    if not args:IsPlayer() then warn13:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 40932 }, function(self, args)
    warn19:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 41083 }, function(self, args)
    warn21:CombinedShow(1, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 40683 }, function(self, args)
    warn24:Show()
    timer25:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 40695 }, function(self, args)
    warn26:Show()
    timer27:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 41032 }, function(self, args)
    if not args:IsPlayer() then spec5:Show(args and args.destName) end
end)

mod:On("SPELL_AURA_APPLIED", { 39869 }, function(self, args)
    spec15:Show()
end)

mod:On("SPELL_AURA_REMOVED", { 41917, 41914 }, function(self, args)
    timer11:Stop(args and args.destName)
end)

mod:On("SPELL_DAMAGE", { 40841, 40832, 40611 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec6_Show", 4) then spec6:Show() end
end)

mod:On("SPELL_MISSED", { 40841, 40832, 40611 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec6_Show", 4) then spec6:Show() end
end)
end)

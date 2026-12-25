-- Centinela 6: SWP_Brutallus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/Brutallus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_Brutallus", "SWP", function()
local mod = C:NewMod("SWP_Brutallus")
mod:SetInstance("SWP", "patio")
mod:SetBerserk(300)
mod:SetYells({
    enUS = { Pull = "Ah, more lambs to the slaughter!" },
    esES = { Pull = "¡Ah, más corderos al matadero!" },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("spell", 45150)
local warn2 = mod:NewAnnounce("target", 46394, { default = false })
local warn3 = mod:NewAnnounce("target", 45185, { default = C.RoleFilter("tank") })
local spec4 = mod:NewSpecial("you", 45185, { default = C.RoleFilter("tank") })
local spec5 = mod:NewSpecial("taunt", 45185, { default = C.RoleFilter("tank") })
local spec6 = mod:NewSpecial("stack", 45150)
local spec7 = mod:NewSpecial("you", 46394)
local say8 = mod:NewSay(46394)
local timer9 = mod:NewTimer("next", 12, 45150)
local timer10 = mod:NewTimer("cd", 30, 45185)
local timer11 = mod:NewTimer("target", 60, 46394)
local timer12 = mod:NewTimer("next", 20, 46394)

function mod:OnCombatStart(delay)
    local args = nil
    timer12:Start(20 - delay)
    timer10:Start(30 - delay)
    timer9:Start(11 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 46394 }, function(self, args)
    warn2:Show((args and args.destName))
    timer11:Start(nil, args and args.destName)
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
end)

mod:On("SPELL_AURA_APPLIED", { 45185 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then spec5:Show(args and args.destName) end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 45150 }, function(self, args)
    if args:IsPlayer() then spec6:Show(args and args.amount or 1) end
end)

mod:On("SPELL_AURA_REMOVED", { 46394 }, function(self, args)
    timer11:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_START", { 45150 }, function(self, args)
    warn1:Show()
    timer9:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 45185 }, function(self, args)
    timer10:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 45141 }, function(self, args)
    timer12:Start()
end)

mod:On("SPELL_MISSED", { 46394 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 46394 }, function(self, args)
    warn2:Show((args and args.destName))
    timer11:Start(nil, args and args.destName)
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45185 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then spec5:Show(args and args.destName) end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45150 }, function(self, args)
    if args:IsPlayer() then spec6:Show(args and args.amount or 1) end
end)
end)

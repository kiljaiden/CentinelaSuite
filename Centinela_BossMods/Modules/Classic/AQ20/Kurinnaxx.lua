-- Centinela 6: AQ20_Kurinnaxx (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ20/Kurinnaxx.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ20_Kurinnaxx", "AQ20", function()
local mod = C:NewMod("AQ20_Kurinnaxx")
mod:SetInstance("AQ20", "ruinas")

local warn1 = mod:NewAnnounce("stack", 25646, { default = C.RoleFilter("tank") })
local warn2 = mod:NewAnnounce("target", 25656)
local warn3 = mod:NewAnnounce("target", 26527)
local spec4 = mod:NewSpecial("you", 25656)
local say5 = mod:NewSay(25656)
local spec6 = mod:NewSpecial("stack", 25646)
local spec7 = mod:NewSpecial("taunt", 25646)
local timer8 = mod:NewTimer("target", 15, 25646, { default = C.RoleFilter("tank") })
local timer9 = mod:NewTimer("cd", 8, 25656)

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(8 - delay)
end

mod:On("SPELL_CREATE", { 25648 }, function(self, args)
    timer9:Start()
    spec4:Show()
    say5:Say()
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 25646, 26527 }, function(self, args)
    timer8:Start(nil, args and args.destName)
    if args:IsPlayer() then spec6:Show(args and args.amount or 1) end
    spec7:Show(args and args.destName)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED", { 26527 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 25646 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 25646 }, function(self, args)
    timer8:Start(nil, args and args.destName)
    if args:IsPlayer() then spec6:Show(args and args.amount or 1) end
    spec7:Show(args and args.destName)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 26527 }, function(self, args)
    warn3:Show((args and args.destName))
end)
end)

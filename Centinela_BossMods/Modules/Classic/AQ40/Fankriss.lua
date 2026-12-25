-- Centinela 6: AQ40_Fankriss (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Fankriss.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Fankriss", "AQ40", function()
local mod = C:NewMod("AQ40_Fankriss")
mod:SetInstance("AQ40", "templo")

local warn1 = mod:NewAnnounce("target", 1121)
local warn2 = mod:NewAnnounce("stack", 25646, { default = C.RoleFilter("tank") })
local warn3 = mod:NewAnnounce("spell", 25831)
local spec4 = mod:NewSpecial("stack", 25646)
local spec5 = mod:NewSpecial("taunt", 25646)
local timer6 = mod:NewTimer("target", 20, 25646, { default = C.RoleFilter("tank") })
local say7 = mod:NewSay(1121)

mod:On("SPELL_AURA_APPLIED", { 25646 }, function(self, args)
    timer6:Start()
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
    spec5:Show(args and args.destName)
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED", { 1121 }, function(self, args)
    if args:IsPlayer() then say7:Say() end
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 25646 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_SUMMON", { 518, 25832, 25831 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 25646 }, function(self, args)
    timer6:Start()
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
    spec5:Show(args and args.destName)
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 1121 }, function(self, args)
    if args:IsPlayer() then say7:Say() end
    warn1:Show((args and args.destName))
end)
end)

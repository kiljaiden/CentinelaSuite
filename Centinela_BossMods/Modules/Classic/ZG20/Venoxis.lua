-- Centinela 6: ZG20_Venoxis (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Venoxis.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Venoxis", "ZG20", function()
local mod = C:NewMod("ZG20_Venoxis")
mod:SetInstance("ZG20", "sacerdotes")

local warn1 = mod:NewAnnounce("target", 23865)
local warn2 = mod:NewAnnounce("spell", 23861)
local warn3 = mod:NewAnnounce("target", 23895)
local warn4 = mod:NewAnnounce("target", 23860)
local spec5 = mod:NewSpecial("interrupt", 23860)
local spec6 = mod:NewSpecial("dispel", 23895)
local timer7 = mod:NewTimer("active", 10, 23861)
local timer8 = mod:NewTimer("target", 15, 23895)
local timer9 = mod:NewTimer("target", 8, 23860)

mod:On("SPELL_CAST_SUCCESS", { 23861 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_START", { 23860 }, function(self, args)
    if args:IsSrcTypeHostile() then spec5:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 23895 }, function(self, args)
    spec6:Show(args and args.destName)
    warn3:Show((args and args.destName))
    timer8:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 23860 }, function(self, args)
    warn4:Show((args and args.destName))
    timer9:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 23865 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 23895 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 23860 }, function(self, args)
    timer9:Stop(args and args.destName)
end)
end)

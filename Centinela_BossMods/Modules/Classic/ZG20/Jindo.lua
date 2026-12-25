-- Centinela 6: ZG20_Jindo (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Jindo.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Jindo", "ZG20", function()
local mod = C:NewMod("ZG20_Jindo")
mod:SetInstance("ZG20", "altares")

local warn1 = mod:NewAnnounce("target", 24306)
local warn2 = mod:NewAnnounce("target", 17172)
local warn3 = mod:NewAnnounce("target", 24261)
local warn4 = mod:NewAnnounce("target", 24466)
local spec5 = mod:NewSpecial("switch", 24309, { default = C.RoleFilter("dps") })
local spec6 = mod:NewSpecial("switch", 24262, { default = C.RoleFilter("dps") })
local spec7 = mod:NewSpecial("you", 24306)
local timer8 = mod:NewTimer("target", 5, 17172)
local timer9 = mod:NewTimer("target", 20, 24306)

mod:On("SPELL_AURA_APPLIED", { 24306 }, function(self, args)
    timer9:Start(nil, args and args.destName)
    if args:IsPlayer() then spec7:Show() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 17172 }, function(self, args)
    timer8:Start(nil, args and args.destName)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 24261 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 17172 }, function(self, args)
    timer8:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 24466 }, function(self, args)
    if args:IsSrcTypeHostile() then warn4:Show((args and args.destName)) end
end)

mod:On("SPELL_SUMMON", { 24309 }, function(self, args)
    spec5:Show()
end)

mod:On("SPELL_SUMMON", { 24262 }, function(self, args)
    spec6:Show()
end)
end)

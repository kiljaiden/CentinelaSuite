-- Centinela 6: ZG20_Jeklik (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Jeklik.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Jeklik", "ZG20", function()
local mod = C:NewMod("ZG20_Jeklik")
mod:SetInstance("ZG20", "sacerdotes")

local warn1 = mod:NewAnnounce("spell", 23918)
local warn2 = mod:NewAnnounce("spell", 22884)
local warn3 = mod:NewAnnounce("target", 23952)
local spec4 = mod:NewSpecial("interrupt", 23954)
local timer5 = mod:NewTimer("active", 10, 23918)
local timer6 = mod:NewTimer("active", 4, 22884)
local timer7 = mod:NewTimer("target", 18, 23952)
local timer8 = mod:NewTimer("next", 20, 23954)

mod:On("SPELL_CAST_START", { 23954 }, function(self, args)
    if args:IsSrcTypeHostile() then timer8:Start() end
    if args:IsSrcTypeHostile() then spec4:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 23918 }, function(self, args)
    timer5:Start()
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 22884 }, function(self, args)
    if args:IsSrcTypeHostile() then timer6:Start() end
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 23952 }, function(self, args)
    timer7:Start(nil, args and args.destName)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 23952 }, function(self, args)
    timer7:Stop(args and args.destName)
end)
end)

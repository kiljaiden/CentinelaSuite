-- Centinela 6: ZG20_Marli (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Marli.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Marli", "ZG20", function()
local mod = C:NewMod("ZG20_Marli")
mod:SetInstance("ZG20", "sacerdotes")

local warn1 = mod:NewAnnounce("spell", 24083)
local warn2 = mod:NewAnnounce("target", 24300)
local warn3 = mod:NewAnnounce("target", 24111)
local warn4 = mod:NewAnnounce("target", 24109)
local spec5 = mod:NewSpecial("dispel", 24109)
local timer6 = mod:NewTimer("target", 7, 24300)
local timer7 = mod:NewTimer("target", 30, 24111)

mod:On("SPELL_AURA_APPLIED", { 24111 }, function(self, args)
    warn3:Show((args and args.destName))
    timer7:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 24300 }, function(self, args)
    warn2:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 24109 }, function(self, args)
    spec5:Show(args and args.destName)
    warn4:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 24111 }, function(self, args)
    timer7:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 24300 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 24083 }, function(self, args)
    warn1:Show()
end)
end)

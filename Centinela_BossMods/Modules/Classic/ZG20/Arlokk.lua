-- Centinela 6: ZG20_Arlokk (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Arlokk.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Arlokk", "ZG20", function()
local mod = C:NewMod("ZG20_Arlokk")
mod:SetInstance("ZG20", "sacerdotes")

local warn1 = mod:NewAnnounce("target", 24210)
local warn2 = mod:NewAnnounce("target", 24212)
local spec3 = mod:NewSpecial("you", 24210)
local timer4 = mod:NewTimer("target", 18, 24212)

mod:On("SPELL_AURA_APPLIED", { 24210 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 24212 }, function(self, args)
    warn2:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 24212 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

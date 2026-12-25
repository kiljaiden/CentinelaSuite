-- Centinela 6: AK_Taldaram (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AhnKahet/Taldaram.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AK_Taldaram", "AK", function()
local mod = C:NewMod("AK_Taldaram")
mod:SetInstance("AK", "reino")

local warn1 = mod:NewAnnounce("target", 55959)
local warn2 = mod:NewAnnounce("spell", 55931)
local timer3 = mod:NewTimer("target", 20, 55959)
local timer4 = mod:NewTimer("cd", 15, 55931)

mod:On("SPELL_CAST_START", { 55931 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 55959, 59513 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 55959, 59513 }, function(self, args)
    timer3:Stop()
end)
end)

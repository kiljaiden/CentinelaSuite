-- Centinela 6: SV_Thespia (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Steamvault/Thespia.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SV_Thespia", "SV", function()
local mod = C:NewMod("SV_Thespia")
mod:SetInstance("SV", "recorrido")

local warn1 = mod:NewAnnounce("spell", 25033)
local warn2 = mod:NewAnnounce("target", 31718)
local warn3 = mod:NewAnnounce("target", 31481)
local timer4 = mod:NewTimer("target", 6, 31718)
local timer5 = mod:NewTimer("target", 10, 31481)

mod:On("SPELL_CAST_SUCCESS", { 25033 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 31718 }, function(self, args)
    warn2:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 31481 }, function(self, args)
    warn3:Show((args and args.destName))
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 31718 }, function(self, args)
    timer4:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 31481 }, function(self, args)
    timer5:Stop(args and args.destName)
end)
end)

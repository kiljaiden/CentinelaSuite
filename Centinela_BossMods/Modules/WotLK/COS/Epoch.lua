-- Centinela 6: COS_Epoch (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/OldStratholme/ChronoLordEpoch.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("COS_Epoch", "COS", function()
local mod = C:NewMod("COS_Epoch")
mod:SetInstance("COS", "ayuntamiento")

local warn1 = mod:NewAnnounce("spell", 58848)
local warn2 = mod:NewAnnounce("target", 52772)
local timer3 = mod:NewTimer("target", 10, 52772)
local timer4 = mod:NewTimer("cd", 25, 58848)

mod:On("SPELL_CAST_SUCCESS", { 58848, 52766 }, function(self, args)
    warn1:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 52772 }, function(self, args)
    warn2:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 52772 }, function(self, args)
    timer3:Stop(args and args.destName)
end)
end)

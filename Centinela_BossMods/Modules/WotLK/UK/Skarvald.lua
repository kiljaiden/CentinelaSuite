-- Centinela 6: UK_Skarvald (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardeKeep/ConstructorAndController.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UK_Skarvald", "UK", function()
local mod = C:NewMod("UK_Skarvald")
mod:SetInstance("UK", "forjas")

local warn1 = mod:NewAnnounce("target", 43650)
local warn2 = mod:NewAnnounce("spell", 52611)
local timer3 = mod:NewTimer("target", 6, 43650)

mod:On("SPELL_AURA_APPLIED", { 43650 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 43650 }, function(self, args)
    timer3:Stop(args and args.destName)
end)

mod:On("SPELL_SUMMON", { 52611 }, function(self, args)
    if self:Throttle("warn2_Show", 2.5) then warn2:Show() end
end)
end)

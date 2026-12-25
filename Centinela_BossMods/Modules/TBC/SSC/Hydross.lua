-- Centinela 6: SSC_Hydross (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/Hydross.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_Hydross", "SSC", function()
local mod = C:NewMod("SSC_Hydross")
mod:SetInstance("SSC", "caverna")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 38235)
local warn2 = mod:NewAnnounce("target", 38246)
local timer3 = mod:NewTimer("target", 24, 38246)
local timer4 = mod:NewTimer("cd", 7, 38235)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(7 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 38235 }, function(self, args)
    warn1:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 38246 }, function(self, args)
    warn2:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 38246 }, function(self, args)
    timer3:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 37935 }, function(self, args)
    timer4:Stop()
end)

mod:On("SPELL_CAST_SUCCESS", { 38235 }, function(self, args)
    timer4:Start()
end)
end)

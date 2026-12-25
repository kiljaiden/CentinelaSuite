-- Centinela 6: FOS_Bronjahm (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- FoS: Bronjahm
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("FOS_Bronjahm", "FOS", function()
local mod = C:NewMod("FOS_Bronjahm")
mod:SetInstance("FOS", "forja")
local MAGICS_BANE  = { 68793, 69050 }
local CORRUPT_SOUL = 68839
local SOULSTORM    = 68872
local FEAR         = 68950

local warnBane      = mod:NewAnnounce("target", 68793, { default = false })
local warnCorrupt   = mod:NewAnnounce("target", CORRUPT_SOUL)
local warnSoulstorm = mod:NewAnnounce("spell", SOULSTORM)
local warnFear      = mod:NewAnnounce("cast", FEAR)
local specCorrupt   = mod:NewSpecial("run", CORRUPT_SOUL)
local specSoulstorm = mod:NewSpecial("spell", SOULSTORM, { default = false })
local timerCorrupt  = mod:NewTimer("target", 4, CORRUPT_SOUL)
local sayCorrupt    = mod:NewSay(CORRUPT_SOUL)

mod:On("SPELL_AURA_APPLIED", MAGICS_BANE, function(self, args) warnBane:Show(args.destName) end)
mod:On("SPELL_AURA_APPLIED", CORRUPT_SOUL, function(self, args)
    warnCorrupt:Show(args.destName)
    timerCorrupt:Start(nil, args.destName)
    if args:IsPlayer() then specCorrupt:Show(); sayCorrupt:Say() end
end)
mod:On("SPELL_CAST_START", SOULSTORM, function(self)
    warnSoulstorm:Show()
    specSoulstorm:Show()
end)
mod:On("SPELL_CAST_START", FEAR, function(self) warnFear:Show() end)
end)

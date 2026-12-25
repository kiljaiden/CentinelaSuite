-- Centinela 6: FOS_Devourer (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- FoS: Devourer of Souls
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("FOS_Devourer", "FOS", function()
local mod = C:NewMod("FOS_Devourer")
mod:SetInstance("FOS", "forja")
local MIRRORED   = 69051
local UNLEASHED  = 68939
local WAILING    = { 68899, 70324 }
local PHANTOM    = { 68982, 70322 }
local WELL       = { 68820, 70323 }

local warnMirrored   = mod:NewAnnounce("target", MIRRORED)
local warnUnleashed  = mod:NewAnnounce("cast", UNLEASHED)
local warnWailing    = mod:NewAnnounce("cast", 68899)
local specMirrored   = mod:NewSpecial("stop", MIRRORED, { text = function() return C.SpellName(MIRRORED) end })
local specUnleashed  = mod:NewSpecial("run", UNLEASHED)
local specWailing    = mod:NewSpecial("move", 68899)
local specPhantom    = mod:NewSpecial("interrupt", 68982, { default = false })
local specWell       = mod:NewSpecial("move", 68820)
local timerMirrored  = mod:NewTimer("target", 8, MIRRORED)
local timerUnleashed = mod:NewTimer("active", 5, UNLEASHED)
local timerWailing   = mod:NewTimer("active", 15, 68899)

mod:On("SPELL_AURA_APPLIED", MIRRORED, function(self, args)
    warnMirrored:Show(args.destName)
    timerMirrored:Start(nil, args.destName)
    if not args:IsPlayer() then specMirrored:Show() end
end)
mod:On("SPELL_CAST_START", UNLEASHED, function(self)
    warnUnleashed:Show(); specUnleashed:Show(); timerUnleashed:Start()
end)
mod:On("SPELL_CAST_START", WAILING, function(self)
    warnWailing:Show(); specWailing:Show(); timerWailing:Start()
end)
mod:On("SPELL_CAST_START", PHANTOM, function(self, args) specPhantom:Show(args.sourceName) end)
mod:On("SPELL_AURA_APPLIED", WELL, function(self, args)
    if args:IsPlayer() then specWell:Show() end
end)
end)

-- Centinela 6: RFK_DeathSpeakerJargba (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenKraul/DeathSpeakerJargba.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFK_DeathSpeakerJargba", "RFK", function()
local mod = C:NewMod("RFK_DeathSpeakerJargba")
mod:SetInstance("RFK", "tramo1")

local warn1 = mod:NewAnnounce("cast", 14515)
local warn2 = mod:NewAnnounce("target", 14515, { default = false })

mod:On("SPELL_CAST_START", { 14515 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 14515 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)

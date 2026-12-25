-- Centinela 6: ULDA_ObsidianSentinel (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/ObsidianSentinel.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_ObsidianSentinel", "ULDA", function()
local mod = C:NewMod("ULDA_ObsidianSentinel")
mod:SetInstance("ULDA", "tramo2")

local warn1 = mod:NewAnnounce("target", 9941)
local warn2 = mod:NewAnnounce("spell", 10072)

mod:On("SPELL_CAST_SUCCESS", { 10072 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 9941 }, function(self, args)
    if self:Throttle("warn1_Show", 3) then warn1:Show((args and args.destName)) end
end)
end)

-- Centinela 6: RFC_Jergosh (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RagefireChasm/Jergosh.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFC_Jergosh", "RFC", function()
local mod = C:NewMod("RFC_Jergosh")
mod:SetInstance("RFC", "tramo1")

local warn1 = mod:NewAnnounce("target", 18267)
local warn2 = mod:NewAnnounce("target", 20800)

mod:On("SPELL_AURA_APPLIED", { 18267 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 20800 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)

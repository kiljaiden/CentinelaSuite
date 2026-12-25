-- Centinela 6: RFC_Bazzalan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RagefireChasm/Bazzalan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFC_Bazzalan", "RFC", function()
local mod = C:NewMod("RFC_Bazzalan")
mod:SetInstance("RFC", "tramo2")

local warn1 = mod:NewAnnounce("target", 744)

mod:On("SPELL_AURA_APPLIED", { 744 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

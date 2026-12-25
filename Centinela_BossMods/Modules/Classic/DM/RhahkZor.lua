-- Centinela 6: DM_RhahkZor (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/RhahkZor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_RhahkZor", "DM", function()
local mod = C:NewMod("DM_RhahkZor")
mod:SetInstance("DM", "tramo1")

local warn1 = mod:NewAnnounce("target", 6304)

mod:On("SPELL_AURA_APPLIED", { 6304 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

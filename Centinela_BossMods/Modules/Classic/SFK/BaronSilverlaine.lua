-- Centinela 6: SFK_BaronSilverlaine (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Shadowfangkeep/BaronSilverlaine.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SFK_BaronSilverlaine", "SFK", function()
local mod = C:NewMod("SFK_BaronSilverlaine")
mod:SetInstance("SFK", "tramo1")

local warn1 = mod:NewAnnounce("target", 7068)

mod:On("SPELL_AURA_APPLIED", { 7068 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

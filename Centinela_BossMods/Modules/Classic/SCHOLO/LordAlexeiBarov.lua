-- Centinela 6: SCHOLO_LordAlexeiBarov (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Scholomance/LordAlexeiBarov.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SCHOLO_LordAlexeiBarov", "SCHOLO", function()
local mod = C:NewMod("SCHOLO_LordAlexeiBarov")
mod:SetInstance("SCHOLO", "tramo2")

local warn1 = mod:NewAnnounce("target", 17820)

mod:On("SPELL_AURA_APPLIED", { 17820 }, function(self, args)
    warn1:CombinedShow(0.5, args and args.destName)
end)
end)

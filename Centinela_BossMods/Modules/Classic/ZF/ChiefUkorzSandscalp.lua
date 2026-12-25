-- Centinela 6: ZF_ChiefUkorzSandscalp (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/ChiefUkorzSandscalp.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_ChiefUkorzSandscalp", "ZF", function()
local mod = C:NewMod("ZF_ChiefUkorzSandscalp")
mod:SetInstance("ZF", "tramo2")

local warn1 = mod:NewAnnounce("target", 8269)

mod:On("SPELL_AURA_APPLIED", { 8269 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

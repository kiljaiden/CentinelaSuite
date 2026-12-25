-- Centinela 6: DM_CaptainGreenskin (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/CaptainGreenskin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_CaptainGreenskin", "DM", function()
local mod = C:NewMod("DM_CaptainGreenskin")
mod:SetInstance("DM", "tramo2")

local warn1 = mod:NewAnnounce("target", 5208)

mod:On("SPELL_AURA_APPLIED", { 5208 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

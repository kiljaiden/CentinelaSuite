-- Centinela 6: DM_Gilnid (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/Gilnid.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_Gilnid", "DM", function()
local mod = C:NewMod("DM_Gilnid")
mod:SetInstance("DM", "tramo1")

local warn1 = mod:NewAnnounce("target", 5213)

mod:On("SPELL_AURA_APPLIED", { 5213 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

-- Centinela 6: STRAT_Narubenkan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/Narubenkan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_Narubenkan", "STRAT", function()
local mod = C:NewMod("STRAT_Narubenkan")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("spell", 17235)
local warn2 = mod:NewAnnounce("target", 6016, { default = C.RoleFilter("tank", "healer") })

mod:On("SPELL_CAST_START", { 17235 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 6016 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)

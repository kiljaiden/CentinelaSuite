-- Centinela 6: UP_Gortok (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardePinnacle/GortokPalehoof.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UP_Gortok", "UP", function()
local mod = C:NewMod("UP_Gortok")
mod:SetInstance("UP", "svala")

local warn1 = mod:NewAnnounce("target", 48261, { default = C.RoleFilter("healer") })
local timer2 = mod:NewTimer("target", 9, 48261, { default = C.RoleFilter("healer") })

mod:On("SPELL_AURA_APPLIED", { 48261, 59268 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)
end)

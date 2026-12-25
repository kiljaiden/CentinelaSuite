-- Centinela 6: RFC_Taragaman (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RagefireChasm/Taragaman.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFC_Taragaman", "RFC", function()
local mod = C:NewMod("RFC_Taragaman")
mod:SetInstance("RFC", "tramo2")

local warn1 = mod:NewAnnounce("spell", 18072, { default = C.RoleFilter("tank") })
local warn2 = mod:NewAnnounce("spell", 11970)

mod:On("SPELL_CAST_SUCCESS", { 18072 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 11970 }, function(self, args)
    warn2:Show()
end)
end)

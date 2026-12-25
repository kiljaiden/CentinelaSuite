-- Centinela 6: GD_Sladran (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/Gundrak/Sladran.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GD_Sladran", "GD", function()
local mod = C:NewMod("GD_Sladran")
mod:SetInstance("GD", "santuarios")

local warn1 = mod:NewAnnounce("spell", 55081)
local timer2 = mod:NewTimer("cd", 24, 55081)

mod:On("SPELL_CAST_START", { 55081, 59842 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

-- Centinela 6: SCHOLO_DarkmasterGandling (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Scholomance/DarkmasterGandling.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SCHOLO_DarkmasterGandling", "SCHOLO", function()
local mod = C:NewMod("SCHOLO_DarkmasterGandling")
mod:SetInstance("SCHOLO", "tramo2")

local warn1 = mod:NewAnnounce("spell", 17950)

mod:On("SPELL_CAST_SUCCESS", { 17950 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: NEX_Anomalus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheNexus/Anomalus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NEX_Anomalus", "NEX", function()
local mod = C:NewMod("NEX_Anomalus")
mod:SetInstance("NEX", "salas")

local warn1 = mod:NewAnnounce("spell", 47743)

mod:On("SPELL_SUMMON", { 47743 }, function(self, args)
    warn1:Show()
end)
end)

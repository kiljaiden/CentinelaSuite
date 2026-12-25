-- Centinela 6: BRD_EmperorDagranThaurissan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/BlackrockDepths/EmperorDagranThaurissan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BRD_EmperorDagranThaurissan", "BRD", function()
local mod = C:NewMod("BRD_EmperorDagranThaurissan")
mod:SetInstance("BRD", "forjaz")

local spec1 = mod:NewSpecial("interrupt", 86620)

mod:On("SPELL_CAST_START", { 86620 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)

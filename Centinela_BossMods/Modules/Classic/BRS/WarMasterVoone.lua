-- Centinela 6: BRS_WarMasterVoone (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/LowerBlackrockSpire/WarMasterVoone.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BRS_WarMasterVoone", "BRS", function()
local mod = C:NewMod("BRS_WarMasterVoone")
mod:SetInstance("BRS", "inferior")

local spec1 = mod:NewSpecial("interrupt", 86620)

mod:On("SPELL_CAST_START", { 86620 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)

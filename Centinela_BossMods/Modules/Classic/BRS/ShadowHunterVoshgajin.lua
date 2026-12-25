-- Centinela 6: BRS_ShadowHunterVoshgajin (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/LowerBlackrockSpire/ShadowHunterVoshgajin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BRS_ShadowHunterVoshgajin", "BRS", function()
local mod = C:NewMod("BRS_ShadowHunterVoshgajin")
mod:SetInstance("BRS", "inferior")

local spec1 = mod:NewSpecial("interrupt", 86620)

mod:On("SPELL_CAST_START", { 86620 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)

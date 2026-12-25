-- Centinela 6: DIRE_Lethtendris (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/DireMaul/Lethtendris.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DIRE_Lethtendris", "DIRE", function()
local mod = C:NewMod("DIRE_Lethtendris")
mod:SetInstance("DIRE", "este")

local spec1 = mod:NewSpecial("interrupt", 86620)

mod:On("SPELL_CAST_START", { 86620 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)

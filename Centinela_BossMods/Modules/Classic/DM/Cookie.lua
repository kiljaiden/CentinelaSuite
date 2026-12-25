-- Centinela 6: DM_Cookie (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Deadmines/Cookie.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("DM_Cookie", "DM", function()
local mod = C:NewMod("DM_Cookie")
mod:SetInstance("DM", "tramo2")

local spec1 = mod:NewSpecial("interrupt", 5174)

mod:On("SPELL_CAST_START", { 5174 }, function(self, args)
    spec1:Show(args and args.sourceName)
end)
end)

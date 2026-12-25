-- Centinela 6: GD_Moorabi (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/Gundrak/Moorabi.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GD_Moorabi", "GD", function()
local mod = C:NewMod("GD_Moorabi")
mod:SetInstance("GD", "santuarios")

local spec1 = mod:NewSpecial("interrupt", 55098)
local timer2 = mod:NewTimer("cd", 10, 55098)

mod:On("SPELL_CAST_START", { 55098 }, function(self, args)
    spec1:Show(args and args.sourceName)
    timer2:Start(5)
end)
end)

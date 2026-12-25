-- Centinela 6: ULDA_Revelosh (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/Revelosh.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_Revelosh", "ULDA", function()
local mod = C:NewMod("ULDA_Revelosh")
mod:SetInstance("ULDA", "tramo1")

local spec1 = mod:NewSpecial("interrupt", 16006)
local spec2 = mod:NewSpecial("interrupt", 15801, { default = false })

mod:On("SPELL_CAST_START", { 16006 }, function(self, args)
    if args:IsSrcTypeHostile() then spec1:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 15801 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)
end)

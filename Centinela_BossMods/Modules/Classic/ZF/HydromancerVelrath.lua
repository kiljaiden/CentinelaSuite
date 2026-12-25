-- Centinela 6: ZF_HydromancerVelrath (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/HydromancerVelrath.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_HydromancerVelrath", "ZF", function()
local mod = C:NewMod("ZF_HydromancerVelrath")
mod:SetInstance("ZF", "tramo1")

local spec1 = mod:NewSpecial("interrupt", 12491)

mod:On("SPELL_CAST_START", { 12491 }, function(self, args)
    if args:IsSrcTypeHostile() then spec1:Show(args and args.sourceName) end
end)
end)

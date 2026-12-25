-- Centinela 6: ZF_Gahzrilla (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/Gahzrilla.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_Gahzrilla", "ZF", function()
local mod = C:NewMod("ZF_Gahzrilla")
mod:SetInstance("ZF", "tramo1")

local warn1 = mod:NewAnnounce("target", 11836)
local warn2 = mod:NewAnnounce("spell", 11902)

mod:On("SPELL_AURA_APPLIED", { 11836 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 11902 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)
end)

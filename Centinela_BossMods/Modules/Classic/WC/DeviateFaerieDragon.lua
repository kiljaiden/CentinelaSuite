-- Centinela 6: WC_DeviateFaerieDragon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/WailingCaverns/DeviateFaerieDragon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("WC_DeviateFaerieDragon", "WC", function()
local mod = C:NewMod("WC_DeviateFaerieDragon")
mod:SetInstance("WC", "tramo2")

local warn1 = mod:NewAnnounce("target", 8040)
local spec2 = mod:NewSpecial("interrupt", 8040)

mod:On("SPELL_CAST_START", { 8040 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 8040 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

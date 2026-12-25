-- Centinela 6: WC_MutanustheDevourer (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/WailingCaverns/MutanustheDevourer.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("WC_MutanustheDevourer", "WC", function()
local mod = C:NewMod("WC_MutanustheDevourer")
mod:SetInstance("WC", "tramo2")

local warn1 = mod:NewAnnounce("target", 7399)
local spec2 = mod:NewSpecial("interrupt", 7967)

mod:On("SPELL_CAST_START", { 7967 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_AURA_APPLIED", { 7399 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

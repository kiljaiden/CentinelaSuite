-- Centinela 6: WC_LordCobrahn (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/WailingCaverns/LordCobrahn.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("WC_LordCobrahn", "WC", function()
local mod = C:NewMod("WC_LordCobrahn")
mod:SetInstance("WC", "tramo1")

local warn1 = mod:NewAnnounce("target", 8040)
local warn2 = mod:NewAnnounce("cast", 23381)
local warn3 = mod:NewAnnounce("target", 17330)
local spec4 = mod:NewSpecial("interrupt", 8040)

mod:On("SPELL_CAST_START", { 8040 }, function(self, args)
    if args:IsSrcTypeHostile() then spec4:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 23381 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 8040 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 17330 }, function(self, args)
    warn3:Show((args and args.destName))
end)
end)

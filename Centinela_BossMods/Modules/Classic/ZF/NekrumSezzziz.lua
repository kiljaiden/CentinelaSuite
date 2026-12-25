-- Centinela 6: ZF_NekrumSezzziz (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/Nekrum_Sezzziz.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_NekrumSezzziz", "ZF", function()
local mod = C:NewMod("ZF_NekrumSezzziz")
mod:SetInstance("ZF", "tramo2")

local warn1 = mod:NewAnnounce("target", 8600)
local spec2 = mod:NewSpecial("interrupt", 8362)
local spec3 = mod:NewSpecial("interrupt", 12039)

mod:On("SPELL_CAST_START", { 8362 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 12039 }, function(self, args)
    if args:IsSrcTypeHostile() then spec3:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 8600 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

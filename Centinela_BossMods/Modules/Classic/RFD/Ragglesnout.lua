-- Centinela 6: RFD_Ragglesnout (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/Ragglesnout.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_Ragglesnout", "RFD", function()
local mod = C:NewMod("RFD_Ragglesnout")
mod:SetInstance("RFD", "tramo2")

local warn1 = mod:NewAnnounce("target", 7645)
local spec2 = mod:NewSpecial("interrupt", 12039)

mod:On("SPELL_CAST_START", { 12039 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 7645 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

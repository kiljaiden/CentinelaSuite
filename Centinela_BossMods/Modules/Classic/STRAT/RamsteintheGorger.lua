-- Centinela 6: STRAT_RamsteintheGorger (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/RamsteintheGorger.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_RamsteintheGorger", "STRAT", function()
local mod = C:NewMod("STRAT_RamsteintheGorger")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("spell", 17307)
local warn2 = mod:NewAnnounce("spell", 5568)

mod:On("SPELL_CAST_SUCCESS", { 17307 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 5568 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)
end)

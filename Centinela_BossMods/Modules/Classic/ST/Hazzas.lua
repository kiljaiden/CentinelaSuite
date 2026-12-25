-- Centinela 6: ST_Hazzas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/SunkenTemple/Hazzas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ST_Hazzas", "ST", function()
local mod = C:NewMod("ST_Hazzas")
mod:SetInstance("ST", "tramo2")

local warn1 = mod:NewAnnounce("spell", 12882)
local warn2 = mod:NewAnnounce("spell", 12884)

mod:On("SPELL_CAST_SUCCESS", { 12882 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 12884 }, function(self, args)
    warn2:Show()
end)
end)

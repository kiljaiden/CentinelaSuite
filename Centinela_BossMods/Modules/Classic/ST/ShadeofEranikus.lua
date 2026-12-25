-- Centinela 6: ST_ShadeofEranikus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/SunkenTemple/ShadeofEranikus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ST_ShadeofEranikus", "ST", function()
local mod = C:NewMod("ST_ShadeofEranikus")
mod:SetInstance("ST", "tramo2")

local warn1 = mod:NewAnnounce("target", 12890)
local warn2 = mod:NewAnnounce("spell", 12533)
local warn3 = mod:NewAnnounce("spell", 24375)

mod:On("SPELL_CAST_SUCCESS", { 12533 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 24375 }, function(self, args)
    if args:IsSrcTypeHostile() then warn3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 12890 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

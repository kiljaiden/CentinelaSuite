-- Centinela 6: ULDA_Archaedas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/Archaedas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_Archaedas", "ULDA", function()
local mod = C:NewMod("ULDA_Archaedas")
mod:SetInstance("ULDA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 10252)
local warn2 = mod:NewAnnounce("spell", 10258)
local warn3 = mod:NewAnnounce("spell", 6524)

mod:On("SPELL_CAST_START", { 10252 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 10258 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 6524 }, function(self, args)
    warn3:Show()
end)
end)

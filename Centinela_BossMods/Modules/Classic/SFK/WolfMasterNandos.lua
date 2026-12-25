-- Centinela 6: SFK_WolfMasterNandos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Shadowfangkeep/WolfMasterNandos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SFK_WolfMasterNandos", "SFK", function()
local mod = C:NewMod("SFK_WolfMasterNandos")
mod:SetInstance("SFK", "tramo2")

local warn1 = mod:NewAnnounce("spell", 7487)
local warn2 = mod:NewAnnounce("spell", 7489)
local warn3 = mod:NewAnnounce("spell", 7488)

mod:On("SPELL_CAST_START", { 7487 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 7489 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_START", { 7488 }, function(self, args)
    warn3:Show()
end)
end)

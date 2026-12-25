-- Centinela 6: KARA_Attumen (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Attumen.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Attumen", "KARA", function()
local mod = C:NewMod("KARA_Attumen")
mod:SetInstance("KARA", "establos")

local warn1 = mod:NewAnnounce("spell", 29711)
local warn2 = mod:NewAnnounce("spell", 29833)
local warn3 = mod:NewAnnounce("phase", nil, { key = "phase2_3", text = "2" })
local timer4 = mod:NewTimer("cd", 27, 43127)

mod:On("SPELL_CAST_SUCCESS", { 29711 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 29833 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_SUMMON", { 29799 }, function(self, args)
    warn3:Show("2")
    timer4:Start(20.2)
end)
end)

-- Centinela 6: UP_Ymiron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardePinnacle/Ymiron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UP_Ymiron", "UP", function()
local mod = C:NewMod("UP_Ymiron")
mod:SetInstance("UP", "ymiron")

local warn1 = mod:NewAnnounce("spell", 48294)
local warn2 = mod:NewAnnounce("spell", 51750)
local timer3 = mod:NewTimer("active", 5, 48294)
local timer4 = mod:NewTimer("active", 8, 51750)

mod:On("SPELL_CAST_SUCCESS", { 51750 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 48294, 59301 }, function(self, args)
    warn1:Show()
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 48294, 59301 }, function(self, args)
    timer3:Stop()
end)
end)

-- Centinela 6: MECH_Capacitus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Mechanar/Capacitus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MECH_Capacitus", "MECH", function()
local mod = C:NewMod("MECH_Capacitus")
mod:SetInstance("MECH", "mechanar")
mod:SetBerserk(180)

local warn1 = mod:NewAnnounce("cast", 39096)
local warn2 = mod:NewAnnounce("spell", 35158)
local warn3 = mod:NewAnnounce("spell", 35159)
local timer4 = mod:NewTimer("active", 10, 35158)
local timer5 = mod:NewTimer("active", 10, 35159)

mod:On("SPELL_CAST_START", { 39096 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 35158 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 35159 }, function(self, args)
    warn3:Show()
    timer5:Start()
end)
end)

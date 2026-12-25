-- Centinela 6: HYJAL_RageWinterchill (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Hyjal/RageWinterchill.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HYJAL_RageWinterchill", "HYJAL", function()
local mod = C:NewMod("HYJAL_RageWinterchill")
mod:SetInstance("HYJAL", "alianza")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("spell", 31249)
local warn2 = mod:NewAnnounce("spell", 31258)
local spec3 = mod:NewSpecial("you", 31249)
local spec4 = mod:NewSpecial("move", 31258)
local timer5 = mod:NewTimer("active", 16, 31258)
local timer6 = mod:NewTimer("cd", 46, 31258)

mod:On("SPELL_AURA_APPLIED", { 31249 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if not args:IsPlayer() then warn1:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 31258 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2.5) then spec4:Show() end
end)

mod:On("SPELL_CAST_START", { 31258 }, function(self, args)
    warn2:Show()
    timer5:Start()
    timer6:Start()
end)
end)

-- Centinela 6: ZG20_EdgeOfMadness (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/EdgeOfMadness.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_EdgeOfMadness", "ZG20", function()
local mod = C:NewMod("ZG20_EdgeOfMadness")
mod:SetInstance("ZG20", "altares")

local warn1 = mod:NewAnnounce("spell", 24728)
local warn2 = mod:NewAnnounce("spell", 24664)
local warn3 = mod:NewAnnounce("spell", 24684)
local warn4 = mod:NewAnnounce("spell", 8269)
local warn5 = mod:NewAnnounce("spell", 24699)
local warn6 = mod:NewAnnounce("spell", 24683)
local timer7 = mod:NewTimer("active", 6, 24664)
local timer8 = mod:NewTimer("active", 15, 24683)

mod:On("SPELL_CAST_SUCCESS", { 24684 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 24699 }, function(self, args)
    if args:IsSrcTypeHostile() then warn5:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 24683 }, function(self, args)
    warn6:Show()
    timer8:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24684 }, function(self, args)
    if self:Throttle("warn2_Show", 3) then warn2:Show() end
    if self:Throttle("timer7_Start", 3) then timer7:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 24699 }, function(self, args)
    warn4:Show()
end)

mod:On("SPELL_SUMMON", { 24728 }, function(self, args)
    warn1:Show()
end)
end)

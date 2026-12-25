-- Centinela 6: KARA_Nightbane (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Nightbane.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Nightbane", "KARA", function()
local mod = C:NewMod("KARA_Nightbane")
mod:SetInstance("KARA", "cumbre")

local warn1 = mod:NewAnnounce("spell", 36922)
local warn2 = mod:NewAnnounce("target", 30130, { default = false })
local warn3 = mod:NewAnnounce("spell", 37098)
local spec4 = mod:NewSpecial("move", 30129)
local spec5 = mod:NewSpecial("spell", 30128, { default = C.RoleFilter("healer") })
local timer6 = mod:NewTimer("cd", 31.5, 36922)
local timer7 = mod:NewTimer("active", 11, 37098)

mod:On("SPELL_CAST_START", { 36922 }, function(self, args)
    warn1:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 37098 }, function(self, args)
    warn3:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 30128 }, function(self, args)
    spec5:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 30129 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2.5) then spec4:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 30130 }, function(self, args)
    warn2:Show((args and args.destName))
end)
end)

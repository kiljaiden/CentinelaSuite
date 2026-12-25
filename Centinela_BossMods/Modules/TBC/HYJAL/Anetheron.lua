-- Centinela 6: HYJAL_Anetheron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Hyjal/Anetheron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HYJAL_Anetheron", "HYJAL", function()
local mod = C:NewMod("HYJAL_Anetheron")
mod:SetInstance("HYJAL", "alianza")

local warn1 = mod:NewAnnounce("spell", 31306)
local timer2 = mod:NewTimer("active", 20, 31306)
local timer3 = mod:NewTimer("active", 10, 31298)
local timer4 = mod:NewTimer("cd", 19, 31298)
local timer5 = mod:NewTimer("cd", 51, 31299)

mod:On("SPELL_AURA_APPLIED", { 31306 }, function(self, args)
    if args:IsPlayer() then timer2:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 31298 }, function(self, args)
    if args:IsPlayer() then timer3:Start() end
end)

mod:On("SPELL_AURA_REMOVED", { 31306 }, function(self, args)
    if args:IsPlayer() then timer2:Stop() end
end)

mod:On("SPELL_AURA_REMOVED", { 31298 }, function(self, args)
    if args:IsPlayer() then timer3:Stop() end
end)

mod:On("SPELL_CAST_START", { 31299 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 31306 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 31298 }, function(self, args)
    timer4:Start()
end)

mod:On("SPELL_AURA_REFRESH", { 31306 }, function(self, args)
    if args:IsPlayer() then timer2:Start() end
end)

mod:On("SPELL_AURA_REFRESH", { 31298 }, function(self, args)
    if args:IsPlayer() then timer3:Start() end
end)
end)

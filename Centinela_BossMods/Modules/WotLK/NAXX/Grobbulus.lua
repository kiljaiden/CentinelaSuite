-- Centinela 6: NAXX_Grobbulus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ConstructQuarter/Grobbulus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Grobbulus", "NAXX", function()
local mod = C:NewMod("NAXX_Grobbulus")
mod:SetInstance("NAXX", "ensamblaje")
mod:SetBerserk(720)

local warn1 = mod:NewAnnounce("target", 28169)
local warn2 = mod:NewAnnounce("spell", 28240)
local warn3 = mod:NewAnnounce("spell", 54364)
local warn4 = mod:NewAnnounce("soon", 54364)
local spec5 = mod:NewSpecial("you", 28169)
local timer6 = mod:NewTimer("target", 10, 28169)
local timer7 = mod:NewTimer("next", 15, 28240)
local timer8 = mod:NewTimer("cd", 32, 54364)

function mod:OnCombatStart(delay)
    local args = nil
    warn4:Schedule(27)
    timer8:Start(31)
end

mod:On("SPELL_AURA_APPLIED", { 28169 }, function(self, args)
    warn1:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_REMOVED", { 28169 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 28240 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 28157, 54364 }, function(self, args)
    warn3:Show()
    warn4:Schedule(20.5)
    timer8:Start(25.5)
end)
end)

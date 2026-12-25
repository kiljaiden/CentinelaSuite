-- Centinela 6: SWP_Kalecgos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/Kalecgos.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_Kalecgos", "SWP", function()
local mod = C:NewMod("SWP_Kalecgos")
mod:SetInstance("SWP", "patio")

local warn1 = mod:NewAnnounce("spell", 45018, { default = false })
local warn2 = mod:NewAnnounce("spell", 44799, { default = false })
local warn3 = mod:NewAnnounce("target", 45029)
local spec4 = mod:NewSpecial("stack", 45018)
local timer5 = mod:NewTimer("cd", 20, 46021)
local timer6 = mod:NewTimer("cd", 10, 44799, { default = false })
local timer7 = mod:NewTimer("next", 8, 45018)
local timer8 = mod:NewTimer("active", 60, 46021)
local timer9 = mod:NewTimer("active", 60, 44867)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(15)
end

mod:On("SPELL_AURA_APPLIED", { 45029 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 46021 }, function(self, args)
    if args:IsPlayer() then timer8:Start() end
    if self:Throttle("timer5_Start", 20) then timer5:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 45018 }, function(self, args)
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
end)

mod:On("SPELL_CAST_START", { 44799 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 45018 }, function(self, args)
    if self:Throttle("warn1_Show", 7) then warn1:Show() end
    if self:Throttle("timer7_Start", 7) then timer7:Start() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45029 }, function(self, args)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 46021 }, function(self, args)
    if args:IsPlayer() then timer8:Start() end
    if self:Throttle("timer5_Start", 20) then timer5:Start() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 45018 }, function(self, args)
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
end)
end)

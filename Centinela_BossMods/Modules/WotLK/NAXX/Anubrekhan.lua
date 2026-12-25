-- Centinela 6: NAXX_Anubrekhan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ArachnidQuarter/Anub'Rekhan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Anubrekhan", "NAXX", function()
local mod = C:NewMod("NAXX_Anubrekhan")
mod:SetInstance("NAXX", "aracnido")

local warn1 = mod:NewAnnounce("soon", 28785)
local warn2 = mod:NewAnnounce("ended", 28785)
local warn3 = mod:NewAnnounce("target", 28783, { default = false })
local spec4 = mod:NewSpecial("spell", 28785)
local say5 = mod:NewSay(28783)
local timer6 = mod:NewTimer("cd", 80, 28785)
local timer7 = mod:NewTimer("active", 23, 28785)
local timer8 = mod:NewTimer("cd", 13, 56090)

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsDiff("n25")) then timer6:Start(100 - delay) end
    if (self:IsDiff("n25")) then warn1:Schedule(90 - delay) end
    if not (self:IsDiff("n25")) then timer6:Start(91 - delay) end
    if not (self:IsDiff("n25")) then warn1:Schedule(76 - delay) end
    timer8:Start(12.7 - delay)
end

mod:On("SPELL_CAST_START", { 28785, 54021 }, function(self, args)
    spec4:Show()
    timer6:Stop()
    if (self:IsDiff("n25")) then timer7:Start(23) end
    if not (self:IsDiff("n25")) then timer7:Start(19) end
end)

mod:On("SPELL_CAST_SUCCESS", { 28783, 56090 }, function(self, args)
    timer8:Start()
    warn3:Show((args and args.destName))
    if args:IsPlayer() then say5:Say() end
end)

mod:On("SPELL_AURA_REMOVED", { 28785, 54021 }, function(self, args)
    warn2:Show()
    timer6:Start()
    warn1:Schedule(62)
end)
end)

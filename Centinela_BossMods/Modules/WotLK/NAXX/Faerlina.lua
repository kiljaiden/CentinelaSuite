-- Centinela 6: NAXX_Faerlina (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ArachnidQuarter/Faerlina.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Faerlina", "NAXX", function()
local mod = C:NewMod("NAXX_Faerlina")
mod:SetInstance("NAXX", "aracnido")
mod:SetLocale({
    enUS = { WarningEmbraceExpire = "Widow's Embrace ends in 5 seconds" },
    esES = { WarningEmbraceExpire = "Abrazo de la viuda expirando en 5 s" },
})

local warn1 = mod:NewAnnounce("spell", 28732)
local warn2 = mod:NewAnnounce("custom", 28732, { key = "custom_WarningEmbraceExpire", text = function(m) return m.L.WarningEmbraceExpire end })
local warn3 = mod:NewAnnounce("ended", 28732)
local warn4 = mod:NewAnnounce("soon", 28131)
local warn5 = mod:NewAnnounce("spell", 28131)
local spec6 = mod:NewSpecial("spell", 28131)
local spec7 = mod:NewSpecial("move", 28794)
local timer8 = mod:NewTimer("active", 30, 28732)
local timer9 = mod:NewTimer("cd", 60, 28131)
local timer10 = mod:NewTimer("cd", 8.2, 54098)

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(60 - delay)
    warn4:Schedule(55 - delay)
    timer10:Start(12.6 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 28798, 54100 }, function(self, args)
    spec6:Show()
    warn5:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 28732, 54097 }, function(self, args)
    if self:Throttle("warn2_Cancel", 5) then warn2:Cancel() end
    if self:Throttle("warn3_Cancel", 5) then warn3:Cancel() end
    if self:Throttle("warn4_Cancel", 5) then warn4:Cancel() end
    if self:Throttle("timer9_Stop", 5) then timer9:Stop() end
    if self:Throttle("timer9_Start", 5) then timer9:Start() end
    if self:Throttle("warn4_Schedule", 5) then warn4:Schedule(45) end
    if self:Throttle("timer8_Start", 5) then timer8:Start() end
    if self:Throttle("warn1_Show", 5) then warn1:Show() end
    if self:Throttle("warn2_Schedule", 5) then warn2:Schedule(25) end
    if self:Throttle("warn3_Schedule", 5) then warn3:Schedule(30) end
end)

mod:On("SPELL_AURA_APPLIED", { 28794, 54099 }, function(self, args)
    if args:IsPlayer() then spec7:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 28796, 54098 }, function(self, args)
    timer10:Start(10)
end)
end)

-- Centinela 6: NAXX_Razuvious (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/MilitaryQuarter/Razuvious.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Razuvious", "NAXX", function()
local mod = C:NewMod("NAXX_Razuvious")
mod:SetInstance("NAXX", "militar")
mod:SetLocale({
    enUS = { WarningShieldWallSoon = "Shield Wall ends in 5 seconds" },
    esES = { WarningShieldWallSoon = "Barrera de huesos termina en 5 s" },
})

local warn1 = mod:NewAnnounce("spell", 29107)
local warn2 = mod:NewAnnounce("soon", 29107)
local warn3 = mod:NewAnnounce("custom", 29061, { key = "custom_WarningShieldWallSoon", text = function(m) return m.L.WarningShieldWallSoon end })
local timer4 = mod:NewTimer("cd", 14.92, 29107)
local timer5 = mod:NewTimer("cd", 20, 29060)
local timer6 = mod:NewTimer("active", 20, 29061)
local timer7 = mod:NewTimer("active", 60, 605)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(14.92 - delay)
    warn2:Schedule(11 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 55543, 29107 }, function(self, args)
    timer4:Start()
    warn1:Show()
    warn2:Schedule(11)
end)

mod:On("SPELL_CAST_SUCCESS", { 29060 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 29061 }, function(self, args)
    timer6:Start()
    warn3:Schedule(25)
end)

mod:On("SPELL_AURA_APPLIED", { 605 }, function(self, args)
    timer7:Start()
end)
end)

-- Centinela 6: SSC_Tidewalker (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/Tidewalker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_Tidewalker", "SSC", function()
local mod = C:NewMod("SSC_Tidewalker")
mod:SetInstance("SSC", "caverna")
mod:SetYells({
    enUS = { Grave = "sends his enemies to their watery graves!", Murlocs = "The violent earthquake has alerted nearby Murlocs!" },
    esES = { Grave = "manda a sus enemigos a sus sepulturas de agua!", Murlocs = "¡El violento terremoto ha alertado a los múrlocs cercanos!" },
})
mod:SetLocale({
    enUS = { SpecWarnMurlocs = "Murlocs Coming!", TimerMurlocs = "Murlocs" },
    esES = { SpecWarnMurlocs = "Múrlocs", TimerMurlocs = "Siguientes múrlocs" },
})

local warn1 = mod:NewAnnounce("spell", 37730)
local warn2 = mod:NewAnnounce("spell", 37854)
local spec3 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnMurlocs", text = function(m) return m.L.SpecWarnMurlocs end })
local timer4 = mod:NewTimer("cd", 30, 38049)
local timer5 = mod:NewTimer("custom", 45, 39088, { key = "custom_TimerMurlocs", text = function(m) return m.L.TimerMurlocs end })
local timer6 = mod:NewTimer("active", 35, 37854)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(20 - delay)
    timer5:Start(45 - delay)
end

mod:On("SPELL_CAST_START", { 37730 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_SUMMON", { 37854 }, function(self, args)
    if self:Throttle("warn2_Show", 30) then warn2:Show() end
    if self:Throttle("timer6_Start", 30) then timer6:Start() end
end)

mod:OnEmote("Grave", function(self)
    local args = nil
    timer4:Start()
end)

mod:OnEmote("Murlocs", function(self)
    local args = nil
    spec3:Show()
    timer5:Start()
end)
end)

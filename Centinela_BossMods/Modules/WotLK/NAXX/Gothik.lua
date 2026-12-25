-- Centinela 6: NAXX_Gothik (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/MilitaryQuarter/Gothik.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Gothik", "NAXX", function()
local mod = C:NewMod("NAXX_Gothik")
mod:SetInstance("NAXX", "militar")
mod:SetYells({
    enUS = { GothikDoorEmote = "The central gate opens!" },
    esES = { GothikDoorEmote = "¡La puerta central se abre!" },
})
mod:SetLocale({
    enUS = { TimerPhase2 = "Phase 2", TimerWave = "Wave" },
    esES = { TimerPhase2 = "Fase 2", TimerWave = "Oleada" },
})

local warn1 = mod:NewAnnounce("spell", 3366)
local timer2 = mod:NewTimer("custom", 277, 27082, { key = "custom_TimerPhase2", text = function(m) return m.L.TimerPhase2 end })
local timer3 = mod:NewTimer("custom", 20, 5502, { key = "custom_TimerWave", text = function(m) return m.L.TimerWave end })

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start()
    timer3:Start(25)
end

mod:OnEmote("GothikDoorEmote", function(self)
    local args = nil
    warn1:Show()
end)
end)

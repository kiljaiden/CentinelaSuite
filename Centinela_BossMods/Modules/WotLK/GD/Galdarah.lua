-- Centinela 6: GD_Galdarah (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/Gundrak/Galdarah.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GD_Galdarah", "GD", function()
local mod = C:NewMod("GD_Galdarah")
mod:SetInstance("GD", "galdarah")
mod:SetYells({
    enUS = { YellPhase2_1 = "Ain't gonna be nothin' left after this!", YellPhase2_2 = "You wanna see power? I'm gonna show you power!" },
    esES = { YellPhase2_1 = "¡No quedará ni rastro después de esto!", YellPhase2_2 = "¿Queréis ver poder? ¡OS MOSTRARÉ PODER!" },
})
mod:SetLocale({
    enUS = { TimerPhase1 = "Stage 1: High Prophet of Akali", TimerPhase2 = "Stage 2: The Avatar of Akali" },
    esES = { TimerPhase1 = "Fase 1: Gran profeta de Akali", TimerPhase2 = "Fase 2: El avatar de Akali" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_TimerPhase1", text = function(m) return m.L.TimerPhase1 end })
local warn2 = mod:NewAnnounce("custom", nil, { key = "custom_TimerPhase2", text = function(m) return m.L.TimerPhase2 end })
local spec3 = mod:NewSpecial("move", 59824)
local timer4 = mod:NewTimer("cd", 20, 59829)
local timer5 = mod:NewTimer("cd", 21, 59824)
local timer6 = mod:NewTimer("cd", 21, 59827)
local timer7 = mod:NewTimer("custom", 52, 72262, { key = "custom_TimerPhase1", text = function(m) return m.L.TimerPhase1 end })
local timer8 = mod:NewTimer("custom", 52, 72262, { key = "custom_TimerPhase2", text = function(m) return m.L.TimerPhase2 end })

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start()
    timer8:Start(52)
end

mod:On("SPELL_CAST_SUCCESS", { 59824 }, function(self, args)
    timer5:Start()
    spec3:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 59829 }, function(self, args)
    timer4:Start()
end)

mod:OnYell("YellPhase2_1", function(self)
    local args = nil
    timer8:Stop()
    warn2:Show()
    timer7:Start(52)
    timer5:Stop()
    timer4:Stop()
    timer6:Stop()
    timer4:Start(25)
    timer6:Start(21)
    timer7:Stop()
    warn1:Show()
    timer8:Start(52)
    timer5:Start()
end)

mod:OnYell("YellPhase2_2", function(self)
    local args = nil
    timer8:Stop()
    warn2:Show()
    timer7:Start(52)
    timer5:Stop()
    timer4:Stop()
    timer6:Stop()
    timer4:Start(25)
    timer6:Start(21)
    timer7:Stop()
    warn1:Show()
    timer8:Start(52)
    timer5:Start()
end)
end)

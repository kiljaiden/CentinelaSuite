-- Centinela 6: AQ40_CThun (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/CThun.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_CThun", "AQ40", function()
local mod = C:NewMod("AQ40_CThun")
mod:SetInstance("AQ40", "cthun")
mod:SetYells({
    enUS = { Weakened = "weaken" },
    esES = { Weakened = "está débil!" },
})
mod:SetLocale({
    enUS = { WarnEyeTentacle = "Eye Tentacle", WarnClawTentacle2 = "Claw Tentacle", WarnGiantEyeTentacle = "Giant Eye Tentacle", WarnGiantClawTentacle = "Giant Claw Tentacle", SpecWarnWeakened = "C'Thun Weaken!", TimerEyeTentacle = "Eye Tentacle", TimerGiantEyeTentacle = "Giant Eye Tentacle", TimerClawTentacle = "Claw Tentacle", TimerGiantClawTentacle = "Giant Claw Tentacle", TimerWeakened = "Weaken ends" },
    esES = { WarnEyeTentacle = "Tentáculo ocular", WarnClawTentacle2 = "Tentáculo Garral", WarnGiantEyeTentacle = "Tentáculo ocular gigante", WarnGiantClawTentacle = "Tentáculo garral gigante", SpecWarnWeakened = "¡C'Thun está débil!", TimerEyeTentacle = "Siguiente Tentáculo ocular", TimerGiantEyeTentacle = "Siguiente Tentáculo ocular gigante", TimerClawTentacle = "Siguiente Tentáculo Garral", TimerGiantClawTentacle = "Siguiente Tentáculo garral gigante", TimerWeakened = "Debilidad termina" },
})

local warn1 = mod:NewAnnounce("custom", 126, { key = "custom_WarnEyeTentacle", text = function(m) return m.L.WarnEyeTentacle end })
local warn2 = mod:NewAnnounce("custom", 26391, { key = "custom_WarnClawTentacle2", text = function(m) return m.L.WarnClawTentacle2 end, default = false })
local warn3 = mod:NewAnnounce("custom", 126, { key = "custom_WarnGiantEyeTentacle", text = function(m) return m.L.WarnGiantEyeTentacle end })
local warn4 = mod:NewAnnounce("custom", 26391, { key = "custom_WarnGiantClawTentacle", text = function(m) return m.L.WarnGiantClawTentacle end })
local spec5 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnWeakened", text = function(m) return m.L.SpecWarnWeakened end })
local timer6 = mod:NewTimer("next", 86, 26029)
local timer7 = mod:NewTimer("custom", 45, 126, { key = "custom_TimerEyeTentacle", text = function(m) return m.L.TimerEyeTentacle end })
local timer8 = mod:NewTimer("custom", 60, 126, { key = "custom_TimerGiantEyeTentacle", text = function(m) return m.L.TimerGiantEyeTentacle end })
local timer9 = mod:NewTimer("custom", 8, 26391, { key = "custom_TimerClawTentacle", text = function(m) return m.L.TimerClawTentacle end })
local timer10 = mod:NewTimer("custom", 60, 26391, { key = "custom_TimerGiantClawTentacle", text = function(m) return m.L.TimerGiantClawTentacle end })
local timer11 = mod:NewTimer("custom", 45, 28598, { key = "custom_TimerWeakened", text = function(m) return m.L.TimerWeakened end })

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(9 - delay)
    timer7:Start(40.48 - delay)
    timer6:Start(53.52 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 26586 }, function(self, args)
    if self:Throttle("timer7_Stop", 5) then timer7:Stop() end
    if self:Throttle("warn1_Show", 5) then warn1:Show() end
    if self:Throttle("timer7_Start", 5) then timer7:Start() end
    if self:Throttle("timer9_Stop", 5) then timer9:Stop() end
    if self:Throttle("warn2_Show", 5) then warn2:Show() end
    if self:Throttle("timer9_Start", 5) then timer9:Start() end
    if self:Throttle("timer8_Stop", 5) then timer8:Stop() end
    if self:Throttle("warn3_Show", 5) then warn3:Show() end
    if self:Throttle("timer8_Start", 5) then timer8:Start() end
    if self:Throttle("timer10_Stop", 5) then timer10:Stop() end
    if self:Throttle("warn4_Show", 5) then warn4:Show() end
    if self:Throttle("timer10_Start", 5) then timer10:Start() end
end)

mod:OnEmote("Weakened", function(self)
    local args = nil
    spec5:Show()
    timer7:Stop()
    timer10:Stop()
    timer8:Stop()
    timer11:Start()
    timer7:Start(83)
    timer10:Start(53)
    timer8:Start(83.7)
end)
end)

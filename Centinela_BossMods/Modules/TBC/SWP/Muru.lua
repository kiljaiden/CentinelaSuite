-- Centinela 6: SWP_Muru (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/M'uru.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_Muru", "SWP", function()
local mod = C:NewMod("SWP_Muru")
mod:SetInstance("SWP", "salon")
mod:SetBerserk(450)
mod:SetLocale({
    enUS = { WarnFiend = "Dark Fiend spawned", specWarnVoid = "Darkness - Scatter skulls!", specWarnBH = "Black Hole - Scatter skulls!", specWarnVW = "Void Sentinels in 5", specWarnDarknessSoon = "Darkness soon", TimerPhase = "Entropius" },
    esES = { specWarnVoid = "¡Oscuridad! Apartaos", specWarnBH = "¡Agujero negro! Apartaos", specWarnVW = "Centinelas del vacío en 5 s", specWarnDarknessSoon = "Oscuridad en breve",  WarnFiend = "Maligno oscuro", TimerPhase = "Entropius" },
})

local warn1 = mod:NewAnnounce("spell", 45996)
local warn2 = mod:NewAnnounce("custom", 46268, { key = "custom_WarnFiend", text = function(m) return m.L.WarnFiend end })
local warn3 = mod:NewAnnounce("spell", 46282)
local spec4 = mod:NewSpecial("custom", nil, { key = "custom_specWarnVoid", text = function(m) return m.L.specWarnVoid end })
local spec5 = mod:NewSpecial("custom", nil, { key = "custom_specWarnBH", text = function(m) return m.L.specWarnBH end })
local spec6 = mod:NewSpecial("custom", nil, { key = "custom_specWarnVW", text = function(m) return m.L.specWarnVW end, default = C.RoleFilter("tank") })
local spec7 = mod:NewSpecial("custom", nil, { key = "custom_specWarnDarknessSoon", text = function(m) return m.L.specWarnDarknessSoon end })
local timer8 = mod:NewTimer("next", 45, 45996)
local timer9 = mod:NewTimer("active", 20, 45996)
local timer10 = mod:NewTimer("next", 15, 46282)
local timer11 = mod:NewTimer("custom", 10, 46087, { key = "custom_TimerPhase", text = function(m) return m.L.TimerPhase end })
local timer12 = mod:NewTimer("next", 3.2, 46238)

function mod:OnCombatStart(delay)
    local args = nil
    spec6:Schedule(31.5 - delay)
    timer8:Start(48 - delay)
    spec7:Schedule(45 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 45996 }, function(self, args)
    warn1:Show()
    spec4:Show()
    timer8:Start()
    timer9:Start()
    spec7:Schedule(40)
end)

mod:On("SPELL_CAST_SUCCESS", { 46177 }, function(self, args)
    timer8:Stop()
    timer11:Start()
end)

mod:On("SPELL_SUMMON", { 46268 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_SUMMON", { 46282 }, function(self, args)
    warn3:Show()
    spec5:Show()
    timer10:Start()
    timer12:Start()
end)
end)

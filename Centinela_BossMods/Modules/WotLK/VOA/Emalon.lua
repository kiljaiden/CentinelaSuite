-- Centinela 6: VOA_Emalon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-VoA/Emalon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VOA_Emalon", "VOA", function()
local mod = C:NewMod("VOA_Emalon")
mod:SetInstance("VOA", "camara")
mod:SetBerserk(360)
mod:SetLocale({
    enUS = { timerMobOvercharge = "Overcharge explosion" },
    esES = { timerMobOvercharge = "Explosión de Sobrecarga" },
})

local warn1 = mod:NewAnnounce("spell", 64218)
local spec2 = mod:NewSpecial("run", 65279)
local timer3 = mod:NewTimer("cast", C.CastTime(65279), 65279)
local timer4 = mod:NewTimer("cd", 40, 65279)
local timer5 = mod:NewTimer("next", 45, 64218)
local timer6 = mod:NewTimer("custom", 20, 64217, { key = "custom_timerMobOvercharge", text = function(m) return m.L.timerMobOvercharge end })

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(45 - delay)
    timer4:Start(20 - delay)
end

mod:On("SPELL_CAST_START", { 64216, 65279 }, function(self, args)
    timer3:Start()
    timer4:Start()
    spec2:Show()
end)

mod:On("SPELL_HEAL", { 64218 }, function(self, args)
    warn1:Show()
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64217 }, function(self, args)
    timer6:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 64217 }, function(self, args)
    timer6:Stop()
end)
end)

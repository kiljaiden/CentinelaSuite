-- Centinela 6: KARA_Chess (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/Chess.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_Chess", "KARA", function()
local mod = C:NewMod("KARA_Chess")
mod:SetInstance("KARA", "cumbre")
mod:SetYells({
    enUS = { EchoCheats = "Echo of Medivh cheats!" },
    esES = { EchoCheats = "¡Eco de Medivh hace trampas!" },
})
mod:SetLocale({
    enUS = { timerCheat = "Cheat CD" },
    esES = { timerCheat = "Medivh hace trampas (TdR)" },
})

local timer1 = mod:NewTimer("active", 10, 37471)
local timer2 = mod:NewTimer("active", 10, 37472)
local timer3 = mod:NewTimer("active", 10, 30529)
local timer4 = mod:NewTimer("custom", 108, 39342, { key = "custom_timerCheat", text = function(m) return m.L.timerCheat end })

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(108 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 30529 }, function(self, args)
    if args:IsPlayer() then timer3:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 37471 }, function(self, args)
    timer1:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 37472 }, function(self, args)
    timer2:Start()
end)

mod:OnEmote("EchoCheats", function(self)
    local args = nil
    timer4:Start()
end)
end)

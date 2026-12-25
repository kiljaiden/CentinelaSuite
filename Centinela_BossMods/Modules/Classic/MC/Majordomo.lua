-- Centinela 6: MC_Majordomo (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Majordomo.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Majordomo", "MC", function()
local mod = C:NewMod("MC_Majordomo")
mod:SetInstance("MC", "ragnaros")
mod:SetLocale({
    enUS = { timerShieldCD = "Next Shield" },
    esES = { timerShieldCD = "Próximo Escudo" },
})

local warn1 = mod:NewAnnounce("target", 20534)
local warn2 = mod:NewAnnounce("spell", 21075)
local spec3 = mod:NewSpecial("stop", 20619)
local spec4 = mod:NewSpecial("stop", 21075, { default = false })
local timer5 = mod:NewTimer("active", 10, 20619)
local timer6 = mod:NewTimer("active", 10, 21075)
local timer7 = mod:NewTimer("cd", 25, 20534)
local timer8 = mod:NewTimer("custom", 30.3, nil, { key = "custom_timerShieldCD", text = function(m) return m.L.timerShieldCD end })

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(19.4 - delay)
    timer8:Start(27.8 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 20619 }, function(self, args)
    spec3:Show()
    timer5:Start()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 21075 }, function(self, args)
    spec4:Show()
    warn2:Show()
    timer6:Start()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 20534 }, function(self, args)
    warn1:Show((args and args.destName))
    timer7:Start()
end)
end)

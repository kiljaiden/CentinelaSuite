-- Centinela 6: BWL_Razorgore (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Razorgore.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Razorgore", "BWL", function()
local mod = C:NewMod("BWL_Razorgore")
mod:SetInstance("BWL", "criadero")
mod:SetYells({
    enUS = { YellPull = "Intruders have breached the hatchery! Sound the alarm! Protect the eggs at all costs!" },
    esES = { YellPull = "¡Los invasores han penetrado en El Criadero! ¡Activad la alarma! ¡Hay que proteger los huevos a toda costa!" },
})
mod:SetPullYell("YellPull")
mod:SetLocale({
    enUS = { TimerAddsSpawn = "Adds spawning" },
    esES = { TimerAddsSpawn = "Primeros esbirros" },
})

local warn1 = mod:NewAnnounce("phase", nil, { key = "phase2_1", text = "2" })
local warn2 = mod:NewAnnounce("cast", 22425)
local warn3 = mod:NewAnnounce("target", 23023)
local spec4 = mod:NewSpecial("move", 22425, { default = false })
local timer5 = mod:NewTimer("custom", 47, 19879, { key = "custom_TimerAddsSpawn", text = function(m) return m.L.TimerAddsSpawn end })

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(47 - delay)
end

mod:On("SPELL_CAST_START", { 22425 }, function(self, args)
    spec4:Show()
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 23040 }, function(self, args)
    warn1:Show("2")
end)

mod:On("SPELL_AURA_APPLIED", { 23023 }, function(self, args)
    warn3:CombinedShow(0.3, args and args.destName)
end)
end)

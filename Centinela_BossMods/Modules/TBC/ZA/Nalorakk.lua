-- Centinela 6: ZA_Nalorakk (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Nalorakk.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Nalorakk", "ZA", function()
local mod = C:NewMod("ZA_Nalorakk")
mod:SetInstance("ZA", "avatares")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellBear = "You call on da beast, you gonna get more dan you bargain for!", YellNormal = "Make way for Nalorakk!" },
    esES = { YellBear = "¡Si llamáis a la bestia, vais a recibir más de lo que esperáis!", YellNormal = "¡Dejad paso al Nalorakk!" },
})
mod:SetLocale({
    enUS = { WarnBear = "Bear Form", WarnBearSoon = "Bear Form in 5 sec", WarnNormal = "Normal Form", WarnNormalSoon = "Normal Form in 5 sec", TimerBear = "Bear Form", TimerNormal = "Normal Form" },
    esES = { WarnBear = "Forma de oso", WarnBearSoon = "Forma de oso en 5 seg", WarnNormal = "Forma normal", WarnNormalSoon = "Forma normal en 5 seg", TimerBear = "Bär", TimerNormal = "Normale Form" },
})

local warn1 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnBear", text = function(m) return m.L.WarnBear end })
local warn2 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnBearSoon", text = function(m) return m.L.WarnBearSoon end })
local warn3 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnNormal", text = function(m) return m.L.WarnNormal end })
local warn4 = mod:NewAnnounce("custom", 39414, { key = "custom_WarnNormalSoon", text = function(m) return m.L.WarnNormalSoon end })
local warn5 = mod:NewAnnounce("spell", 42398)
local timer6 = mod:NewTimer("custom", 45, 39414, { key = "custom_TimerBear", text = function(m) return m.L.TimerBear end })
local timer7 = mod:NewTimer("custom", 30, 39414, { key = "custom_TimerNormal", text = function(m) return m.L.TimerNormal end })

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start()
    warn2:Schedule(40)
end

mod:On("SPELL_AURA_APPLIED", { 42398 }, function(self, args)
    if self:Throttle("warn5_Show", 4) then warn5:Show() end
end)

mod:OnYell("YellBear", function(self)
    local args = nil
    timer6:Stop()
    warn2:Cancel()
    warn1:Show()
    timer7:Start()
    warn4:Schedule(25)
end)

mod:OnYell("YellNormal", function(self)
    local args = nil
    timer7:Stop()
    warn4:Cancel()
    warn3:Show()
    timer6:Start()
    warn2:Schedule(40)
end)
end)

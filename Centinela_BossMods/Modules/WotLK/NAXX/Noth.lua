-- Centinela 6: NAXX_Noth (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/PlagueQuarter/Noth.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Noth", "NAXX", function()
local mod = C:NewMod("NAXX_Noth")
mod:SetInstance("NAXX", "peste")
mod:SetYells({
    enUS = { Adds = "summons forth Skeletal Warriors!", AddsTwo = "raises more skeletons!" },
    esES = { Adds = "invoca a guerreros esqueletos!", AddsTwo = "alza más esqueletos!" },
})
mod:SetLocale({
    enUS = { WarningTeleportSoon = "Teleport in 10 seconds", TimerTeleport = "Teleport" },
    esES = { WarningTeleportSoon = "Teletransporte en 10 s", TimerTeleport = "Teletransporte: Balcón" },
})

local warn1 = mod:NewAnnounce("custom", 46573, { key = "custom_WarningTeleportSoon", text = function(m) return m.L.WarningTeleportSoon end })
local warn2 = mod:NewAnnounce("spell", 29213)
local warn3 = mod:NewAnnounce("soon", 29208)
local warn4 = mod:NewAnnounce("spell", 29208)
local spec5 = mod:NewSpecial("spell", 29247, { default = C.RoleFilter("tank", "dps") })
local timer6 = mod:NewTimer("custom", 90, 46573, { key = "custom_TimerTeleport", text = function(m) return m.L.TimerTeleport end })
local timer7 = mod:NewTimer("cd", 56.7, 29213)
local timer8 = mod:NewTimer("adds", 30, 29247, { default = C.RoleFilter("tank", "dps") })
local timer9 = mod:NewTimer("next", 30, 29208)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start(30 - delay)
    timer7:Start(15 - delay)
    timer9:Start(23.8 - delay)
    warn3:Schedule(18.8 - delay)
    timer6:Start(90 - delay)
    warn1:Schedule(80 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 29213, 54835 }, function(self, args)
    warn2:Show()
    timer7:Start(67)
end)

mod:On("SPELL_CAST_SUCCESS", { 29208, 29209, 29210, 29211 }, function(self, args)
    warn4:Show()
    timer9:Start()
    warn3:Schedule(25)
end)

mod:OnEmote("Adds", function(self)
    local args = nil
    spec5:Show()
    timer8:Start(30)
end)

mod:OnEmote("AddsTwo", function(self)
    local args = nil
    spec5:Show()
    timer8:Start(60)
end)
end)

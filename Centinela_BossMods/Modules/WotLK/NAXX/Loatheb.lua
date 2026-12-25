-- Centinela 6: NAXX_Loatheb (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/PlagueQuarter/Loatheb.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Loatheb", "NAXX", function()
local mod = C:NewMod("NAXX_Loatheb")
mod:SetInstance("NAXX", "peste")
mod:SetLocale({
    enUS = { WarningHealSoon = "Healing possible in 3 seconds", WarningHealNow = "Heal now" },
    esES = { WarningHealSoon = "Sanación posible en 3 s", WarningHealNow = "¡Sanad ahora!" },
})

local warn1 = mod:NewAnnounce("count", 32329)
local warn2 = mod:NewAnnounce("soon", 32329)
local warn3 = mod:NewAnnounce("spell", 29204)
local warn4 = mod:NewAnnounce("spell", 30281)
local warn5 = mod:NewAnnounce("custom", 48071, { key = "custom_WarningHealSoon", text = function(m) return m.L.WarningHealSoon end })
local warn6 = mod:NewAnnounce("custom", 48071, { key = "custom_WarningHealNow", text = function(m) return m.L.WarningHealNow end, default = false })
local timer7 = mod:NewTimer("next", 36, 32329)
local timer8 = mod:NewTimer("next", 180, 29204)
local timer9 = mod:NewTimer("active", 17, 55593)

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsDiff("n25")) then timer8:Start(90 - delay) end
    if not (self:IsDiff("n25")) then timer8:Start(120 - delay) end
    timer7:Start()
    warn2:Schedule(5)
end

mod:On("SPELL_CAST_SUCCESS", { 29234 }, function(self, args)
    timer7:Start()
    warn1:Show(self:Count("warn1"))
    warn2:Schedule(5)
end)

mod:On("SPELL_CAST_SUCCESS", { 29204, 55052 }, function(self, args)
    warn3:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 30281 }, function(self, args)
    warn4:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 55593 }, function(self, args)
    timer9:Start()
    warn5:Schedule(14)
    warn6:Schedule(17)
end)

mod:On("SPELL_AURA_APPLIED", { 29194, 29196, 29185, 29198 }, function(self, args)
    if args:IsPlayer() then warn5:Schedule(55) end
end)

mod:On("SPELL_AURA_REMOVED", { 29194, 29196, 29185, 29198 }, function(self, args)
    if args:IsPlayer() then warn6:Show() end
end)
end)

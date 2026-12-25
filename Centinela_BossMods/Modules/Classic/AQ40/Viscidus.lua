-- Centinela 6: AQ40_Viscidus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Viscidus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Viscidus", "AQ40", function()
local mod = C:NewMod("AQ40_Viscidus")
mod:SetInstance("AQ40", "templo")
mod:SetYells({
    enUS = { Phase4 = "begins to crack", Phase5 = "looks ready to shatter", Phase6 = "Explodes.", Slow = "begins to slow", Freezing = "is freezing up", Frozen = "is frozen solid" },
    esES = { Phase4 = "empieza a desmoronarse!", Phase5 = "parece a punto de hacerse añicos!", Phase6 = "explota!", Slow = "comienza a remitir!", Freezing = "se queda inmóvil!", Frozen = "está paralizada!" },
})
mod:SetLocale({
    enUS = { WarnFreeze = "Freeze: /3", WarnShatter = "Shatter: /3" },
    esES = { WarnFreeze = "Congelación: /3", WarnShatter = "Hacerse añicos: /3" },
})

local warn1 = mod:NewAnnounce("count", 25991)
local warn2 = mod:NewAnnounce("custom", 16350, { key = "custom_WarnFreeze", text = function(m) return m.L.WarnFreeze end })
local warn3 = mod:NewAnnounce("custom", 12982, { key = "custom_WarnShatter", text = function(m) return m.L.WarnShatter end })
local spec4 = mod:NewSpecial("move", 25989)
local timer5 = mod:NewTimer("cd", 10.13, 25991)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(7.78)
end

mod:On("SPELL_CAST_SUCCESS", { 25991 }, function(self, args)
    warn1:Show(self:Count("warn1"))
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 25989 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 3) then spec4:Show() end
end)

mod:OnEmote("Phase4", function(self)
    local args = nil
    warn3:Show()
end)

mod:OnEmote("Phase5", function(self)
    local args = nil
    warn3:Show()
end)

mod:OnEmote("Phase6", function(self)
    local args = nil
    warn3:Show()
end)

mod:OnEmote("Slow", function(self)
    local args = nil
    warn2:Show()
    timer5:Stop()
end)

mod:OnEmote("Freezing", function(self)
    local args = nil
    warn2:Show()
    timer5:Stop()
end)

mod:OnEmote("Frozen", function(self)
    local args = nil
    warn2:Show()
    timer5:Stop()
end)
end)

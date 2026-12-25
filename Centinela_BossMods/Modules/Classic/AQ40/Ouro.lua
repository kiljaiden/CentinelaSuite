-- Centinela 6: AQ40_Ouro (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/Ouro.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_Ouro", "AQ40", function()
local mod = C:NewMod("AQ40_Ouro")
mod:SetInstance("AQ40", "emperadores")
mod:SetLocale({
    enUS = { WarnSubmerge = "Submerge", TimerSubmerge = "Forced Submerge", TimerEmerge = "Emerge" },
    esES = { WarnSubmerge = "Ouro se sumerge", TimerSubmerge = "Sumersión", TimerEmerge = "Emersión" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_WarnSubmerge", text = function(m) return m.L.WarnSubmerge end })
local warn2 = mod:NewAnnounce("spell", 26103, { default = C.RoleFilter("tank") })
local warn3 = mod:NewAnnounce("spell", 26615)
local spec4 = mod:NewSpecial("spell", 26102)
local timer5 = mod:NewTimer("custom", 184, nil, { key = "custom_TimerSubmerge", text = function(m) return m.L.TimerSubmerge end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer6 = mod:NewTimer("custom", 58, nil, { key = "custom_TimerEmerge", text = function(m) return m.L.TimerEmerge end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer7 = mod:NewTimer("next", 20, 26103)
local timer8 = mod:NewTimer("next", 20, 26102)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(22 - delay)
    timer8:Start(19.92 - delay)
    timer5:Start(90 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 26615 }, function(self, args)
    warn3:Show()
    timer5:Stop()
end)

mod:On("SPELL_CAST_START", { 26102 }, function(self, args)
    spec4:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_START", { 26103 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
    if args:IsSrcTypeHostile() then timer7:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 26058 }, function(self, args)
    if self:Throttle("timer8_Stop", 3) then timer8:Stop() end
    if self:Throttle("timer7_Stop", 3) then timer7:Stop() end
    if self:Throttle("timer5_Stop", 3) then timer5:Stop() end
    if self:Throttle("warn1_Show", 3) then warn1:Show() end
    if self:Throttle("timer6_Start", 3) then timer6:Start() end
end)
end)

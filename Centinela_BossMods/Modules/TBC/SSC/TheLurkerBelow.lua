-- Centinela 6: SSC_TheLurkerBelow (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/TheLurkerBelow.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_TheLurkerBelow", "SSC", function()
local mod = C:NewMod("SSC_TheLurkerBelow")
mod:SetInstance("SSC", "caverna")
mod:SetYells({
    enUS = { name = "The Lurker Below" },
    esES = { name = "El Rondador de abajo" },
})
mod:SetLocale({
    enUS = { WarnEmerge = "Emerged", TimerSubmerge = "Submerge CD", TimerEmerge = "Emerge CD" },
    esES = { WarnEmerge = "Emersión", TimerSubmerge = "Sumersión TdR", TimerEmerge = "Emersión TdR" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_WarnEmerge", text = function(m) return m.L.WarnEmerge end })
local spec2 = mod:NewSpecial("spell", 37433)
local timer3 = mod:NewTimer("custom", 120, nil, { key = "custom_TimerSubmerge", text = function(m) return m.L.TimerSubmerge end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer4 = mod:NewTimer("custom", 60, nil, { key = "custom_TimerEmerge", text = function(m) return m.L.TimerEmerge end, icon = "Interface\\Icons\\Spell_Nature_Earthquake" })
local timer5 = mod:NewTimer("cd", 71, 37433)
local timer6 = mod:NewTimer("cast", 3, 37433)
local timer7 = mod:NewTimer("active", 22, 37433)
local timer8 = mod:NewTimer("cd", 18, 37363)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start(18 - delay)
    timer5:Start(36 - delay)
    timer3:Start(90 - delay)
end

mod:On("SPELL_CAST_START", { 20568 }, function(self, args)
    timer4:Stop()
    warn1:Show()
    timer3:Start()
end)

mod:OnEmote("name", function(self)
    local args = nil
    spec2:Show()
    timer6:Start()
    timer5:Start()
end)
end)

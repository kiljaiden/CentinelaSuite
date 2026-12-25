-- Centinela 6: NAXX_Maexxna (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Naxx/ArachnidQuarter/Maexxna.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("NAXX_Maexxna", "NAXX", function()
local mod = C:NewMod("NAXX_Maexxna")
mod:SetInstance("NAXX", "aracnido")
mod:SetLocale({
    enUS = { WarningSpidersSoon = "Maexxna Spiderlings in 5 seconds", WarningSpidersNow = "Maexxna Spiderlings spawned", TimerSpider = "Next Maexxna Spiderlings" },
    esES = { WarningSpidersSoon = "Arañitas de Maexxna en 5 s", WarningSpidersNow = "Arañitas de Maexxna", TimerSpider = "Siguientes arañitas" },
})

local warn1 = mod:NewAnnounce("target", 28622)
local warn2 = mod:NewAnnounce("soon", 29484)
local warn3 = mod:NewAnnounce("spell", 29484)
local warn4 = mod:NewAnnounce("custom", 17332, { key = "custom_WarningSpidersSoon", text = function(m) return m.L.WarningSpidersSoon end })
local warn5 = mod:NewAnnounce("custom", 17332, { key = "custom_WarningSpidersNow", text = function(m) return m.L.WarningSpidersNow end })
local spec6 = mod:NewSpecial("switch", 28622)
local timer7 = mod:NewTimer("next", 40, 29484)
local timer8 = mod:NewTimer("next", 39.6, 28622)
local timer9 = mod:NewTimer("custom", 30, 17332, { key = "custom_TimerSpider", text = function(m) return m.L.TimerSpider end })

function mod:OnCombatStart(delay)
    local args = nil
    warn2:Schedule(35 - delay)
    timer7:Start(40 - delay)
    timer8:Start(20.1 - delay)
    warn4:Schedule(25 - delay)
    warn5:Schedule(30 - delay)
    timer9:Start(30 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 28622 }, function(self, args)
    warn1:CombinedShow(0.5, args and args.destName)
    if self:Throttle("spec6_Show", 3) then spec6:Show() end
    if self:Throttle("timer8_Start", 3) then timer8:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 29484, 54125 }, function(self, args)
    warn3:Show()
    warn2:Schedule(35)
    timer7:Start()
end)
end)

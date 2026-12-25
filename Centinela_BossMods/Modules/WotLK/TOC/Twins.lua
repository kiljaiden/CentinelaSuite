-- Centinela 6: TOC_Twins (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Coliseum/Twins.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC_Twins", "TOC", function()
local mod = C:NewMod("TOC_Twins")
mod:SetInstance("TOC", "coliseo")
mod:SetBerserk(360)
mod:SetYells({
    enUS = { AnubRP = "A mighty blow has been dealt to the Lich King! You have proven yourselves as able bodied champions of the Argent Crusade. Together we will strike against Icecrown Citadel and destroy what remains of the Scourge! There is no challenge that we cannot face united!" },
    esES = { AnubRP = "¡Se ha asestado un gran golpe al Rey Exánime! Habéis demostrado ser diestros campeones de la Cruzada Argenta. ¡Juntos atacaremos la Ciudadela de la Corona de Hielo y acabaremos con lo que queda de la Plaga! ¡No hay ningún reto al que no podamos enfrentarnos si estamos unidos!" },
})
mod:SetLocale({
    enUS = { WarnSpecialSpellSoon = "Special ability soon", TimerSpecialSpell = "Next special ability", TimerAnubRoleplay = "Floor breaks in" },
    esES = { WarnSpecialSpellSoon = "Facultad especial en breve", TimerSpecialSpell = "Siguiente facultad especial", TimerAnubRoleplay = "El piso se rompe en" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_WarnSpecialSpellSoon", text = function(m) return m.L.WarnSpecialSpellSoon end })
local timer2 = mod:NewTimer("custom", 45, nil, { key = "custom_TimerSpecialSpell", text = function(m) return m.L.TimerSpecialSpell end, icon = "Interface\\Icons\\INV_Enchant_EssenceMagicLarge" })
local timer3 = mod:NewTimer("custom", 52, 43827, { key = "custom_TimerAnubRoleplay", text = function(m) return m.L.TimerAnubRoleplay end })

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(45 - delay)
    warn1:Schedule(40 - delay)
end

mod:OnYell("AnubRP", function(self)
    local args = nil
    timer3:Start()
end)
end)

-- Centinela 6: SWP_Kiljaeden (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/Kil'jaeden.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_Kiljaeden", "SWP", function()
local mod = C:NewMod("SWP_Kiljaeden")
mod:SetInstance("SWP", "fuente")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { OrbYell1 = "I will channel my powers into the orbs! Be ready!", OrbYell2 = "I have empowered another orb! Use it quickly!", OrbYell3 = "Another orb is ready! Make haste!", OrbYell4 = "I have channeled all I can! The power is in your hands!", YellPull = "The expendable have perished. So be it! Now I shall succeed where Sargeras could not! I will bleed this wretched world and secure my place as the true master of the Burning Legion! The end has come! Let the unravelling of this world commence!" },
    esES = { OrbYell1 = "¡Canalizaré mi poder en los orbes! ¡Preparaos!", OrbYell2 = "¡He otorgado mi poder a otro orbe! ¡Usadlo rápido!", OrbYell3 = "¡Otro orbe preparado! ¡Daos prisa!", OrbYell4 = "¡He canalizado todo lo que puedo! ¡El poder está en vuestras manos!", YellPull = "Los prescindibles han muerto. ¡Qué así sea! ¡Ahora triunfaré donde Sargeras no lo logró! ¡Desangraré este despreciable mundo y me aseguraré mi puesto como verdadero maestro de la Legión Ardiente! ¡El final ha llegado! ¡Dejad que se desvele el misterio de este mundo!" },
})
mod:SetPullYell("YellPull")
mod:SetLocale({
    enUS = { WarnDarkOrb = "Dark Orbs Spawned", WarnBlueOrb = "Dragon Orb activated", SpecWarnDarkOrb = "Dark Orbs Spawned!", SpecWarnBlueOrb = "Dragon Orbs Activated!", TimerBlueOrb = "Dragon Orbs activate" },
    esES = { WarnDarkOrb = "Orbes escudo", WarnBlueOrb = "Orbe azul activado", SpecWarnDarkOrb = "¡Orbes escudo!", SpecWarnBlueOrb = "¡Orbe azul activado!", TimerBlueOrb = "Orbe azules activo" },
})

local warn1 = mod:NewAnnounce("custom", 45109, { key = "custom_WarnDarkOrb", text = function(m) return m.L.WarnDarkOrb end })
local warn2 = mod:NewAnnounce("spell", 45740)
local warn3 = mod:NewAnnounce("spell", 45848)
local warn4 = mod:NewAnnounce("custom", 45109, { key = "custom_WarnBlueOrb", text = function(m) return m.L.WarnBlueOrb end })
local warn5 = mod:NewAnnounce("target", 46589)
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase2_6", text = "2" })
local warn7 = mod:NewAnnounce("phase", nil, { key = "phase3_7", text = "3" })
local warn8 = mod:NewAnnounce("phase", nil, { key = "phase4_8", text = "4" })
local spec9 = mod:NewSpecial("move", 46589)
local spec10 = mod:NewSpecial("you", 45641)
local spec11 = mod:NewSpecial("move", 46605)
local spec12 = mod:NewSpecial("spell", 45848)
local spec13 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnDarkOrb", text = function(m) return m.L.SpecWarnDarkOrb end, default = false })
local spec14 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnBlueOrb", text = function(m) return m.L.SpecWarnBlueOrb end, default = false })
local timer15 = mod:NewTimer("cd", 20, 45641)
local timer16 = mod:NewTimer("cd", 20, 45740)
local timer17 = mod:NewTimer("cast", 9, 46605)
local timer18 = mod:NewTimer("cd", 45, 46605)
local timer19 = mod:NewTimer("cast", 28.75, 46680)
local timer20 = mod:NewTimer("custom", 32.5, 45109, { key = "custom_TimerBlueOrb", text = function(m) return m.L.TimerBlueOrb end })

function mod:OnCombatStart(delay)
    local args = nil
    timer15:Start()
end

mod:On("SPELL_AURA_APPLIED", { 45641 }, function(self, args)
    if args:IsPlayer() then spec10:Show() end
end)

mod:On("SPELL_CAST_START", { 46605 }, function(self, args)
    spec11:Show()
    timer17:Start()
    timer18:Start(25)
end)

mod:On("SPELL_CAST_START", { 45737 }, function(self, args)
    warn2:Show()
    timer16:Start()
end)

mod:On("SPELL_CAST_START", { 46680 }, function(self, args)
    timer19:Start()
end)

mod:On("SPELL_CAST_START", { 45641 }, function(self, args)
    timer15:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 45680 }, function(self, args)
    if self:Throttle("warn1_Show", 5) then warn1:Show() end
    if self:Throttle("spec13_Show", 5) then spec13:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 45848 }, function(self, args)
    warn3:Show()
    spec12:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 45892 }, function(self, args)
    warn6:Show("2")
    timer20:Start()
    timer16:Start()
    timer18:Start(74.68)
    warn7:Show("3")
    timer20:Stop()
    timer16:Stop()
    timer18:Stop()
    warn8:Show("4")
end)

mod:On("SPELL_CAST_SUCCESS", { 46589 }, function(self, args)
    if args:IsPlayer() then spec9:Show() end
    if not args:IsPlayer() then warn5:Show((args and args.destName)) end
end)

mod:OnYell("OrbYell1", function(self)
    local args = nil
    warn4:Show()
    spec14:Show()
end)

mod:OnYell("OrbYell2", function(self)
    local args = nil
    warn4:Show()
    spec14:Show()
end)

mod:OnYell("OrbYell3", function(self)
    local args = nil
    warn4:Show()
    spec14:Show()
end)

mod:OnYell("OrbYell4", function(self)
    local args = nil
    warn4:Show()
    spec14:Show()
end)
end)

-- Centinela 6: TOC_Beasts (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Coliseum/NorthrendBeasts.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC_Beasts", "TOC", function()
local mod = C:NewMod("TOC_Beasts")
mod:SetInstance("TOC", "coliseo")
mod:SetBerserk(223)
mod:SetYells({
    enUS = { Charge = "glares at (%S+) and lets out", Phase2 = "Steel yourselves, heroes, for the twin terrors, Acidmaw and Dreadscale, enter the arena!", Phase3 = "The air itself freezes with the introduction of our next combatant, Icehowl! Kill or be killed, champions!" },
    esES = { Charge = "mira a (%S+) y emite un bramido!", Phase2 = "Preparaos, héroes, para los temibles gemelos: ¡Fauceácida y Aterraescama! ¡A la arena!", Phase3 = "El propio aire se congela al presentar a nuestro siguiente combatiente: ¡Aullahielo! ¡Matad o morid, campeones!" },
})
mod:SetLocale({
    enUS = { TimerNextBoss = "Next boss" },
    esES = { TimerNextBoss = "Siguiente jefe" },
})

local timer1 = mod:NewTimer("custom", 150, 2457, { key = "custom_TimerNextBoss", text = function(m) return m.L.TimerNextBoss end })
local warn2 = mod:NewAnnounce("stack", 66331, { default = C.RoleFilter("tank", "healer") })
local warn3 = mod:NewAnnounce("spell", 66317, { default = false })
local spec4 = mod:NewSpecial("stack", 66331)
local spec5 = mod:NewSpecial("stack", 66636, { default = C.RoleFilter("tank", "healer") })
local spec6 = mod:NewSpecial("move", 66317)
local spec7 = mod:NewSpecial("spell", 66330)
local timer8 = mod:NewTimer("next", 20, 66330)
local timer9 = mod:NewTimer("cd", 8, 66331, { default = C.RoleFilter("tank", "healer") })
local timer10 = mod:NewTimer("cd", 20.5, 66636)
local warn11 = mod:NewAnnounce("spell", 66883)
local warn12 = mod:NewAnnounce("target", 66823)
local warn13 = mod:NewAnnounce("target", 66869)
local warn14 = mod:NewAnnounce("spell", 68335)
local spec15 = mod:NewSpecial("move", 66823)
local spec16 = mod:NewSpecial("you", 66869)
local timer17 = mod:NewTimer("cd", 45, 66948)
local timer18 = mod:NewTimer("next", 5, 66947)
local timer19 = mod:NewTimer("cd", 16.5, 66794)
local timer20 = mod:NewTimer("cd", 21, 66819, { default = C.RoleFilter("tank") })
local timer21 = mod:NewTimer("cd", 16.1, 66820, { default = C.RoleFilter("tank") })
local timer22 = mod:NewTimer("cd", 16.2, 66901)
local timer23 = mod:NewTimer("cd", 19, 66902)
local timer24 = mod:NewTimer("cd", 25, 66824)
local timer25 = mod:NewTimer("cd", 15, 66879)
local timer26 = mod:NewTimer("cd", 12, 66883)
local warn27 = mod:NewAnnounce("spell", 66689)
local warn28 = mod:NewAnnounce("spell", 66759)
local warn29 = mod:NewAnnounce("target", 52311)
local spec30 = mod:NewSpecial("run", 52311)
local spec31 = mod:NewSpecial("near", 52311)
local spec32 = mod:NewSpecial("dispel", 66759)
local timer33 = mod:NewTimer("cast", 5, 66689)
local timer34 = mod:NewTimer("cd", 20, 66689)
local timer35 = mod:NewTimer("active", 15, 66758)

function mod:OnCombatStart(delay)
    local args = nil
    if (self:IsHeroic()) then timer1:Start(150 - delay) end
    timer10:Start(18 - delay)
    timer8:Start(15 - delay)
    timer9:Start()
end

mod:On("SPELL_CAST_START", { 66313 }, function(self, args)
    warn3:Show()
end)

mod:On("SPELL_CAST_START", { 66330, 67647, 67648, 67649 }, function(self, args)
    timer8:Start()
    spec7:Show()
end)

mod:On("SPELL_CAST_START", { 66794, 67644, 67645, 67646 }, function(self, args)
    timer19:Start()
end)

mod:On("SPELL_CAST_START", { 66821 }, function(self, args)
    timer21:Start()
end)

mod:On("SPELL_CAST_START", { 66818 }, function(self, args)
    timer20:Start()
end)

mod:On("SPELL_CAST_START", { 66901, 67615, 67616, 67617 }, function(self, args)
    timer22:Start()
end)

mod:On("SPELL_CAST_START", { 66902, 67627, 67628, 67629 }, function(self, args)
    timer23:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 67641, 66883, 67642, 67643 }, function(self, args)
    warn11:Show()
    timer26:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 66824, 67612, 67613, 67614 }, function(self, args)
    timer24:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 66879, 67624, 67625, 67626 }, function(self, args)
    timer25:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 66689, 67650, 67651, 67652 }, function(self, args)
    timer33:Start()
    timer34:Start()
    warn27:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 67477, 66331, 67478, 67479 }, function(self, args)
    timer9:Start()
    warn2:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("SPELL_AURA_APPLIED", { 67657, 66759, 67658, 67659 }, function(self, args)
    timer34:Start(5.5)
    warn28:Show()
    spec32:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 66823, 67618, 67619, 67620 }, function(self, args)
    warn12:CombinedShow(0.3, args and args.destName)
    if args:IsPlayer() then spec15:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66869 }, function(self, args)
    warn13:CombinedShow(0.3, args and args.destName)
    if args:IsPlayer() then spec16:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66758 }, function(self, args)
    timer35:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 66636 }, function(self, args)
    timer10:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 68335 }, function(self, args)
    warn14:Show()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 67477, 66331, 67478, 67479 }, function(self, args)
    timer9:Start()
    if args:IsPlayer() then spec4:Show(args and args.amount or 1) end
    if not args:IsPlayer() then warn2:Show(args and args.destName, args and args.amount or 1) end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 66636 }, function(self, args)
    timer10:Start(17.5)
    timer10:Stop()
    spec5:Show(args and args.amount or 1)
end)

mod:On("SPELL_AURA_REMOVED", { 66758 }, function(self, args)
    timer34:Start(5)
end)

mod:On("SPELL_DAMAGE", { 66320, 67472, 67473, 67475, 66317, 66881, 67638, 67639, 67640 }, function(self, args)
    if args:IsPlayer() then spec6:Show() end
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 66948 }, function(self, args)
    timer20:Stop()
    timer24:Stop()
    timer22:Stop()
    timer26:Stop()
    timer19:Stop()
    timer18:Start(7.5)
    timer21:Stop()
    timer25:Stop()
    timer23:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 66947 }, function(self, args)
    timer17:Start(43)
    timer26:Start()
    timer24:Start(13)
    timer20:Start(15.9)
    timer19:Start(22)
    timer22:Start(16.7)
    timer21:Start(21.4)
    timer25:Start(14.2)
    timer23:Start(13.4)
end)

mod:On("SPELL_MISSED", { 66320, 67472, 67473, 67475, 66317, 66881, 67638, 67639, 67640 }, function(self, args)
    if args:IsPlayer() then spec6:Show() end
end)

mod:OnEmote("Charge", function(self)
    local args = nil
    warn29:Show((args and args.destName))
    spec30:Show()
    spec31:Show()
end)

mod:OnYell("Phase2", function(self)
    local args = nil
    timer1:Stop()
end)

mod:OnYell("Phase3", function(self)
    local args = nil
    timer1:Stop()
    timer17:Stop()
    timer18:Stop()
end)
end)

-- Centinela 6: ULD_YoggSaron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/YoggSaron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_YoggSaron", "ULD", function()
local mod = C:NewMod("ULD_YoggSaron")
mod:SetInstance("ULD", "locura")
mod:SetBerserk(900)
mod:SetLocale({
    enUS = { WarningCrusherTentacleSpawned = "Crusher Tentacle spawned", WarnBrainPortalSoon = "Brain Portal in 10 seconds", SpecWarnBrainPortalSoon = "Brain Portal soon", NextPortal = "Brain Portal", SpecWarnMadnessOutNow = "Induce Madness ending - Move out" },
    esES = { WarningCrusherTentacleSpawned = "Tentáculo triturador", WarnBrainPortalSoon = "Portales en 10 s", SpecWarnBrainPortalSoon = "Portal en breve", NextPortal = "Siguientes portales", SpecWarnMadnessOutNow = "Inducir a la locura en breve - ¡sal ya!" },
})

local warn1 = mod:NewAnnounce("target", 63138)
local spec2 = mod:NewSpecial("you", 63138)
local timer3 = mod:NewTimer("target", 15, 63138, { default = false })
local warn4 = mod:NewAnnounce("phase", nil, { key = "phase2_4", text = "2" })
local spec5 = mod:NewSpecial("you", 63802)
local spec6 = mod:NewSpecial("you", 63830)
local spec7 = mod:NewSpecial("near", 63830)
local say8 = mod:NewSay(63830)
local timer9 = mod:NewTimer("cd", 23, 63802)
local timer10 = mod:NewTimer("cd", 18.7, 63830)
local warn11 = mod:NewAnnounce("custom", nil, { key = "custom_WarningCrusherTentacleSpawned", text = function(m) return m.L.WarningCrusherTentacleSpawned end })
local warn12 = mod:NewAnnounce("target", 64125)
local say13 = mod:NewSay(64125)
local warn14 = mod:NewAnnounce("custom", 57687, { key = "custom_WarnBrainPortalSoon", text = function(m) return m.L.WarnBrainPortalSoon end })
local spec15 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnBrainPortalSoon", text = function(m) return m.L.SpecWarnBrainPortalSoon end, default = false })
local timer16 = mod:NewTimer("custom", 20, 57687, { key = "custom_NextPortal", text = function(m) return m.L.NextPortal end })
local warn17 = mod:NewAnnounce("cast", 64059)
local spec18 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnMadnessOutNow", text = function(m) return m.L.SpecWarnMadnessOutNow end })
local timer19 = mod:NewTimer("cast", 60, 64059)
local warn20 = mod:NewAnnounce("phase", nil, { key = "phase3_20", text = "3" })
local spec21 = mod:NewSpecial("spell", 64163)
local timer22 = mod:NewTimer("cast", 4, 64163)
local timer23 = mod:NewTimer("cd", 8, 64163)
local warn24 = mod:NewAnnounce("soon", 64486)
local timer25 = mod:NewTimer("cd", 46, 64486)
local timer26 = mod:NewTimer("active", 10, 64486)
local warn27 = mod:NewAnnounce("soon", 64189)
local spec28 = mod:NewSpecial("spell", 64189)
local timer29 = mod:NewTimer("cast", 2.3, 64189)
local timer30 = mod:NewTimer("next", 30, 64189)

mod:On("SPELL_CAST_START", { 64059 }, function(self, args)
    timer19:Start()
    warn17:Show()
    warn14:Schedule(70)
    spec15:Schedule(77)
    spec18:Schedule(55)
end)

mod:On("SPELL_CAST_START", { 64189 }, function(self, args)
    if (self:IsDiff("n25")) then timer30:Start() end
    if (self:IsDiff("n25")) then warn27:Schedule(25) end
    if (self:IsDiff("n25")) then timer29:Start() end
    if (self:IsDiff("n25")) then spec28:Show() end
end)

mod:On("SPELL_CAST_START", { 63830 }, function(self, args)
    if not (self:IsDiff("n25")) then timer10:Start() end
end)

mod:On("SPELL_CAST_START", { 63802 }, function(self, args)
    if not (self:IsDiff("n25")) then timer9:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 64144 }, function(self, args)
    warn11:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 64465 }, function(self, args)
    timer25:Start()
    timer26:Start()
    warn24:Schedule(40)
end)

mod:On("SPELL_AURA_APPLIED", { 63802 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 63830, 63881 }, function(self, args)
    if args:IsPlayer() then spec6:Show() end
    if args:IsPlayer() then say8:Say() end
    spec7:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 64126, 64125 }, function(self, args)
    warn12:Show((args and args.destName))
    if args:IsPlayer() then say13:Say() end
end)

mod:On("SPELL_AURA_APPLIED", { 63138 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
    if args:IsPlayer() and self:Throttle("spec2_Show", 4) then spec2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 63894, 64775 }, function(self, args)
    timer10:Start(17.8)
    timer9:Start(23)
    timer16:Start(59)
    warn14:Schedule(49)
    spec15:Schedule(56)
    warn4:Show("2")
end)

mod:On("SPELL_AURA_APPLIED", { 64163 }, function(self, args)
    spec21:Show()
    timer22:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 64163 }, function(self, args)
    timer23:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    timer16:Stop()
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    warn14:Cancel()
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    timer10:Stop()
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    timer9:Stop()
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    timer25:Start(45)
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    warn20:Show("3")
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    warn24:Schedule(40)
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    if (self:IsDiff("n25")) then timer30:Start() end
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    if (self:IsDiff("n25")) then warn27:Schedule(25) end
end)

mod:On("SPELL_AURA_REMOVED", { 63894 }, function(self, args)
    timer23:Start(12)
end)
end)

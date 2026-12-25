-- Centinela 6: TOC_Anubarak (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Coliseum/Anub'arak.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC_Anubarak", "TOC", function()
local mod = C:NewMod("TOC_Anubarak")
mod:SetInstance("TOC", "inframundo")
mod:SetBerserk(570)
mod:SetYells({
    enUS = { YellBurrow = "Auum na-l ak-k-k-k, isshhh. Rise, minions. Devour...", Emerge = "emerges from the ground!" },
    esES = { YellBurrow = "Auum na-l ak-k-k-k, isshhh. Alzaos, esbirros. Devorad…", Emerge = "emerge de la tierra!" },
})
mod:SetLocale({
    enUS = { WarnEmerge = "Anub'arak emerges", WarnEmergeSoon = "Emerge in 10 seconds", warnAdds = "New adds", WarnSubmerge = "Anub'arak submerges", WarnSubmergeSoon = "Submerge in 10 seconds" },
    esES = { WarnEmerge = "Anub'arak regresa a la superficie", WarnEmergeSoon = "Emersión en 10 s", warnAdds = "Siguientes esbirros", WarnSubmerge = "Anub'arak se entierra en el suelo", WarnSubmergeSoon = "Sumersión en 10 s" },
})

local warn1 = mod:NewAnnounce("custom", nil, { key = "custom_WarnEmerge", text = function(m) return m.L.WarnEmerge end })
local warn2 = mod:NewAnnounce("custom", nil, { key = "custom_WarnEmergeSoon", text = function(m) return m.L.WarnEmergeSoon end })
local warn3 = mod:NewAnnounce("custom", 45419, { key = "custom_warnAdds", text = function(m) return m.L.warnAdds end })
local warn4 = mod:NewAnnounce("soon", 66134)
local warn5 = mod:NewAnnounce("spell", 66134)
local warn6 = mod:NewAnnounce("target", 66012, { default = C.RoleFilter("tank", "healer") })
local spec7 = mod:NewSpecial("spell", 66134, { default = C.RoleFilter("tank") })
local spec8 = mod:NewSpecial("you", 66013, { default = false })
local timer9 = mod:NewTimer("next", 65, 65982)
local timer10 = mod:NewTimer("next", 45, 66332)
local timer11 = mod:NewTimer("next", 30, 66134)
local timer12 = mod:NewTimer("next", 20, 66012, { default = C.RoleFilter("tank", "healer") })
local timer13 = mod:NewTimer("active", 15, 66013)
local warn14 = mod:NewAnnounce("custom", nil, { key = "custom_WarnSubmerge", text = function(m) return m.L.WarnSubmerge end })
local warn15 = mod:NewAnnounce("custom", nil, { key = "custom_WarnSubmergeSoon", text = function(m) return m.L.WarnSubmergeSoon end })
local warn16 = mod:NewAnnounce("target", 67574)
local warn17 = mod:NewAnnounce("target", 10278, { default = false })
local spec18 = mod:NewSpecial("run", 67574)
local timer19 = mod:NewTimer("next", 80, 65981)
local timer20 = mod:NewTimer("active", 10, 10278)
local warn21 = mod:NewAnnounce("phase", nil, { key = "phase3_21", text = "3" })

function mod:OnCombatStart(delay)
    local args = nil
    timer10:Start(10 - delay)
    warn15:Schedule(70 - delay)
    timer19:Start(80 - delay)
    timer12:Start(15 - delay)
    if (self:IsHeroic()) then timer11:Start() end
    if (self:IsHeroic()) then warn4:Schedule(25.5 - delay) end
end

mod:On("SPELL_CAST_START", { 66118, 67630, 68646, 68647 }, function(self, args)
    warn21:Show("3")
    warn2:Cancel()
    warn15:Cancel()
    timer9:Stop()
    timer19:Stop()
    if (not self:IsHeroic()) then timer10:Stop() end
end)

mod:On("SPELL_CAST_START", { 66134 }, function(self, args)
    if (self:IsHeroic()) and self:Throttle("spec7_Show", 2) then spec7:Show() end
    if (self:IsHeroic()) and self:Throttle("warn5_Show", 2) then warn5:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 66012 }, function(self, args)
    timer12:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 67574 }, function(self, args)
    if args:IsPlayer() then spec18:Show() end
    if not args:IsPlayer() then warn16:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 66013, 67700, 68509, 68510 }, function(self, args)
    timer13:Start()
    if args:IsPlayer() then spec8:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66012 }, function(self, args)
    warn6:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 10278 }, function(self, args)
    warn17:Show((args and args.destName))
    timer20:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 10278 }, function(self, args)
    timer20:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 66332 }, function(self, args)
    warn3:Show()
    timer10:Start()
end)

mod:On("SPELL_AURA_REFRESH", { 67574 }, function(self, args)
    if args:IsPlayer() then spec18:Show() end
    if not args:IsPlayer() then warn16:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REFRESH", { 66013, 67700, 68509, 68510 }, function(self, args)
    timer13:Start()
    if args:IsPlayer() then spec8:Show() end
end)

mod:On("SPELL_AURA_REFRESH", { 66012 }, function(self, args)
    warn6:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REFRESH", { 10278 }, function(self, args)
    warn17:Show((args and args.destName))
    timer20:Start()
end)

mod:OnYell("YellBurrow", function(self)
    local args = nil
    timer10:Stop()
    warn3:Cancel()
    warn14:Show()
    warn2:Schedule(58.5)
    timer9:Start()
    timer12:Stop()
    if (self:IsHeroic()) then timer11:Stop() end
    if (self:IsHeroic()) then warn4:Cancel() end
end)

mod:OnEmote("Emerge", function(self)
    local args = nil
    timer9:Stop()
    timer10:Start(5)
    warn1:Show()
    warn15:Schedule(70)
    timer19:Start()
end)
end)

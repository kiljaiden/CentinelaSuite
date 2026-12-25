-- Centinela 6: ULD_Freya (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Freya.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Freya", "ULD", function()
local mod = C:NewMod("ULD_Freya")
mod:SetInstance("ULD", "guardianes")
mod:SetBerserk(600)
mod:SetYells({
    enUS = { YellPullHard = "Elders grant me your strength!", SpawnYell = "Children, assist me!", YellAdds1 = "Eonar, your servant requires aid!", YellAdds2 = "The swarm of the elements shall overtake you!", EmoteLGift = "begins to grow!", YellKill = "His hold on me dissipates. I can see clearly once more. Thank you, heroes." },
    esES = { YellPullHard = "¡Ancestros, otorgadme vuestro poder!", SpawnYell = "¡Hijos, ayudadme!", YellAdds1 = "¡Eonar, tus sirvientes requieren tu ayuda!", YellAdds2 = "¡El azote de los elementos podrá con vosotros!", EmoteLGift = "comienza a crecer!", YellKill = "Su control sobre mí se disipa. Vuelvo a ver con claridad. Gracias, héroes." },
})
mod:SetKillYell("YellKill")

local warn1 = mod:NewAnnounce("target", 63571)
local spec2 = mod:NewSpecial("switch", 62869, { default = C.RoleFilter("dps") })
local spec3 = mod:NewSpecial("run", 63571)
local say4 = mod:NewSay(63571)
local timer5 = mod:NewTimer("next", 60, 62678)
local timer6 = mod:NewTimer("target", 10, 63571)
local timer7 = mod:NewTimer("cd", 40, 62584)
local warn8 = mod:NewAnnounce("phase", nil, { key = "phase2_8", text = "2" })
local spec9 = mod:NewSpecial("move", 64604)
local timer10 = mod:NewTimer("cd", 5, 64604)
local timer11 = mod:NewTimer("cast", 8, 64587)
local warn12 = mod:NewAnnounce("soon", 62865)
local warn13 = mod:NewAnnounce("target", 62438)
local say14 = mod:NewSay(62438)
local spec15 = mod:NewSpecial("stop", 62859)
local spec16 = mod:NewSpecial("move", 62865)
local timer17 = mod:NewTimer("cd", 30, 62859)
local timer18 = mod:NewTimer("cd", 60, 62438)
local timer19 = mod:NewTimer("cd", 30, 62865)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(10 - delay)
    timer7:Start()
end

mod:On("SPELL_CAST_START", { 62437, 62859 }, function(self, args)
    spec15:Show()
    timer17:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62678, 62873 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 62619 }, function(self, args)
    spec2:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 63571, 62589 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then say4:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 64587, 64650 }, function(self, args)
    if self:Throttle("spec9_Schedule", 5) then spec9:Schedule(7) end
    if self:Throttle("timer10_Start", 5) then timer10:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 62451, 62865 }, function(self, args)
    if self:Throttle("timer19_Start", 5) then timer19:Start() end
    if self:Throttle("warn12_Schedule", 5) then warn12:Schedule(27) end
end)

mod:On("SPELL_AURA_APPLIED", { 62283, 62438, 62439, 62861, 62862, 62930 }, function(self, args)
    warn13:CombinedShow(0.5, args and args.destName)
    if args:IsPlayer() then say14:Say() end
end)

mod:On("SPELL_AURA_APPLIED", { 62451, 62865 }, function(self, args)
    if args:IsPlayer() then spec16:Show() end
end)

mod:On("SPELL_AURA_REMOVED", { 62519 }, function(self, args)
    warn8:Show("2")
    timer10:Start(4.56)
    spec9:Schedule(8)
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 62438 }, function(self, args)
    if (self:IsDiff("n25")) then timer18:Start(30) end
    if not (self:IsDiff("n25")) then timer18:Start() end
end)

mod:OnYell("YellPullHard", function(self)
    local args = nil
    timer17:Start()
    timer18:Start()
    timer19:Start()
    warn12:Schedule(7)
end)

mod:OnYell("SpawnYell", function(self)
    local args = nil
    timer5:Start()
end)

mod:OnYell("YellAdds1", function(self)
    local args = nil
    timer5:Start()
end)

mod:OnYell("YellAdds2", function(self)
    local args = nil
    timer5:Start()
end)

mod:OnEmote("EmoteLGift", function(self)
    local args = nil
    spec2:Show()
    timer7:Start()
end)
end)

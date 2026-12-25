-- Centinela 6: KARA_PrinceMalchezaar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/PrinceMalchezaar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_PrinceMalchezaar", "KARA", function()
local mod = C:NewMod("KARA_PrinceMalchezaar")
mod:SetInstance("KARA", "cumbre")
mod:SetYells({
    enUS = { DBM_PRINCE_YELL_INF1 = "All realities, all dimensions are open to me!", DBM_PRINCE_YELL_INF2 = "You face not Malchezaar alone, but the legions I command!", DBM_PRINCE_YELL_P2 = "Simple fools! Time is the fire in which you'll burn!", DBM_PRINCE_YELL_P3 = "How can you hope to stand against such overwhelming power?" },
    esES = { DBM_PRINCE_YELL_INF1 = "¡Todas las realidades, todas las dimensiones están abiertas a mí!", DBM_PRINCE_YELL_INF2 = "¡No solo os enfrentáis a Malechezaar, sino a todas las legiones bajo mi mando!", DBM_PRINCE_YELL_P2 = "¡Estúpidos! El tiempo es el fuego en el que arderéis!", DBM_PRINCE_YELL_P3 = "¿Cómo podéis esperar rebelaros ante un poder tan aplastante?" },
})

local warn1 = mod:NewAnnounce("cast", 30852)
local warn2 = mod:NewAnnounce("spell", 37277)
local warn3 = mod:NewAnnounce("spell", 30859)
local warn4 = mod:NewAnnounce("target", 30843)
local warn5 = mod:NewAnnounce("phase", nil, { key = "phase2_5", text = "2" })
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase3_6", text = "3" })
local warn7 = mod:NewAnnounce("target", 39095)
local warn8 = mod:NewAnnounce("target", 30898)
local spec9 = mod:NewSpecial("you", 30843)
local spec10 = mod:NewSpecial("run", 30852)
local timer11 = mod:NewTimer("cd", 18.1, 30852)
local timer12 = mod:NewTimer("cd", 45, 37277)
local timer13 = mod:NewTimer("cd", 14.5, 30859)
local timer14 = mod:NewTimer("next", 30, 30843)
local timer15 = mod:NewTimer("active", 9, 30843)

function mod:OnCombatStart(delay)
    local args = nil
    timer12:Start(14.5 - delay)
    timer14:Start(30 - delay)
end

mod:On("SPELL_CAST_START", { 30852 }, function(self, args)
    spec10:Show()
    warn1:Show()
    timer11:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 30843 }, function(self, args)
    timer14:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 30854, 30898 }, function(self, args)
    warn8:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 39095 }, function(self, args)
    warn7:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 30843 }, function(self, args)
    warn4:CombinedShow(0.3, args and args.destName)
    if args:IsPlayer() then timer15:Start() end
    if args:IsPlayer() then spec9:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 30859 }, function(self, args)
    warn3:Show()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    warn6:Show("3")
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    timer11:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    timer12:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    timer14:Stop()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    timer11:Start(19.2)
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 30891 }, function(self, args)
    timer12:Start(40)
end)

mod:OnYell("DBM_PRINCE_YELL_INF1", function(self)
    local args = nil
    warn2:Show()
    timer13:Start(14.5)
    timer12:Start()
end)

mod:OnYell("DBM_PRINCE_YELL_INF2", function(self)
    local args = nil
    warn2:Show()
    timer13:Start(14.5)
    timer12:Start()
end)

mod:OnYell("DBM_PRINCE_YELL_P2", function(self)
    local args = nil
    warn5:Show("2")
end)

mod:OnYell("DBM_PRINCE_YELL_P3", function(self)
    local args = nil
    warn6:Show("3")
    timer11:Stop()
    timer12:Stop()
    timer14:Stop()
    timer11:Start(19.2)
    timer12:Start(40)
end)
end)

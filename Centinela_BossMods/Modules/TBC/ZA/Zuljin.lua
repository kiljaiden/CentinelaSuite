-- Centinela 6: ZA_Zuljin (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Zul'jin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Zuljin", "ZA", function()
local mod = C:NewMod("ZA_Zuljin")
mod:SetInstance("ZA", "trono")
mod:SetYells({
    enUS = { YellPhase2 = "Got me some new tricks... like me brudda bear....", YellPhase3 = "Dere be no hidin' from da eagle!", YellPhase4 = "Let me introduce you to me new bruddas: fang and claw!", YellPhase5 = "Ya don' have to look to da sky to see da dragonhawk!" },
    esES = { YellPhase2 = "Tengo algunos trucos nuevos... como mi hermano el oso...", YellPhase3 = "¡No podéis esconderos del águila!", YellPhase4 = "¡Dejad que os presente a mis nuevos hermanos: colmillo y garra!", YellPhase5 = "¡No tenéis que mirar al cielo para ver al dracohalcón!" },
})

local warn1 = mod:NewAnnounce("target", 43093, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("spell", 43095)
local warn3 = mod:NewAnnounce("soon", 43095)
local warn4 = mod:NewAnnounce("target", 43150)
local warn5 = mod:NewAnnounce("spell", 43213)
local warn6 = mod:NewAnnounce("phase", nil, { key = "phase2_6", text = "2" })
local spec7 = mod:NewSpecial("dispel", 43095)
local timer8 = mod:NewTimer("cd", 27, 43095)

mod:On("SPELL_AURA_APPLIED", { 43093 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 43150 }, function(self, args)
    warn4:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 43213 }, function(self, args)
    warn5:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 43095 }, function(self, args)
    warn3:Schedule(22)
    spec7:Show(args and args.destName)
    warn2:Show()
    timer8:Start()
end)

mod:OnYell("YellPhase2", function(self)
    local args = nil
    warn6:Show("2")
end)

mod:OnYell("YellPhase3", function(self)
    local args = nil
    warn3:Cancel()
    timer8:Stop()
    warn6:Show("2")
end)

mod:OnYell("YellPhase4", function(self)
    local args = nil
    warn6:Show("2")
end)

mod:OnYell("YellPhase5", function(self)
    local args = nil
    warn6:Show("2")
end)
end)

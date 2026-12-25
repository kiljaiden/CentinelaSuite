-- Centinela 6: ULD_Mimiron (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Mimiron.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Mimiron", "ULD", function()
local mod = C:NewMod("ULD_Mimiron")
mod:SetInstance("ULD", "guardianes")
mod:SetBerserk(900)
mod:SetYells({
    enUS = { YellPull = "We haven't much time, friends! You're going to help me test out my latest and greatest creation. Now, before you change your minds, remember that you kind of owe it to me after the mess you made with the XT-002.", YellHardPull = "Self-destruct sequence initiated.", YellKilled = "It would appear that I've made a slight miscalculation. I allowed my mind to be corrupted by the fiend in the prison, overriding my primary directive. All systems seem to be functional now. Clear." },
    esES = { YellPull = "¡No tenemos mucho tiempo, amigos! Vais a ayudarme a probar mi última y mayor creación. Ahora, antes de que cambiéis de parecer, recordad que en cierta forma, me lo debéis después del desastre que causasteis con el XA-002.", YellHardPull = "Secuencia de autodestrucción iniciada.", YellKilled = "Parece que me he equivocado en los cálculos. Permití que el demonio de la prisión corrompiera mi mente y se sobrepusiera a mi directiva principal. Ahora parece que todos los sistemas funcionan. Evidente." },
})
mod:SetPullYell("YellHardPull")
mod:SetKillYell("YellKilled")
mod:SetLocale({
    enUS = { WarnBombSpawn = "Bomb Bot spawned", TimerHardmode = "Hard mode - Self-destruct" },
    esES = { WarnBombSpawn = "Bombabot", TimerHardmode = "Autodestrucción" },
})

local warn1 = mod:NewAnnounce("target", 64529, { default = C.RoleFilter("tank", "healer") })
local spec2 = mod:NewSpecial("run", 63631)
local spec3 = mod:NewSpecial("spell", 64529)
local timer4 = mod:NewTimer("cd", 35, 63027)
local timer5 = mod:NewTimer("cast", 4, 63631)
local timer6 = mod:NewTimer("next", 35, 63631)
local timer7 = mod:NewTimer("active", 6, 63666, { default = C.RoleFilter("healer") })
local timer8 = mod:NewTimer("cd", 31.2, 64529, { default = C.RoleFilter("tank") })
local spec9 = mod:NewSpecial("spell", 64402)
local timer10 = mod:NewTimer("cast", 4, 63414)
local timer11 = mod:NewTimer("cast", 10, 63274)
local timer12 = mod:NewTimer("next", 45, 63414)
local timer13 = mod:NewTimer("cd", 20, 64402)
local warn14 = mod:NewAnnounce("custom", 63811, { key = "custom_WarnBombSpawn", text = function(m) return m.L.WarnBombSpawn end })
local timer15 = mod:NewTimer("cd", 16.6, 63811)
local timer16 = mod:NewTimer("cast", 15, 64383)
local warn17 = mod:NewAnnounce("soon", 64566)
local timer18 = mod:NewTimer("custom", 610, 64582, { key = "custom_TimerHardmode", text = function(m) return m.L.TimerHardmode end })
local timer19 = mod:NewTimer("next", 28, 64566)
local timer20 = mod:NewTimer("active", 8, 64570)
local timer21 = mod:NewTimer("cd", 60, 64570)
local warn22 = mod:NewAnnounce("spell", 64623)
local timer23 = mod:NewTimer("cast", 15, 65333)
local timer24 = mod:NewTimer("next", 30.4, 64623)
local timer25 = mod:NewTimer("next", 10, 65192)
local spec26 = mod:NewSpecial("move", 64616)

mod:On("SPELL_CAST_START", { 63631, 64529, 62997, 64570, 64623, 64383 }, function(self, args)
    spec2:Show()
    timer5:Start()
    timer6:Start()
end)

mod:On("SPELL_CAST_START", { 64529, 62997 }, function(self, args)
    spec3:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_START", { 64570 }, function(self, args)
    timer21:Start()
end)

mod:On("SPELL_CAST_START", { 64623 }, function(self, args)
    warn22:Show()
    timer23:Start()
    timer24:Start()
end)

mod:On("SPELL_CAST_START", { 64383 }, function(self, args)
    timer16:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 63027 }, function(self, args)
    timer4:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 63414 }, function(self, args)
    timer10:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 65192 }, function(self, args)
    timer25:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 63666, 65026 }, function(self, args)
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64529, 62997 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 64616 }, function(self, args)
    if args:IsPlayer() then spec26:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 64570 }, function(self, args)
    if args:IsPlayer() then timer20:Start() end
end)

mod:On("SPELL_SUMMON", { 63811 }, function(self, args)
    timer15:Start()
    warn14:Show()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 64402, 65034 }, function(self, args)
    spec9:Show()
    timer13:Start()
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 63811 }, function(self, args)
    warn14:Show()
    timer15:Start()
end)

mod:OnYell("YellPull", function(self)
    local args = nil
    timer8:Start(22)
    timer6:Start(31.1)
end)

mod:OnYell("YellHardPull", function(self)
    local args = nil
    timer18:Start()
    timer8:Start(26.6)
    timer21:Start(75)
    timer4:Start(11)
    timer19:Start(6)
    warn17:Schedule(1)
    timer6:Start(35.8)
end)
end)

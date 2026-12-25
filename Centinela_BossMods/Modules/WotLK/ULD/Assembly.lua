-- Centinela 6: ULD_Assembly (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/IronCouncil.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Assembly", "ULD", function()
local mod = C:NewMod("ULD_Assembly")
mod:SetInstance("ULD", "antecamara")
mod:SetBerserk(900)

local warn1 = mod:NewAnnounce("spell", 64215, { default = false })
local spec2 = mod:NewSpecial("run", 63486)
local spec3 = mod:NewSpecial("run", 63481)
local spec4 = mod:NewSpecial("interrupt", 63483)
local timer5 = mod:NewTimer("cast", 6, 63481)
local timer6 = mod:NewTimer("cd", 60, 63481)
local timer7 = mod:NewTimer("cast", 5, 63483)
local timer8 = mod:NewTimer("cd", 32, 63483)
local timer9 = mod:NewTimer("active", 35, 63486)
local warn10 = mod:NewAnnounce("soon", 63490)
local warn11 = mod:NewAnnounce("spell", 63490)
local warn12 = mod:NewAnnounce("spell", 62274)
local warn13 = mod:NewAnnounce("spell", 62273)
local spec14 = mod:NewSpecial("move", 63490)
local spec15 = mod:NewSpecial("dispel", 62274)
local timer16 = mod:NewTimer("active", 15, 62274)
local timer17 = mod:NewTimer("cd", 30, 63490)
local timer18 = mod:NewTimer("cast", 1.5, 61973)
local timer19 = mod:NewTimer("cd", 34.2, 61973)
local timer20 = mod:NewTimer("cd", 30, 62273)
local warn21 = mod:NewAnnounce("spell", 61903)
local warn22 = mod:NewAnnounce("target", 61888)
local timer23 = mod:NewTimer("target", 25, 61888)
local timer24 = mod:NewTimer("cast", 3, 61903)
local timer25 = mod:NewTimer("target", 4, 61903)
local warn26 = mod:NewAnnounce("spell", 61920)

function mod:OnCombatStart(delay)
    local args = nil
    timer19:Start(20 - delay)
    timer6:Start(68)
end

mod:On("SPELL_CAST_START", { 61920 }, function(self, args)
    warn26:Show()
end)

mod:On("SPELL_CAST_START", { 63479, 61879 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 61903, 63493 }, function(self, args)
    warn21:Show()
    timer24:Start()
end)

mod:On("SPELL_CAST_START", { 62274, 63489 }, function(self, args)
    warn12:Show()
end)

mod:On("SPELL_CAST_START", { 62273 }, function(self, args)
    warn13:Show()
    timer20:Start()
end)

mod:On("SPELL_CAST_START", { 61973 }, function(self, args)
    timer18:Start()
    timer19:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 63490, 62269 }, function(self, args)
    warn11:Show()
    timer17:Start()
    warn10:Schedule(20)
end)

mod:On("SPELL_CAST_SUCCESS", { 61869, 63481 }, function(self, args)
    timer5:Start()
    timer6:Start()
    spec3:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 61903, 63493 }, function(self, args)
    timer25:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 62269, 63490 }, function(self, args)
    if args:IsPlayer() then spec14:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 62277, 63967 }, function(self, args)
    spec15:Show(args and args.destName)
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 64637, 61888 }, function(self, args)
    warn22:Show((args and args.destName))
    if (self:IsDiff("n10")) then timer23:Start(nil, args and args.destName) end
    if not (self:IsDiff("n10")) then timer23:Start(nil, args and args.destName) end
end)

mod:On("SPELL_AURA_APPLIED", { 63486, 61887 }, function(self, args)
    timer9:Start()
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 63483, 61915 }, function(self, args)
    timer7:Start()
    timer8:Start()
    spec4:Show(args and args.sourceName)
end)

mod:On("SPELL_AURA_REMOVED", { 63483, 61915 }, function(self, args)
    timer7:Stop()
end)
end)

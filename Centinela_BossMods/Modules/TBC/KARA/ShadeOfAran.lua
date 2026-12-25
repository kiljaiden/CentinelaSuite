-- Centinela 6: KARA_ShadeOfAran (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/ShadeOfAran.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_ShadeOfAran", "KARA", function()
local mod = C:NewMod("KARA_ShadeOfAran")
mod:SetInstance("KARA", "biblioteca")
mod:SetBerserk(900)
mod:SetLocale({
    enUS = { DBM_ARAN_DO_NOT_MOVE = "Flame Wreath - Do not move!", timerSpecial = "Special ability CD" },
    esES = { DBM_ARAN_DO_NOT_MOVE = "Corona de llamas - ¡no te muevas!", timerSpecial = "Facultad especial TdR" },
})

local warn1 = mod:NewAnnounce("cast", 30004)
local warn2 = mod:NewAnnounce("spell", 29969)
local warn3 = mod:NewAnnounce("spell", 37053)
local warn4 = mod:NewAnnounce("target", 29991)
local spec5 = mod:NewSpecial("custom", nil, { key = "custom_DBM_ARAN_DO_NOT_MOVE", text = function(m) return m.L.DBM_ARAN_DO_NOT_MOVE end })
local spec6 = mod:NewSpecial("run", 29973)
local spec7 = mod:NewSpecial("move", 29951)
local timer8 = mod:NewTimer("custom", 28.9, 23452, { key = "custom_timerSpecial", text = function(m) return m.L.timerSpecial end })
local timer9 = mod:NewTimer("cast", 5, 30004)
local timer10 = mod:NewTimer("cast", 10, 29973)
local timer11 = mod:NewTimer("active", 30, 29951)
local timer12 = mod:NewTimer("active", 90, 37053)
local timer13 = mod:NewTimer("target", 10, 29991)

mod:On("SPELL_CAST_START", { 30004 }, function(self, args)
    warn1:Show()
    timer9:Start()
    timer8:Start()
end)

mod:On("SPELL_CAST_START", { 29973 }, function(self, args)
    timer10:Start()
    spec6:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_START", { 29969 }, function(self, args)
    warn2:Show()
    timer11:Start()
    timer8:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 29991 }, function(self, args)
    warn4:Show((args and args.destName))
    timer13:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 29946 }, function(self, args)
    if args:IsPlayer() then spec5:Show() end
end)

mod:On("SPELL_AURA_REMOVED", { 29991 }, function(self, args)
    timer13:Stop(args and args.destName)
end)

mod:On("SPELL_SUMMON", { 29962, 37051, 37052, 37053 }, function(self, args)
    if self:Throttle("warn3_Show", 5) then warn3:Show() end
    if self:Throttle("timer12_Show", 5) then timer12:Start() end
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 29951 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec7_Show", 2.5) then spec7:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 29951 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec7_Show", 2.5) then spec7:Show() end
end)
end)

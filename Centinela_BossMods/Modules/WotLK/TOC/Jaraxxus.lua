-- Centinela 6: TOC_Jaraxxus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Coliseum/Jaraxxus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TOC_Jaraxxus", "TOC", function()
local mod = C:NewMod("TOC_Jaraxxus")
mod:SetInstance("TOC", "coliseo")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("soon", 66269)
local warn2 = mod:NewAnnounce("soon", 66258)
local warn3 = mod:NewAnnounce("target", 66197)
local warn4 = mod:NewAnnounce("target", 66237, { default = C.RoleFilter("healer") })
local warn5 = mod:NewAnnounce("spell", 67031, { default = false })
local spec6 = mod:NewSpecial("run", 66877)
local spec7 = mod:NewSpecial("move", 66877)
local spec8 = mod:NewSpecial("you", 66237)
local spec9 = mod:NewSpecial("stop", 66334)
local spec10 = mod:NewSpecial("dispel", 67009)
local spec11 = mod:NewSpecial("move", 66496)
local spec12 = mod:NewSpecial("interrupt", 66532)
local spec13 = mod:NewSpecial("dispel", 66532)
local timer14 = mod:NewTimer("target", 8, 66197)
local timer15 = mod:NewTimer("next", 30, 66197)
local timer16 = mod:NewTimer("next", 45, 67009)
local timer17 = mod:NewTimer("target", 12, 66237, { default = C.RoleFilter("healer") })
local timer18 = mod:NewTimer("next", 30, 66237, { default = C.RoleFilter("healer") })
local timer19 = mod:NewTimer("cd", 120, 66269)
local timer20 = mod:NewTimer("cd", 120, 66258)
local timer21 = mod:NewTimer("cd", 10, 67031)

function mod:OnCombatStart(delay)
    local args = nil
    timer19:Start(22 - delay)
    warn1:Schedule(17 - delay)
    timer20:Start(82 - delay)
    warn2:Schedule(77 - delay)
    timer16:Start(15 - delay)
    timer18:Start(13 - delay)
    timer15:Start(20 - delay)
    timer21:Start(10 - delay)
end

mod:On("SPELL_CAST_START", { 66532, 66963, 66964, 66965 }, function(self, args)
    spec12:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 66228, 67106, 67107, 67108 }, function(self, args)
    spec10:Show(args and args.destName)
    timer16:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 67901, 67902, 67903, 66258 }, function(self, args)
    timer20:Start()
    warn2:Schedule(110)
end)

mod:On("SPELL_CAST_SUCCESS", { 66269, 67898, 67899, 67900 }, function(self, args)
    timer19:Start()
    warn1:Schedule(110)
end)

mod:On("SPELL_CAST_SUCCESS", { 66197, 68123, 68124, 68125 }, function(self, args)
    timer15:Start()
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_CAST_SUCCESS", { 67051, 67050, 67049, 66237 }, function(self, args)
    timer18:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 66528, 67029, 67030, 67031 }, function(self, args)
    timer21:Start()
    warn5:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 67051, 67050, 67049, 66237 }, function(self, args)
    timer17:Start(nil, args and args.destName)
    if args:IsPlayer() then spec8:Show() end
    if not args:IsPlayer() then warn4:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 66197, 68123, 68124, 68125 }, function(self, args)
    timer14:Start(nil, args and args.destName)
    if args:IsPlayer() then spec6:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66334, 67905, 67906, 67907 }, function(self, args)
    if args:IsPlayer() then spec9:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 66532, 66963, 66964, 66965 }, function(self, args)
    spec13:Show(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 67051, 67050, 67049, 66237 }, function(self, args)
    timer17:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 66197, 68123, 68124, 68125 }, function(self, args)
    timer14:Stop(args and args.destName)
end)

mod:On("SPELL_DAMAGE", { 66877, 67070, 67071, 67072 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec7_Show", 3) then spec7:Show() end
end)

mod:On("SPELL_DAMAGE", { 66496, 68716, 68717, 68718 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec11_Show", 3) then spec11:Show() end
end)

mod:On("SPELL_MISSED", { 66877, 67070, 67071, 67072 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec7_Show", 3) then spec7:Show() end
end)

mod:On("SPELL_MISSED", { 66496, 68716, 68717, 68718 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec11_Show", 3) then spec11:Show() end
end)
end)

-- Centinela 6: ZG20_Hakkar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZG/Hakkar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZG20_Hakkar", "ZG20", function()
local mod = C:NewMod("ZG20_Hakkar")
mod:SetInstance("ZG20", "hakkar")
mod:SetBerserk(585)

local warn1 = mod:NewAnnounce("soon", 24324)
local warn2 = mod:NewAnnounce("target", 24327)
local warn3 = mod:NewAnnounce("target", 24328)
local warn4 = mod:NewAnnounce("target", 24686)
local warn5 = mod:NewAnnounce("spell", 24689)
local warn6 = mod:NewAnnounce("target", 24690)
local spec7 = mod:NewSpecial("run", 24328)
local say8 = mod:NewSay(24328)
local spec9 = mod:NewSpecial("dispel", 24689)
local timer10 = mod:NewTimer("next", 90, 24324)
local timer11 = mod:NewTimer("target", 6, 24686)
local timer12 = mod:NewTimer("cd", 16, 24686)
local timer13 = mod:NewTimer("target", 5, 24687, { default = false })
local timer14 = mod:NewTimer("cd", 23, 24687)
local timer15 = mod:NewTimer("cd", 16.2, 24688)
local timer16 = mod:NewTimer("active", 8, 24689)
local timer17 = mod:NewTimer("cd", 15.8, 24689)
local timer18 = mod:NewTimer("target", 2, 24690)
local timer19 = mod:NewTimer("next", 30, 24690)
local timer20 = mod:NewTimer("target", 10, 24327)
local timer21 = mod:NewTimer("cd", 20, 24327)

function mod:OnCombatStart(delay)
    local args = nil
    warn1:Schedule(80 - delay)
    timer10:Start(90 - delay)
    timer12:Start(10 - delay)
    timer17:Start(10 - delay)
    timer15:Start(14 - delay)
    timer14:Start(21 - delay)
    timer19:Start(30 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 24324 }, function(self, args)
    warn1:Cancel()
    warn1:Schedule(80)
    timer10:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 24686 }, function(self, args)
    timer12:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 24687 }, function(self, args)
    timer14:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 24688 }, function(self, args)
    timer15:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 24689 }, function(self, args)
    timer17:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 24690 }, function(self, args)
    timer19:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24327 }, function(self, args)
    warn2:Show((args and args.destName))
    timer20:Start(nil, args and args.destName)
    timer21:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24328 }, function(self, args)
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 24686 }, function(self, args)
    warn4:Show((args and args.destName))
    timer11:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 24687 }, function(self, args)
    timer13:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 24689 }, function(self, args)
    spec9:Show(args and args.destName)
    warn5:Show()
    timer16:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24690 }, function(self, args)
    warn6:Show((args and args.destName))
    timer18:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 24689 }, function(self, args)
    timer16:Stop()
end)
end)

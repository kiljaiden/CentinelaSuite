-- Centinela 6: MC_Geddon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Geddon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Geddon", "MC", function()
local mod = C:NewMod("MC_Geddon")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19695)
local warn2 = mod:NewAnnounce("target", 20475)
local warn3 = mod:NewAnnounce("spell", 20478)
local spec4 = mod:NewSpecial("you", 20475)
local say5 = mod:NewSay(20475)
local spec6 = mod:NewSpecial("run", 19695)
local spec7 = mod:NewSpecial("dispel", 19659)
local timer8 = mod:NewTimer("cd", 21, 19695)
local timer9 = mod:NewTimer("active", 8, 19695)
local timer10 = mod:NewTimer("cd", 27, 19659)
local timer11 = mod:NewTimer("cd", 13.3, 20475)
local timer12 = mod:NewTimer("target", 8, 20475)
local timer13 = mod:NewTimer("cast", 8, 20478)

function mod:OnCombatStart(delay)
    local args = nil
    timer11:Start(11 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 20475 }, function(self, args)
    timer12:Start(nil, args and args.destName)
    if args:IsPlayer() then spec4:Show() end
    if args:IsPlayer() then say5:Say() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 19659 }, function(self, args)
    spec7:Show(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 20475 }, function(self, args)
    timer12:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 19695 }, function(self, args)
    spec6:Show()
    warn1:Show()
    timer9:Start()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 19659 }, function(self, args)
    if args:IsSrcTypeHostile() then timer10:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 20478 }, function(self, args)
    warn3:Show()
    timer13:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 20475 }, function(self, args)
    timer11:Start()
end)
end)

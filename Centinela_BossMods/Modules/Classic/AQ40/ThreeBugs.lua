-- Centinela 6: AQ40_ThreeBugs (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/ThreeBugs.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_ThreeBugs", "AQ40", function()
local mod = C:NewMod("AQ40_ThreeBugs")
mod:SetInstance("AQ40", "templo")

local warn1 = mod:NewAnnounce("spell", 26580)
local warn2 = mod:NewAnnounce("spell", 25812, { default = false })
local warn3 = mod:NewAnnounce("cast", 25807)
local spec4 = mod:NewSpecial("interrupt", 25807)
local spec5 = mod:NewSpecial("move", 25786)
local timer6 = mod:NewTimer("cd", 20, 26580)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(12 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 26580 }, function(self, args)
    if args:IsSrcTypeHostile() and self:Throttle("warn1_Show", 3) then warn1:Show() end
    if args:IsSrcTypeHostile() and self:Throttle("timer6_Start", 3) then timer6:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 25812 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_START", { 25807 }, function(self, args)
    if args:IsSrcTypeHostile() then spec4:Show(args and args.sourceName) end
    if args:IsSrcTypeHostile() then warn3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 25786, 25989 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 3) then spec5:Show() end
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 25786, 25989 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 3) then spec5:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 25786, 25989 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 3) then spec5:Show() end
end)
end)

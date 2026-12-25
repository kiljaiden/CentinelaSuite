-- Centinela 6: HYJAL_Azgalor (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Hyjal/Azgalor.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HYJAL_Azgalor", "HYJAL", function()
local mod = C:NewMod("HYJAL_Azgalor")
mod:SetInstance("HYJAL", "horda")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("spell", 31344)
local warn2 = mod:NewAnnounce("target", 31347)
local spec3 = mod:NewSpecial("move", 31340)
local spec4 = mod:NewSpecial("you", 31347)
local timer5 = mod:NewTimer("target", 20, 31347)
local timer6 = mod:NewTimer("active", 5, 31344)
local timer7 = mod:NewTimer("cd", 18, 31344)

mod:On("SPELL_AURA_APPLIED", { 31340 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2.5) then spec3:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 31347 }, function(self, args)
    timer5:Start(nil, args and args.destName)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_CAST_SUCCESS", { 31344 }, function(self, args)
    warn1:Show()
    timer6:Start()
    timer7:Start()
end)
end)

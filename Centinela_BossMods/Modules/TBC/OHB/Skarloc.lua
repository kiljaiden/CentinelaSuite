-- Centinela 6: OHB_Skarloc (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_OldHillsbrad/Skarloc.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OHB_Skarloc", "OHB", function()
local mod = C:NewMod("OHB_Skarloc")
mod:SetInstance("OHB", "recorrido")

local warn1 = mod:NewAnnounce("target", 13005)
local spec2 = mod:NewSpecial("interrupt", 29427)
local spec3 = mod:NewSpecial("move", 38385)
local timer4 = mod:NewTimer("target", 6, 13005)

mod:On("SPELL_CAST_START", { 29427 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_AURA_APPLIED", { 13005 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 13005 }, function(self, args)
    timer4:Stop(args and args.destName)
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 38385 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2.5) then spec3:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 38385 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 2.5) then spec3:Show() end
end)
end)

-- Centinela 6: AZE_KazzakClassic (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/KazzakClassic.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_KazzakClassic", "AZE", function()
local mod = C:NewMod("AZE_KazzakClassic")
mod:SetInstance("AZE")

local warn1 = mod:NewAnnounce("target", 21056)
local warn2 = mod:NewAnnounce("spell", 21341)
local spec3 = mod:NewSpecial("you", 21056)

mod:On("SPELL_CAST_SUCCESS", { 21341 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_AURA_APPLIED", { 21056 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec3_Show", 5) then spec3:Show() end
    if not args:IsPlayer() and self:Throttle("warn1_Show", 5) then warn1:Show((args and args.destName)) end
end)
end)

-- Centinela 6: POS_Garfrost (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- PoS: Forgemaster Garfrost
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("POS_Garfrost", "POS", function()
local mod = C:NewMod("POS_Garfrost")
mod:SetInstance("POS", "minas")
local PERMAFROST  = { 68786, 70336 }
local DEEP_FREEZE = { 70381, 72930 }
local THROW       = 68788

local warnFreeze  = mod:NewAnnounce("target", 70381)
local warnThrow   = mod:NewAnnounce("cast", THROW)
local specFrost   = mod:NewSpecial("stack", 68786)
local timerFreeze = mod:NewTimer("target", 14, 70381)

mod:On("SPELL_AURA_APPLIED_DOSE", PERMAFROST, function(self, args)
    if args:IsPlayer() and (args.amount or 0) >= 9 and (args.amount % 3 == 0) then specFrost:Show(args.amount) end
end)
mod:On("SPELL_AURA_APPLIED", DEEP_FREEZE, function(self, args)
    warnFreeze:Show(args.destName)
    timerFreeze:Start(nil, args.destName)
end)
mod:On("SPELL_CAST_START", THROW, function(self) warnThrow:Show() end)
end)

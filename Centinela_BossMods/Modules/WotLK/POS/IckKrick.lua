-- Centinela 6: POS_IckKrick (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- PoS: Ick & Krick
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("POS_IckKrick", "POS", function()
local mod = C:NewMod("POS_IckKrick")
mod:SetInstance("POS", "minas")
local PURSUIT    = 68987
local POISON_NOVA = { 68989, 70434 }
local BARRAGE    = 69012
local TOXIC      = { 69024, 70436 }

local warnPursuit  = mod:NewAnnounce("target", PURSUIT)
local warnNova     = mod:NewAnnounce("cast", 68989)
local warnBarrage  = mod:NewAnnounce("cast", BARRAGE)
local specPursuit  = mod:NewSpecial("run", PURSUIT)
local specNova     = mod:NewSpecial("run", 68989)
local specBarrage  = mod:NewSpecial("move", BARRAGE)
local specToxic    = mod:NewSpecial("move", 69024)
local timerPursuit = mod:NewTimer("target", 12, PURSUIT)
local timerNova    = mod:NewTimer("cast", 5, 68989)
local timerBarrage = mod:NewTimer("active", 18, BARRAGE)

mod:On("SPELL_AURA_APPLIED", PURSUIT, function(self, args)
    warnPursuit:Show(args.destName)
    timerPursuit:Start(nil, args.destName)
    if args:IsPlayer() then specPursuit:Show() end
end)
mod:On("SPELL_CAST_START", POISON_NOVA, function(self)
    warnNova:Show(); specNova:Show(); timerNova:Start()
end)
mod:On("SPELL_CAST_START", BARRAGE, function(self)
    warnBarrage:Show(); specBarrage:Show(); timerBarrage:Start()
end)
mod:On("SPELL_AURA_APPLIED", TOXIC, function(self, args)
    if args:IsPlayer() then specToxic:Show() end
end)
end)

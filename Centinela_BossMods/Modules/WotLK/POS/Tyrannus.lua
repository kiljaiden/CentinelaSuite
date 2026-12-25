-- Centinela 6: POS_Tyrannus (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- PoS: Scourgelord Tyrannus
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("POS_Tyrannus", "POS", function()
local mod = C:NewMod("POS_Tyrannus")
mod:SetInstance("POS", "tyrannus")
local BRAND        = 69172
local MARK         = 69275
local UNHOLY_POWER = { 69167, 69629 }

local warnBrand   = mod:NewAnnounce("target", BRAND)
local warnMark    = mod:NewAnnounce("target", MARK)
local warnPower   = mod:NewAnnounce("spell", 69167)
local specMark    = mod:NewSpecial("run", MARK)
local specBrand   = mod:NewSpecial("you", BRAND)
local timerMark   = mod:NewTimer("target", 7, MARK)
local timerPower  = mod:NewTimer("active", 10, 69167)
local sayMark     = mod:NewSay(MARK)

mod:On("SPELL_AURA_APPLIED", BRAND, function(self, args)
    warnBrand:Show(args.destName)
    if args:IsPlayer() then specBrand:Show() end
end)
mod:On("SPELL_AURA_APPLIED", MARK, function(self, args)
    warnMark:Show(args.destName)
    timerMark:Start(nil, args.destName)
    if args:IsPlayer() then specMark:Show(); sayMark:Say() end
end)
mod:On("SPELL_CAST_START", UNHOLY_POWER, function(self)
    warnPower:Show(); timerPower:Start()
end)
end)

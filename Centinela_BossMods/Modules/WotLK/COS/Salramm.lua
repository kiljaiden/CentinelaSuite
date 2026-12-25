-- Centinela 6: COS_Salramm (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/OldStratholme/SalrammTheFleshCrafter.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("COS_Salramm", "COS", function()
local mod = C:NewMod("COS_Salramm")
mod:SetInstance("COS", "calles")

local warn1 = mod:NewAnnounce("target", 58845)
local warn2 = mod:NewAnnounce("target", 52709)
local warn3 = mod:NewAnnounce("spell", 52451)
local timer4 = mod:NewTimer("cd", 20, 52451)
local timer5 = mod:NewTimer("target", 30, 58845)

mod:On("SPELL_SUMMON", { 52451 }, function(self, args)
    warn3:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 58845 }, function(self, args)
    warn1:Show((args and args.destName))
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 52709 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 58845 }, function(self, args)
    timer5:Stop(args and args.destName)
end)
end)

-- Centinela 6: RAMP_Vazruden (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Hellfire_Ramp/Vazruden.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RAMP_Vazruden", "RAMP", function()
local mod = C:NewMod("RAMP_Vazruden")
mod:SetInstance("RAMP", "recorrido")

local warn1 = mod:NewAnnounce("target", 30689)
local spec2 = mod:NewSpecial("you", 30689)
local say3 = mod:NewSay(30689)
local timer4 = mod:NewTimer("target", 6, 30689)

mod:On("SPELL_AURA_APPLIED", { 30689 }, function(self, args)
    timer4:Start(nil, args and args.destName)
    if args:IsPlayer() then spec2:Show() end
    if args:IsPlayer() then say3:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 30689 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

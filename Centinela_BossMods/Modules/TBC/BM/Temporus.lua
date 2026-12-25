-- Centinela 6: BM_Temporus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_BlackMorass/Temporus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BM_Temporus", "BM", function()
local mod = C:NewMod("BM_Temporus")
mod:SetInstance("BM", "recorrido")

local spec1 = mod:NewSpecial("stop", 38592)
local spec2 = mod:NewSpecial("dispel", 31458)
local timer3 = mod:NewTimer("active", 6, 38592)
local timer4 = mod:NewTimer("target", 10, 31458)

mod:On("SPELL_AURA_APPLIED", { 31458 }, function(self, args)
    spec2:Show(args and args.destName)
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 38592 }, function(self, args)
    spec1:Show()
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 31458 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

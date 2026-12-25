-- Centinela 6: BF_Maker (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Hellfire_BloodFurnace/Maker.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BF_Maker", "BF", function()
local mod = C:NewMod("BF_Maker")
mod:SetInstance("BF", "recorrido")

local warn1 = mod:NewAnnounce("target", 30923)
local timer2 = mod:NewTimer("target", 10, 30923)

mod:On("SPELL_AURA_APPLIED", { 30923 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 30923 }, function(self, args)
    timer2:Stop(args and args.destName)
end)
end)

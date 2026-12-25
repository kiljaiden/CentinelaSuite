-- Centinela 6: VH_Moragg (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/VioletHold/Moragg.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VH_Moragg", "VH", function()
local mod = C:NewMod("VH_Moragg")
mod:SetInstance("VH", "celdas")

local warn1 = mod:NewAnnounce("target", 54396)
local timer2 = mod:NewTimer("target", 12, 54396)
local timer3 = mod:NewTimer("cd", 45, 54396)

mod:On("SPELL_AURA_APPLIED", { 54396 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
    timer3:Stop()
    timer3:Start()
end)
end)

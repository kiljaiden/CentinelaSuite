-- Centinela 6: COS_Meathook (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/OldStratholme/Meathook.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("COS_Meathook", "COS", function()
local mod = C:NewMod("COS_Meathook")
mod:SetInstance("COS", "calles")

local warn1 = mod:NewAnnounce("target", 52696)
local timer2 = mod:NewTimer("target", 5, 52696)
local timer3 = mod:NewTimer("cd", 15, 52696)

mod:On("SPELL_CAST_SUCCESS", { 52696, 58823 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
    timer3:Start()
end)
end)

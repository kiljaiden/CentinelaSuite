-- Centinela 6: HOL_Volkhan (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfLightning/Volkhan.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOL_Volkhan", "HOL", function()
local mod = C:NewMod("HOL_Volkhan")
mod:SetInstance("HOL", "forja")

local warn1 = mod:NewAnnounce("spell", 52237)
local timer2 = mod:NewTimer("cd", 30, 52237)

mod:On("SPELL_CAST_START", { 59529, 52237 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

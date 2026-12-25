-- Centinela 6: HOL_Bjarngrim (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfLightning/Bjarngrin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOL_Bjarngrim", "HOL", function()
local mod = C:NewMod("HOL_Bjarngrim")
mod:SetInstance("HOL", "forja")

local warn1 = mod:NewAnnounce("spell", 52027)
local spec2 = mod:NewSpecial("run", 52027)

mod:On("SPELL_CAST_START", { 52027, 52028 }, function(self, args)
    spec2:Show()
    warn1:Show()
end)
end)

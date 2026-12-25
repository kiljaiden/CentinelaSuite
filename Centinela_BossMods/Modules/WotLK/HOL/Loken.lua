-- Centinela 6: HOL_Loken (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfLightning/Loken.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOL_Loken", "HOL", function()
local mod = C:NewMod("HOL_Loken")
mod:SetInstance("HOL", "relampagos")

local warn1 = mod:NewAnnounce("spell", 52960)
local spec2 = mod:NewSpecial("run", 52960, { default = false })
local timer3 = mod:NewTimer("cd", 30, 52960)

mod:On("SPELL_CAST_START", { 52960, 59835 }, function(self, args)
    spec2:Show()
    warn1:Show()
    timer3:Start()
end)
end)

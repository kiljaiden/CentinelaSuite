-- Centinela 6: HOS_Krystallus (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfStone/Krystallus.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOS_Krystallus", "HOS", function()
local mod = C:NewMod("HOS_Krystallus")
mod:SetInstance("HOS", "galeria")

local warn1 = mod:NewAnnounce("spell", 50810)
local timer2 = mod:NewTimer("cd", 25, 50810)

mod:On("SPELL_CAST_SUCCESS", { 50833 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

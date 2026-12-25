-- Centinela 6: AK_Amanitar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AhnKahet/Amanitar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AK_Amanitar", "AK", function()
local mod = C:NewMod("AK_Amanitar")
mod:SetInstance("AK", "reino")

local warn1 = mod:NewAnnounce("spell", 57055)
local timer2 = mod:NewTimer("cd", 30, 57055)

mod:On("SPELL_CAST_START", { 57055 }, function(self, args)
    warn1:Show()
    timer2:Start()
end)
end)

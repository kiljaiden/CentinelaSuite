-- Centinela 6: SP_Mennu (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Slavepens/Mennu.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SP_Mennu", "SP", function()
local mod = C:NewMod("SP_Mennu")
mod:SetInstance("SP", "recorrido")

local warn1 = mod:NewAnnounce("spell", 31985)
local warn2 = mod:NewAnnounce("spell", 34980)
local spec3 = mod:NewSpecial("move", 31991, { default = false })

mod:On("SPELL_SUMMON", { 31991 }, function(self, args)
    spec3:Show()
end)

mod:On("SPELL_SUMMON", { 31985 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_SUMMON", { 34980 }, function(self, args)
    warn2:Show()
end)
end)

-- Centinela 6: SP_Rokmar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Coil_Slavepens/Rokmar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SP_Rokmar", "SP", function()
local mod = C:NewMod("SP_Rokmar")
mod:SetInstance("SP", "recorrido")

local warn1 = mod:NewAnnounce("spell", 34970)
local spec2 = mod:NewSpecial("spell", 38801, { default = C.RoleFilter("healer") })

mod:On("SPELL_AURA_APPLIED", { 31956, 38801 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 34970 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: AC_Maladaar (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_Crypts/Maladaar.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AC_Maladaar", "AC", function()
local mod = C:NewMod("AC_Maladaar")
mod:SetInstance("AC", "recorrido")

local warn1 = mod:NewAnnounce("target", 32346)
local warn2 = mod:NewAnnounce("spell", 32424)

mod:On("SPELL_CAST_START", { 32424 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 32346 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

-- Centinela 6: SETH_Ikiss (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_SethekkHalls/Ikiss.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SETH_Ikiss", "SETH", function()
local mod = C:NewMod("SETH_Ikiss")
mod:SetInstance("SETH", "recorrido")

local warn1 = mod:NewAnnounce("target", 38245)
local spec2 = mod:NewSpecial("spell", 38197)
local timer3 = mod:NewTimer("cast", 5, 38197)

mod:On("SPELL_CAST_START", { 38197, 40425 }, function(self, args)
    spec2:Show()
    timer3:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 38245, 43309 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

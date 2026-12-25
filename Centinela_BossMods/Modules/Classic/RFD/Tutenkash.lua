-- Centinela 6: RFD_Tutenkash (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/Tutenkash.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_Tutenkash", "RFD", function()
local mod = C:NewMod("RFD_Tutenkash")
mod:SetInstance("RFD", "tramo1")

local warn1 = mod:NewAnnounce("target", 12255)
local warn2 = mod:NewAnnounce("spell", 12252)

mod:On("SPELL_CAST_SUCCESS", { 12252 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 12255 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

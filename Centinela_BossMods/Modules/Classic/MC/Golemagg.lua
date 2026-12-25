-- Centinela 6: MC_Golemagg (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Golemagg.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Golemagg", "MC", function()
local mod = C:NewMod("MC_Golemagg")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 20553)

mod:On("SPELL_AURA_APPLIED", { 20553 }, function(self, args)
    warn1:Show()
end)
end)

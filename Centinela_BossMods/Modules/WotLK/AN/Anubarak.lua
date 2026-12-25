-- Centinela 6: AN_Anubarak (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AzjolNerub/Anubarak.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AN_Anubarak", "AN", function()
local mod = C:NewMod("AN_Anubarak")
mod:SetInstance("AN", "profundidades")

local warn1 = mod:NewAnnounce("spell", 53472)

mod:On("SPELL_CAST_START", { 53472, 59433 }, function(self, args)
    warn1:Show()
end)
end)

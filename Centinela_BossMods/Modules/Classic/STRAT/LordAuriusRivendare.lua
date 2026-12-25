-- Centinela 6: STRAT_LordAuriusRivendare (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Stratholme/LordAuriusRivendare.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STRAT_LordAuriusRivendare", "STRAT", function()
local mod = C:NewMod("STRAT_LordAuriusRivendare")
mod:SetInstance("STRAT", "muerta")

local warn1 = mod:NewAnnounce("spell", 17473)
local timer2 = mod:NewTimer("next", 12, 17471)

mod:On("SPELL_SUMMON", { 17480 }, function(self, args)
    if self:Throttle("warn1_Show", 5) then warn1:Show() end
    if self:Throttle("timer2_Start", 5) then timer2:Start() end
end)
end)

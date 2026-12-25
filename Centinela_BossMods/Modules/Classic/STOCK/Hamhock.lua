-- Centinela 6: STOCK_Hamhock (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/StormwindStockaid/Hamhock.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STOCK_Hamhock", "STOCK", function()
local mod = C:NewMod("STOCK_Hamhock")
mod:SetInstance("STOCK", "tramo1")

local warn1 = mod:NewAnnounce("target", 6742)

mod:On("SPELL_AURA_APPLIED", { 6742 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

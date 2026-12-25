-- Centinela 6: STOCK_BazilThredd (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/StormwindStockaid/BazilThredd.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("STOCK_BazilThredd", "STOCK", function()
local mod = C:NewMod("STOCK_BazilThredd")
mod:SetInstance("STOCK", "tramo2")

local warn1 = mod:NewAnnounce("spell", 7964)
local timer2 = mod:NewTimer("cd", 15.8, 7964)

function mod:OnCombatStart(delay)
    local args = nil
    timer2:Start(8 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 7964 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
    if args:IsSrcTypeHostile() then timer2:Start() end
end)
end)

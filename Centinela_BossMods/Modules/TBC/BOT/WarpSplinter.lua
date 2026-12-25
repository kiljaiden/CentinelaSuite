-- Centinela 6: BOT_WarpSplinter (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Botanica/WarpSplinter.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BOT_WarpSplinter", "BOT", function()
local mod = C:NewMod("BOT_WarpSplinter")
mod:SetInstance("BOT", "tramo2")

local warn1 = mod:NewAnnounce("spell", 34727)
local warn2 = mod:NewAnnounce("spell", 34716)
local timer3 = mod:NewTimer("next", 45, 34727)
local timer4 = mod:NewTimer("active", 5, 34716)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(15 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 34716 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_SUMMON", { 34727 }, function(self, args)
    warn1:Show()
    timer3:Start()
end)
end)

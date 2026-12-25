-- Centinela 6: BOT_Laj (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Botanica/Laj.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BOT_Laj", "BOT", function()
local mod = C:NewMod("BOT_Laj")
mod:SetInstance("BOT", "tramo2")

local warn1 = mod:NewAnnounce("target", 34697)
local timer2 = mod:NewTimer("target", 18, 34697)

mod:On("SPELL_AURA_APPLIED", { 34697 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 34697 }, function(self, args)
    timer2:Stop(args and args.destName)
end)
end)

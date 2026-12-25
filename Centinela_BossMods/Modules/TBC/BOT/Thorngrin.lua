-- Centinela 6: BOT_Thorngrin (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Botanica/Thorngrin.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BOT_Thorngrin", "BOT", function()
local mod = C:NewMod("BOT_Thorngrin")
mod:SetInstance("BOT", "tramo1")

local warn1 = mod:NewAnnounce("target", 34661)
local warn2 = mod:NewAnnounce("spell", 34670, { default = C.RoleFilter("healer", "tank") })
local timer3 = mod:NewTimer("target", 8, 34661)
local timer4 = mod:NewTimer("active", 10, 34670, { default = C.RoleFilter("healer", "tank") })

mod:On("SPELL_AURA_APPLIED", { 34661 }, function(self, args)
    warn1:Show((args and args.destName))
    timer3:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 34670 }, function(self, args)
    warn2:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 34661 }, function(self, args)
    timer3:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 34670 }, function(self, args)
    timer4:Stop()
end)
end)

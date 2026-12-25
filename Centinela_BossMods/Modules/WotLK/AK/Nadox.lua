-- Centinela 6: AK_Nadox (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/AhnKahet/Nadox.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AK_Nadox", "AK", function()
local mod = C:NewMod("AK_Nadox")
mod:SetInstance("AK", "reino")

local warn1 = mod:NewAnnounce("target", 56130, { default = C.RoleFilter("healer") })
local timer2 = mod:NewTimer("target", 30, 56130, { default = C.RoleFilter("healer") })

mod:On("SPELL_AURA_APPLIED", { 56130, 59467 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 56130, 59467 }, function(self, args)
    timer2:Stop()
end)
end)

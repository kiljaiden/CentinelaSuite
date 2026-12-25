-- Centinela 6: OCC_Varos (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/TheOculus/VarosCloudstrider.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OCC_Varos", "OCC", function()
local mod = C:NewMod("OCC_Varos")
mod:SetInstance("OCC", "anillos")

local warn1 = mod:NewAnnounce("target", 51054)
local timer2 = mod:NewTimer("target", 30, 51054, { default = C.RoleFilter("healer") })

mod:On("SPELL_AURA_APPLIED", { 51054, 59371 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 51054, 59371 }, function(self, args)
    timer2:Stop(args and args.destName)
end)
end)

-- Centinela 6: OHB_Drake (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/CoT_OldHillsbrad/Drake.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OHB_Drake", "OHB", function()
local mod = C:NewMod("OHB_Drake")
mod:SetInstance("OHB", "recorrido")

local warn1 = mod:NewAnnounce("target", 33792)
local warn2 = mod:NewAnnounce("target", 31911, { default = C.RoleFilter("tank", "healer") })
local spec3 = mod:NewSpecial("run", 31909)
local timer4 = mod:NewTimer("target", 6, 33792)

mod:On("SPELL_CAST_SUCCESS", { 31909, 21910 }, function(self, args)
    spec3:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 33792 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 31911 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 33792 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

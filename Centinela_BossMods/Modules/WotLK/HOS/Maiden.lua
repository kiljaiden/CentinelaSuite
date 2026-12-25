-- Centinela 6: HOS_Maiden (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/HallsOfStone/MaidenOfGrief.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HOS_Maiden", "HOS", function()
local mod = C:NewMod("HOS_Maiden")
mod:SetInstance("HOS", "galeria")

local warn1 = mod:NewAnnounce("target", 50761, { default = C.RoleFilter("healer") })
local warn2 = mod:NewAnnounce("spell", 50752)
local spec3 = mod:NewSpecial("move", 50760)
local timer4 = mod:NewTimer("target", 10, 50761, { default = C.RoleFilter("healer") })
local timer5 = mod:NewTimer("active", 6, 50760)
local timer6 = mod:NewTimer("cd", 20, 50752)
local timer7 = mod:NewTimer("cd", 30, 50760)

mod:On("SPELL_CAST_START", { 50760, 59726 }, function(self, args)
    spec3:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 50760, 59726 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 50752, 59772 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 50761, 59727 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 50761, 59727 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

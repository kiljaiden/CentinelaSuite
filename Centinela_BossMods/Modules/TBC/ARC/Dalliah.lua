-- Centinela 6: ARC_Dalliah (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Arcatraz/Dalliah.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ARC_Dalliah", "ARC", function()
local mod = C:NewMod("ARC_Dalliah")
mod:SetInstance("ARC", "tramo1")

local warn1 = mod:NewAnnounce("target", 39009, { default = C.RoleFilter("healer") })
local spec2 = mod:NewSpecial("run", 36175)
local spec3 = mod:NewSpecial("interrupt", 39013)
local timer4 = mod:NewTimer("target", 10, 39009, { default = C.RoleFilter("healer") })

mod:On("SPELL_CAST_START", { 39013, 36144 }, function(self, args)
    spec3:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 36175, 36142 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 39009, 36173 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 39009, 36173 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

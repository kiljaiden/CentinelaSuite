-- Centinela 6: ARC_Zereketh (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/TK_Arcatraz/Zereketh.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ARC_Zereketh", "ARC", function()
local mod = C:NewMod("ARC_Zereketh")
mod:SetInstance("ARC", "tramo1")

local warn1 = mod:NewAnnounce("spell", 36119)
local spec2 = mod:NewSpecial("spell", 39005)
local spec3 = mod:NewSpecial("dispel", 39367, { default = C.RoleFilter("healer") })
local timer4 = mod:NewTimer("target", 18, 39367, { default = C.RoleFilter("healer") })

mod:On("SPELL_CAST_START", { 36127, 39005 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 36119, 30533 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 39367, 32863 }, function(self, args)
    spec3:Show(args and args.destName)
    timer4:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 39367, 32863 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

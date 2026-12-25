-- Centinela 6: GNOMER_Electrocutioner6000 (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Gnomeregan/Electrocutioner6000.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("GNOMER_Electrocutioner6000", "GNOMER", function()
local mod = C:NewMod("GNOMER_Electrocutioner6000")
mod:SetInstance("GNOMER", "tramo1")

local warn1 = mod:NewAnnounce("spell", 11084, { default = C.RoleFilter("tank", "healer") })
local spec2 = mod:NewSpecial("interrupt", 11082)
local spec3 = mod:NewSpecial("interrupt", 11085)

mod:On("SPELL_CAST_START", { 11082 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 11085 }, function(self, args)
    spec3:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 11084 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: RFD_AmnennartheColdbringer (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/RazorfenDowns/AmnennartheColdbringer.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RFD_AmnennartheColdbringer", "RFD", function()
local mod = C:NewMod("RFD_AmnennartheColdbringer")
mod:SetInstance("RFD", "tramo2")

local warn1 = mod:NewAnnounce("spell", 13009)
local spec2 = mod:NewSpecial("interrupt", 12675)
local spec3 = mod:NewSpecial("switch", 13322, { default = C.RoleFilter("tank", "dps") })

mod:On("SPELL_CAST_START", { 12675 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 13009 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 12642 }, function(self, args)
    spec3:Show()
end)
end)

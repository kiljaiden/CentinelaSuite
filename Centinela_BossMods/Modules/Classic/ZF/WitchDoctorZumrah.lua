-- Centinela 6: ZF_WitchDoctorZumrah (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/WitchDoctorZumrah.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_WitchDoctorZumrah", "ZF", function()
local mod = C:NewMod("ZF_WitchDoctorZumrah")
mod:SetInstance("ZF", "tramo2")

local warn1 = mod:NewAnnounce("spell", 11086)
local spec2 = mod:NewSpecial("interrupt", 12491)
local spec3 = mod:NewSpecial("interrupt", 15245)

mod:On("SPELL_CAST_START", { 12491 }, function(self, args)
    if args:IsSrcTypeHostile() then spec2:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 15245 }, function(self, args)
    if args:IsSrcTypeHostile() then spec3:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 11086 }, function(self, args)
    warn1:Show()
end)
end)

-- Centinela 6: ZF_Antusul (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/ZulFarrak/Antusul.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZF_Antusul", "ZF", function()
local mod = C:NewMod("ZF_Antusul")
mod:SetInstance("ZF", "tramo1")

local warn1 = mod:NewAnnounce("spell", 8376)
local warn2 = mod:NewAnnounce("spell", 4971)
local spec3 = mod:NewSpecial("interrupt", 11895)
local spec4 = mod:NewSpecial("interrupt", 15982)
local spec5 = mod:NewSpecial("switch", 11894, { default = C.RoleFilter("dps") })

mod:On("SPELL_CAST_START", { 11895 }, function(self, args)
    spec3:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 15982 }, function(self, args)
    if args:IsSrcTypeHostile() then spec4:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 8376 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)

mod:On("SPELL_CAST_START", { 4971 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 11894 }, function(self, args)
    spec5:Show()
end)
end)

-- Centinela 6: MGT_Delrissa (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/MagistersTerrace/Delrissa.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MGT_Delrissa", "MGT", function()
local mod = C:NewMod("MGT_Delrissa")
mod:SetInstance("MGT", "tramo2")

local warn1 = mod:NewAnnounce("spell", 27621, { default = false })
local warn2 = mod:NewAnnounce("spell", 46195)
local warn3 = mod:NewAnnounce("target", 46192, { default = false })
local warn4 = mod:NewAnnounce("target", 44141, { default = false })
local warn5 = mod:NewAnnounce("target", 13323)
local spec6 = mod:NewSpecial("interrupt", 17843)
local spec7 = mod:NewSpecial("interrupt", 46181)
local spec8 = mod:NewSpecial("dispel", 44175)

mod:On("SPELL_CAST_START", { 17843 }, function(self, args)
    spec6:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 44256, 46181 }, function(self, args)
    spec7:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_SUCCESS", { 27621 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 44178, 46195 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 13323 }, function(self, args)
    warn5:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 44141 }, function(self, args)
    warn4:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 44175, 44291, 46193 }, function(self, args)
    spec8:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 44174, 46192 }, function(self, args)
    warn3:Show((args and args.destName))
end)
end)

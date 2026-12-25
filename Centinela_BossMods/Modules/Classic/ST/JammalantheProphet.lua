-- Centinela 6: ST_JammalantheProphet (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/SunkenTemple/JammalantheProphet.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ST_JammalantheProphet", "ST", function()
local mod = C:NewMod("ST_JammalantheProphet")
mod:SetInstance("ST", "tramo1")

local warn1 = mod:NewAnnounce("cast", 12492)
local warn2 = mod:NewAnnounce("spell", 8376)
local warn3 = mod:NewAnnounce("cast", 12468)
local warn4 = mod:NewAnnounce("target", 12479)
local warn5 = mod:NewAnnounce("target", 12493)
local warn6 = mod:NewAnnounce("target", 11639)
local spec7 = mod:NewSpecial("you", 12479)
local say8 = mod:NewSay(12479)
local spec9 = mod:NewSpecial("interrupt", 12471)

mod:On("SPELL_CAST_START", { 12492 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
end)

mod:On("SPELL_CAST_START", { 12468 }, function(self, args)
    if args:IsSrcTypeHostile() then warn3:Show() end
end)

mod:On("SPELL_CAST_START", { 8376 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
end)

mod:On("SPELL_CAST_START", { 12471 }, function(self, args)
    if args:IsSrcTypeHostile() then spec9:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 12479 }, function(self, args)
    if args:IsPlayer() then spec7:Show() end
    if args:IsPlayer() then say8:Say() end
    if not args:IsPlayer() then warn4:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 11639 }, function(self, args)
    warn6:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 12493 }, function(self, args)
    warn5:Show((args and args.destName))
end)
end)

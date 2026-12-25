-- Centinela 6: ULDA_Grimlok (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/Grimlok.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_Grimlok", "ULDA", function()
local mod = C:NewMod("ULDA_Grimlok")
mod:SetInstance("ULDA", "tramo2")

local warn1 = mod:NewAnnounce("target", 6742)
local warn2 = mod:NewAnnounce("target", 9906)
local warn3 = mod:NewAnnounce("target", 3636)
local spec4 = mod:NewSpecial("interrupt", 8292)
local spec5 = mod:NewSpecial("interrupt", 12167, { default = false })

mod:On("SPELL_CAST_START", { 8292 }, function(self, args)
    if args:IsSrcTypeHostile() then spec4:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_START", { 12167 }, function(self, args)
    if args:IsSrcTypeHostile() then spec5:Show(args and args.sourceName) end
end)

mod:On("SPELL_AURA_APPLIED", { 6742 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 9906 }, function(self, args)
    warn2:Show((args and args.destName))
end)

mod:On("SPELL_AURA_APPLIED", { 3636 }, function(self, args)
    warn3:Show((args and args.destName))
end)
end)

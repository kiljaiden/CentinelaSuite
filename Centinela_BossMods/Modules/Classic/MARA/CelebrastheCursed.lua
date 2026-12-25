-- Centinela 6: MARA_CelebrastheCursed (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/CelebrastheCursed.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_CelebrastheCursed", "MARA", function()
local mod = C:NewMod("MARA_CelebrastheCursed")
mod:SetInstance("MARA", "tramo1")

local warn1 = mod:NewAnnounce("target", 12747)
local warn2 = mod:NewAnnounce("spell", 21968, { default = false })
local spec3 = mod:NewSpecial("interrupt", 21807)

mod:On("SPELL_CAST_START", { 21807 }, function(self, args)
    if args:IsSrcTypeHostile() then spec3:Show(args and args.sourceName) end
end)

mod:On("SPELL_CAST_SUCCESS", { 21968 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 12747 }, function(self, args)
    warn1:Show((args and args.destName))
end)
end)

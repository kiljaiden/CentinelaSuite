-- Centinela 6: ULDA_GalgannFirehammer (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Uldaman/GalgannFirehammer.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULDA_GalgannFirehammer", "ULDA", function()
local mod = C:NewMod("ULDA_GalgannFirehammer")
mod:SetInstance("ULDA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 11969)
local spec2 = mod:NewSpecial("interrupt", 6725)
local spec3 = mod:NewSpecial("interrupt", 3356)

mod:On("SPELL_CAST_START", { 6725 }, function(self, args)
    spec2:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 3356 }, function(self, args)
    spec3:Show(args and args.sourceName)
end)

mod:On("SPELL_CAST_START", { 11969 }, function(self, args)
    warn1:Show()
end)
end)

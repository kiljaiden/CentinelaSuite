-- Centinela 6: BWL_Nefarian (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Nefarian.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Nefarian", "BWL", function()
local mod = C:NewMod("BWL_Nefarian")
mod:SetInstance("BWL", "nefarian")

local warn1 = mod:NewAnnounce("cast", 22539)
local warn2 = mod:NewAnnounce("cast", 22686)
local spec3 = mod:NewSpecial("spell", 22667)
local spec4 = mod:NewSpecial("dispel", 22687)
local timer5 = mod:NewTimer("cd", 26.7, 22686)

mod:On("SPELL_CAST_START", { 22539 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_START", { 22686 }, function(self, args)
    warn2:Show()
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 22687 }, function(self, args)
    spec4:Show(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED", { 22667 }, function(self, args)
    spec3:Show()
end)
end)

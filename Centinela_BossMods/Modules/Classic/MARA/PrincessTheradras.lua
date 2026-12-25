-- Centinela 6: MARA_PrincessTheradras (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-Classic/Maraudon/PrincessTheradras.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MARA_PrincessTheradras", "MARA", function()
local mod = C:NewMod("MARA_PrincessTheradras")
mod:SetInstance("MARA", "tramo2")

local warn1 = mod:NewAnnounce("spell", 21869)
local warn2 = mod:NewAnnounce("spell", 21832)
local warn3 = mod:NewAnnounce("spell", 21909)
local spec4 = mod:NewSpecial("run", 21909)
local timer5 = mod:NewTimer("cd", 26.8, 21869)
local timer6 = mod:NewTimer("cd", 21.9, 21909)

function mod:OnCombatStart(delay)
    local args = nil
    timer5:Start(7 - delay)
    timer6:Start(8 - delay)
end

mod:On("SPELL_CAST_START", { 21832 }, function(self, args)
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 21869 }, function(self, args)
    warn1:Show()
    timer5:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 21909 }, function(self, args)
    spec4:Show()
    warn3:Show()
    timer6:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 21869 }, function(self, args)
    warn1:Show()
end)
end)

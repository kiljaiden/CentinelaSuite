-- Centinela 6: HYJAL_Archimonde (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Hyjal/Archimonde.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("HYJAL_Archimonde", "HYJAL", function()
local mod = C:NewMod("HYJAL_Archimonde")
mod:SetInstance("HYJAL", "cima")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 31972)
local warn2 = mod:NewAnnounce("spell", 31970)
local timer3 = mod:NewTimer("cd", 41, 31970)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(40 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 31972 }, function(self, args)
    warn1:Show((args and args.destName))
end)

mod:On("SPELL_CAST_START", { 31970 }, function(self, args)
    warn2:Show()
    timer3:Start()
end)
end)

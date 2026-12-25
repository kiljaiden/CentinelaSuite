-- Centinela 6: ZA_Akilzon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-ZulAman/Akil'zon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ZA_Akilzon", "ZA", function()
local mod = C:NewMod("ZA_Akilzon")
mod:SetInstance("ZA", "avatares")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 43648)
local warn2 = mod:NewAnnounce("soon", 43648)
local spec3 = mod:NewSpecial("spell", 43648)
local timer4 = mod:NewTimer("cast", 8, 43648)
local timer5 = mod:NewTimer("cd", 48.3, 43648)

function mod:OnCombatStart(delay)
    local args = nil
    warn2:Schedule(43)
    timer5:Start(48)
end

mod:On("SPELL_AURA_APPLIED", { 43648 }, function(self, args)
    warn1:Show((args and args.destName))
    spec3:Show()
    timer4:Start()
    warn2:Schedule(43)
    timer5:Start()
end)
end)

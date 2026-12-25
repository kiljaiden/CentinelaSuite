-- Centinela 6: KARA_MaidenOfVirtue (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Karazhan/MaidenOfVirtue.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("KARA_MaidenOfVirtue", "KARA", function()
local mod = C:NewMod("KARA_MaidenOfVirtue")
mod:SetInstance("KARA", "establos")

local warn1 = mod:NewAnnounce("spell", 29511)
local warn2 = mod:NewAnnounce("target", 29522)
local timer3 = mod:NewTimer("active", 12.6, 29511)
local timer4 = mod:NewTimer("next", 33, 29511)
local timer5 = mod:NewTimer("target", 12, 29522)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(33 - delay)
end

mod:On("SPELL_CAST_START", { 29511 }, function(self, args)
    warn1:Show()
    timer3:Start()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 29522 }, function(self, args)
    warn2:Show((args and args.destName))
    timer5:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 29522 }, function(self, args)
    timer5:Stop(args and args.destName)
end)
end)

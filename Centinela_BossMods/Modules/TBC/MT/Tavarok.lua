-- Centinela 6: MT_Tavarok (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-BC/Auct_Tombs/Tavarok.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MT_Tavarok", "MT", function()
local mod = C:NewMod("MT_Tavarok")
mod:SetInstance("MT", "tramo1")

local warn1 = mod:NewAnnounce("target", 32361)
local spec2 = mod:NewSpecial("spell", 33919)
local timer3 = mod:NewTimer("cd", 17.8, 32361)
local timer4 = mod:NewTimer("target", 5, 32361)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start()
end

mod:On("SPELL_CAST_START", { 33919 }, function(self, args)
    spec2:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 32361 }, function(self, args)
    warn1:Show((args and args.destName))
    timer4:Start(nil, args and args.destName)
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 32361 }, function(self, args)
    timer4:Stop(args and args.destName)
end)
end)

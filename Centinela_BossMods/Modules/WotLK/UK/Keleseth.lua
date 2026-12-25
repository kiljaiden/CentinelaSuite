-- Centinela 6: UK_Keleseth (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Party-WotLK/UtgardeKeep/Keleseth.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("UK_Keleseth", "UK", function()
local mod = C:NewMod("UK_Keleseth")
mod:SetInstance("UK", "forjas")

local warn1 = mod:NewAnnounce("target", 48400)
local timer2 = mod:NewTimer("target", 10, 48400)
local timer3 = mod:NewTimer("cd", 17, 48400)

function mod:OnCombatStart(delay)
    local args = nil
    timer3:Start(17)
end

mod:On("SPELL_AURA_APPLIED", { 48400 }, function(self, args)
    warn1:Show((args and args.destName))
    timer2:Start(nil, args and args.destName)
    timer3:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 48400 }, function(self, args)
    timer2:Stop()
end)
end)

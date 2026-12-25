-- Centinela 6: BWL_Broodlord (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Broodlord.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Broodlord", "BWL", function()
local mod = C:NewMod("BWL_Broodlord")
mod:SetInstance("BWL", "criadero")

local warn1 = mod:NewAnnounce("spell", 23331)
local warn2 = mod:NewAnnounce("spell", 18670)
local warn3 = mod:NewAnnounce("target", 24573, { default = C.RoleFilter("tank", "healer") })
local timer4 = mod:NewTimer("cd", 20, 23331)
local timer5 = mod:NewTimer("cd", 21.68, 18670)
local timer6 = mod:NewTimer("target", 5, 24573, { default = C.RoleFilter("tank", "healer") })

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(20 - delay)
    timer5:Start(26.83 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 23331 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
    if args:IsSrcTypeHostile() then timer4:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 18670 }, function(self, args)
    warn2:Show()
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24573 }, function(self, args)
    warn3:Show((args and args.destName))
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 24573 }, function(self, args)
    timer6:Stop(args and args.destName)
end)
end)

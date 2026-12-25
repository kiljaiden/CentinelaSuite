-- Centinela 6: MC_Gehennas (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Gehennas.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Gehennas", "MC", function()
local mod = C:NewMod("MC_Gehennas")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19717, { default = false })
local warn2 = mod:NewAnnounce("spell", 19716)
local warn3 = mod:NewAnnounce("target", 20277, { default = false })
local spec4 = mod:NewSpecial("move", 19717)
local timer5 = mod:NewTimer("cd", 6, 19717, { default = false })
local timer6 = mod:NewTimer("cd", 26.7, 19716)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(6 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 19716 }, function(self, args)
    if args:IsSrcTypeHostile() then warn2:Show() end
    if args:IsSrcTypeHostile() then timer6:Start() end
end)

mod:On("SPELL_CAST_SUCCESS", { 19717 }, function(self, args)
    if args:IsSrcTypeHostile() then warn1:Show() end
    if args:IsSrcTypeHostile() then timer5:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 20277 }, function(self, args)
    warn3:CombinedShow(0.3, args and args.destName)
end)

mod:On("SPELL_PERIODIC_DAMAGE", { 19717 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2.5) then spec4:Show() end
end)

mod:On("SPELL_PERIODIC_MISSED", { 19717 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec4_Show", 2.5) then spec4:Show() end
end)
end)

-- Centinela 6: AQ40_TwinEmps (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-AQ40/TwinEmps.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AQ40_TwinEmps", "AQ40", function()
local mod = C:NewMod("AQ40_TwinEmps")
mod:SetInstance("AQ40", "emperadores")
mod:SetBerserk(900)

local warn1 = mod:NewAnnounce("target", 26613, { default = C.RoleFilter("tank", "healer") })
local warn2 = mod:NewAnnounce("spell", 800)
local warn3 = mod:NewAnnounce("spell", 802, { default = false })
local spec4 = mod:NewSpecial("spell", 26613)
local spec5 = mod:NewSpecial("move", 26607)
local timer6 = mod:NewTimer("cd", 30, 800)
local timer7 = mod:NewTimer("cd", 4.9, 804, { default = false })
local timer8 = mod:NewTimer("cd", 11, 802, { default = false })

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(30 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 799, 800 }, function(self, args)
    if self:Throttle("warn2_Show", 5) then warn2:Show() end
    if self:Throttle("timer6_Start", 5) then timer6:Start() end
end)

mod:On("SPELL_AURA_APPLIED", { 26613 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 26607 }, function(self, args)
    if args:IsPlayer() and args:IsSrcTypeHostile() then spec5:Show() end
end)

mod:On("SPELL_CAST_SUCCESS", { 802 }, function(self, args)
    warn3:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 804 }, function(self, args)
    timer7:Start()
end)
end)

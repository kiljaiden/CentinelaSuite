-- Centinela 6: MC_Shazzrah (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-MC/Shazzrah.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("MC_Shazzrah", "MC", function()
local mod = C:NewMod("MC_Shazzrah")
mod:SetInstance("MC", "nucleo")

local warn1 = mod:NewAnnounce("spell", 19713)
local warn2 = mod:NewAnnounce("target", 19714, { default = false })
local warn3 = mod:NewAnnounce("spell", 19715)
local spec4 = mod:NewSpecial("dispel", 19714, { default = false })
local spec5 = mod:NewSpecial("taunt", 23138, { default = C.RoleFilter("tank") })
local timer6 = mod:NewTimer("cd", 22, 19713)
local timer7 = mod:NewTimer("active", 30, 19714, { default = false })
local timer8 = mod:NewTimer("cd", 41.3, 23138, { default = C.RoleFilter("tank") })
local timer9 = mod:NewTimer("cd", 15, 19715)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(6 - delay)
    timer9:Start(9.6 - delay)
    timer8:Start(30 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 19714 }, function(self, args)
    spec4:Show(args and args.destName)
    warn2:Show((args and args.destName))
    timer7:Start()
end)

mod:On("SPELL_AURA_REMOVED", { 19714 }, function(self, args)
    timer7:Stop()
end)

mod:On("SPELL_CAST_SUCCESS", { 19713 }, function(self, args)
    warn1:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 19715 }, function(self, args)
    warn3:Show()
    timer9:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 23138 }, function(self, args)
    spec5:Show(args and args.destName)
    timer8:Start()
end)
end)

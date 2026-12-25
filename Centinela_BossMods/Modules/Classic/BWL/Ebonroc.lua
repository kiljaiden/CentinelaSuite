-- Centinela 6: BWL_Ebonroc (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BWL/Ebonroc.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BWL_Ebonroc", "BWL", function()
local mod = C:NewMod("BWL_Ebonroc")
mod:SetInstance("BWL", "dracos")

local warn1 = mod:NewAnnounce("cast", 23339)
local warn2 = mod:NewAnnounce("cast", 22539)
local warn3 = mod:NewAnnounce("target", 23340, { default = C.RoleFilter("tank", "healer") })
local spec4 = mod:NewSpecial("you", 23340)
local spec5 = mod:NewSpecial("taunt", 23340)
local timer6 = mod:NewTimer("next", 30, 23339)
local timer7 = mod:NewTimer("next", 20, 22539, { default = false })
local timer8 = mod:NewTimer("target", 8, 23340, { default = C.RoleFilter("tank", "healer") })

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(20 - delay)
    timer6:Start(30 - delay)
end

mod:On("SPELL_CAST_START", { 23339 }, function(self, args)
    warn1:Show()
    timer6:Start()
end)

mod:On("SPELL_CAST_START", { 22539 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 23340 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then spec5:Show(args and args.destName) end
    if not args:IsPlayer() then warn3:Show((args and args.destName)) end
    timer8:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 23340 }, function(self, args)
    timer8:Stop(args and args.destName)
end)
end)

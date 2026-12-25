-- Centinela 6: BT_TeronGorefiend (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-BlackTemple/TeronGorefiend.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("BT_TeronGorefiend", "BT", function()
local mod = C:NewMod("BT_TeronGorefiend")
mod:SetInstance("BT", "santuario")
mod:SetBerserk(300)

local warn1 = mod:NewAnnounce("spell", 40239)
local warn2 = mod:NewAnnounce("target", 40251)
local spec3 = mod:NewSpecial("you", 40251)
local spec4 = mod:NewSpecial("run", 40251)
local timer5 = mod:NewTimer("active", 15, 40243, { default = C.RoleFilter("healer") })
local timer6 = mod:NewTimer("cd", 32, 40251)
local timer7 = mod:NewTimer("target", 55, 40251)

function mod:OnCombatStart(delay)
    local args = nil
    timer6:Start(11.1 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 40243 }, function(self, args)
    timer5:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 40251 }, function(self, args)
    timer7:Start(nil, args and args.destName)
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then spec4:Schedule(50) end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_REMOVED", { 40251 }, function(self, args)
    timer7:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_SUCCESS", { 40239 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 40251 }, function(self, args)
    timer6:Start()
end)
end)

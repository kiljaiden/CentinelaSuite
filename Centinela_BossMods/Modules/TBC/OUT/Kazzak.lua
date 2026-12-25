-- Centinela 6: OUT_Kazzak (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Outland/Kazzak.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("OUT_Kazzak", "OUT", function()
local mod = C:NewMod("OUT_Kazzak")
mod:SetInstance("OUT")

local warn1 = mod:NewAnnounce("spell", 32964)
local warn2 = mod:NewAnnounce("target", 32960)
local warn3 = mod:NewAnnounce("target", 21063)
local spec4 = mod:NewSpecial("you", 32960)
local spec5 = mod:NewSpecial("dispel", 21063, { default = C.RoleFilter("healer") })
local timer6 = mod:NewTimer("active", 10, 32964)
local timer7 = mod:NewTimer("cd", 60, 32964)
local timer8 = mod:NewTimer("target", 10, 32960)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start(60 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 32960 }, function(self, args)
    timer8:Start(nil, args and args.destName)
    if args:IsPlayer() then spec4:Show() end
    if not args:IsPlayer() then warn2:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 32964 }, function(self, args)
    warn1:Show()
    timer6:Start()
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 21063 }, function(self, args)
    spec5:Show(args and args.destName)
    warn3:Show((args and args.destName))
end)

mod:On("SPELL_AURA_REMOVED", { 32960 }, function(self, args)
    timer8:Stop(args and args.destName)
end)
end)

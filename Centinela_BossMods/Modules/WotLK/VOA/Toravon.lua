-- Centinela 6: VOA_Toravon (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-VoA/Toravon.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("VOA_Toravon", "VOA", function()
local mod = C:NewMod("VOA_Toravon")
mod:SetInstance("VOA", "camara")

local warn1 = mod:NewAnnounce("spell", 72090)
local warn2 = mod:NewAnnounce("spell", 72034)
local warn3 = mod:NewAnnounce("spell", 72091)
local warn4 = mod:NewAnnounce("stack", 72004, { default = C.RoleFilter("tank", "healer") })
local timer5 = mod:NewTimer("cd", 4, 72004, { default = C.RoleFilter("tank") })
local timer6 = mod:NewTimer("target", 20, 72004, { default = C.RoleFilter("tank", "healer") })
local timer7 = mod:NewTimer("next", 38, 72034)
local timer8 = mod:NewTimer("next", 38, 72091)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start(10.8 - delay)
    timer7:Start(12.8 - delay)
    timer5:Start(0.4 - delay)
end

mod:On("SPELL_CAST_START", { 72096, 72034 }, function(self, args)
    warn2:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_START", { 72095, 72091 }, function(self, args)
    warn3:Show()
    timer8:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 72104, 72090 }, function(self, args)
    warn1:Show()
end)

mod:On("SPELL_AURA_APPLIED", { 72098, 72004 }, function(self, args)
    warn4:Show(args and args.destName, args and args.amount or 1)
    timer5:Start()
    timer6:Start(nil, args and args.destName)
end)

mod:On("SPELL_AURA_REMOVED", { 72098, 72004 }, function(self, args)
    timer6:Stop(args and args.destName)
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 72098, 72004 }, function(self, args)
    warn4:Show(args and args.destName, args and args.amount or 1)
    timer5:Start()
    timer6:Start(nil, args and args.destName)
end)
end)

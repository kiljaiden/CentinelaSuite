-- Centinela 6: TK_VoidReaver (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-TheEye/VoidReaver.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("TK_VoidReaver", "TK", function()
local mod = C:NewMod("TK_VoidReaver")
mod:SetInstance("TK", "puentes")
mod:SetBerserk(600)

local warn1 = mod:NewAnnounce("target", 34172)
local warn2 = mod:NewAnnounce("spell", 25778)
local warn3 = mod:NewAnnounce("spell", 34162)
local spec4 = mod:NewSpecial("spell", 34172)
local say5 = mod:NewSay(34172)
local timer6 = mod:NewTimer("cd", 20, 25778, { default = C.RoleFilter("tank") })
local timer7 = mod:NewTimer("cd", 13, 34162)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start()
end

mod:On("SPELL_CAST_SUCCESS", { 34172 }, function(self, args)
    if args:IsPlayer() then spec4:Show() end
    if args:IsPlayer() then say5:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_CAST_SUCCESS", { 34162 }, function(self, args)
    warn3:Show()
    timer7:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 25778 }, function(self, args)
    warn2:Show()
    timer6:Start()
end)
end)

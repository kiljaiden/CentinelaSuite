-- Centinela 6: ULD_Hodir (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Ulduar/Hodir.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("ULD_Hodir", "ULD", function()
local mod = C:NewMod("ULD_Hodir")
mod:SetInstance("ULD", "guardianes")
mod:SetBerserk(475)
mod:SetYells({
    enUS = { YellKill = "I... I am released from his grasp... at last." },
    esES = { YellKill = "Estoy... estoy libre de sus garras... al fin." },
})
mod:SetKillYell("YellKill")

local warn1 = mod:NewAnnounce("target", 65123)
local spec2 = mod:NewSpecial("spell", 61968)
local spec3 = mod:NewSpecial("you", 65123)
local say4 = mod:NewSay(65123)
local spec5 = mod:NewSpecial("move", 62188)
local timer6 = mod:NewTimer("cast", 9, 61968)
local timer7 = mod:NewTimer("active", 20, 63512)
local timer8 = mod:NewTimer("cd", 48, 61968)

function mod:OnCombatStart(delay)
    local args = nil
    timer8:Start(63 - delay)
end

mod:On("SPELL_CAST_START", { 61968 }, function(self, args)
    timer6:Start()
    spec2:Show()
    timer8:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 62478, 63512 }, function(self, args)
    timer7:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 65123, 65133 }, function(self, args)
    if args:IsPlayer() then spec3:Show() end
    if args:IsPlayer() then say4:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_DAMAGE", { 62038, 62188 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec5_Show", 4) then spec5:Show() end
end)
end)

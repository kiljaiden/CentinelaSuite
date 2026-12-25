-- Centinela 6: AZE_Ysondre (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Azeroth/Ysondre.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("AZE_Ysondre", "AZE", function()
local mod = C:NewMod("AZE_Ysondre")
mod:SetInstance("AZE")
mod:SetYells({
    enUS = { Pull = "The strands of LIFE have been severed! The Dreamers must be avenged!" },
    esES = { Pull = "¡Los hilos de la VIDA se han roto! ¡Tenemos que vengar a los Soñadores!" },
})
mod:SetPullYell("Pull")

local warn1 = mod:NewAnnounce("stack", 24818, { default = C.RoleFilter("tank") })
local warn2 = mod:NewAnnounce("spell", 24819)
local spec3 = mod:NewSpecial("spell", 24814)
local timer4 = mod:NewTimer("cd", 16, 24814)
local timer5 = mod:NewTimer("cd", 13.4, 24819)

function mod:OnCombatStart(delay)
    local args = nil
    timer4:Start(18.4 - delay)
end

mod:On("SPELL_CAST_SUCCESS", { 24814 }, function(self, args)
    spec3:Show()
    timer4:Start()
end)

mod:On("SPELL_AURA_APPLIED", { 24818 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)

mod:On("UNIT_SPELLCAST_SUCCEEDED", { 24819 }, function(self, args)
    if self:Throttle("warn2_Show", 5) then warn2:Show() end
    if self:Throttle("timer5_Start", 5) then timer5:Start() end
end)

mod:On("SPELL_AURA_APPLIED_DOSE", { 24818 }, function(self, args)
    warn1:Show(args and args.destName, args and args.amount or 1)
end)
end)

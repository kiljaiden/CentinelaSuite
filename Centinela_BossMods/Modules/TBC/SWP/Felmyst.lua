-- Centinela 6: SWP_Felmyst (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Sunwell/Felmyst.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SWP_Felmyst", "SWP", function()
local mod = C:NewMod("SWP_Felmyst")
mod:SetInstance("SWP", "patio")
mod:SetBerserk(500)
mod:SetYells({
    enUS = { AirPhase = "I am stronger than ever before!", Breath = "takes a deep breath." },
    esES = { AirPhase = "¡Soy más fuerte que nunca!", Breath = "respira hondo." },
})

local warn1 = mod:NewAnnounce("target", 45402)
local spec2 = mod:NewSpecial("spell", 45855, { default = C.RoleFilter("healer") })
local spec3 = mod:NewSpecial("taunt", 45866)
local spec4 = mod:NewSpecial("you", 45402)
local spec5 = mod:NewSpecial("spell", 45717)
local timer6 = mod:NewTimer("cast", 1, 45855)
local timer7 = mod:NewTimer("cd", 32.97, 45855)
local timer8 = mod:NewTimer("cd", 27.08, 45866, { default = C.RoleFilter("healer") })
local timer9 = mod:NewTimer("target", 10, 45866, { default = C.RoleFilter("tank") })
local timer10 = mod:NewTimer("cd", 30, 45665)
local timer11 = mod:NewTimer("cd", 17, 45717)

function mod:OnCombatStart(delay)
    local args = nil
    timer7:Start()
    timer8:Start(15.2 - delay)
    timer10:Start(46 - delay)
end

mod:On("SPELL_AURA_APPLIED", { 45866 }, function(self, args)
    timer9:Start(nil, args and args.destName)
    if not args:IsPlayer() then spec3:Show(args and args.destName) end
end)

mod:On("SPELL_SUMMON", { 45392 }, function(self, args)
    warn1:Show((args and args.destName))
    spec4:Show()
end)

mod:On("SPELL_CAST_START", { 45855 }, function(self, args)
    timer6:Start()
    timer7:Start()
    spec2:Show()
end)

mod:On("SPELL_CAST_START", { 45866 }, function(self, args)
    timer8:Start()
end)

mod:OnYell("AirPhase", function(self)
    local args = nil
    timer7:Stop()
    timer11:Start(42)
end)

mod:OnEmote("Breath", function(self)
    local args = nil
    spec5:Show()
    timer11:Start()
end)
end)

-- Centinela 6: SSC_Vashj (generado por tools/gen_jefes6.js desde DBM 3.3.5 (DBM-Serpentshrine/Vashj.lua); no editar a mano)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("SSC_Vashj", "SSC", function()
local mod = C:NewMod("SSC_Vashj")
mod:SetInstance("SSC", "vashj")
mod:SetYells({
    enUS = { DBM_VASHJ_YELL_PHASE2 = "The time is now! Leave none standing!", DBM_VASHJ_YELL_PHASE3 = "You may want to take cover." },
    esES = { DBM_VASHJ_YELL_PHASE2 = "¡Ha llegado el momento! ¡Que no quede ni uno en pie!", DBM_VASHJ_YELL_PHASE3 = "Os vendrá bien cubriros." },
})
mod:SetLocale({
    enUS = { SpecWarnElemental = "Tainted Elemental - Switch!", TimerElementalActive = "Elemental Active" },
    esES = { SpecWarnElemental = "Elemental corrupto - ¡cambia de objetivo!", TimerElementalActive = "Elemental corrupto activo" },
})

local warn1 = mod:NewAnnounce("target", 38280)
local warn2 = mod:NewAnnounce("spell", 38316)
local warn3 = mod:NewAnnounce("phase", nil, { key = "phase2_3", text = "2" })
local warn4 = mod:NewAnnounce("phase", nil, { key = "phase3_4", text = "3" })
local spec5 = mod:NewSpecial("run", 38280)
local say6 = mod:NewSay(38280)
local spec7 = mod:NewSpecial("custom", nil, { key = "custom_SpecWarnElemental", text = function(m) return m.L.SpecWarnElemental end })
local spec8 = mod:NewSpecial("move", 38575)
local timer9 = mod:NewTimer("cd", 20, 38316)
local timer10 = mod:NewTimer("target", 20, 38280)
local timer11 = mod:NewTimer("cd", 10, 38280)
local timer12 = mod:NewTimer("cd", 10, 38509)
local timer13 = mod:NewTimer("custom", 15, 39088, { key = "custom_TimerElementalActive", text = function(m) return m.L.TimerElementalActive end })

function mod:OnCombatStart(delay)
    local args = nil
    timer9:Start(30 - delay)
    timer11:Start()
    timer12:Start()
end

mod:On("SPELL_AURA_APPLIED", { 38280 }, function(self, args)
    timer10:Start(nil, args and args.destName)
    timer11:Start()
    if args:IsPlayer() then spec5:Show() end
    if args:IsPlayer() then say6:Say() end
    if not args:IsPlayer() then warn1:Show((args and args.destName)) end
end)

mod:On("SPELL_AURA_APPLIED", { 38575 }, function(self, args)
    if args:IsPlayer() and self:Throttle("spec8_Show", 2.5) then spec8:Show() end
end)

mod:On("SPELL_AURA_REMOVED", { 38280 }, function(self, args)
    timer10:Stop(args and args.destName)
end)

mod:On("SPELL_CAST_START", { 38253 }, function(self, args)
    spec7:Show()
    timer13:Start()
end)

mod:On("SPELL_CAST_SUCCESS", { 38316 }, function(self, args)
    timer9:Start()
    warn2:Show()
end)

mod:On("SPELL_CAST_SUCCESS", { 38509 }, function(self, args)
    timer12:Start()
end)

mod:OnYell("DBM_VASHJ_YELL_PHASE2", function(self)
    local args = nil
    warn3:Show("2")
    timer9:Stop()
    timer11:Stop()
    timer12:Stop()
end)

mod:OnYell("DBM_VASHJ_YELL_PHASE3", function(self)
    local args = nil
    warn4:Show("3")
    timer9:Start(30)
    timer11:Start()
    timer12:Start()
end)
end)

-- Centinela 6: RS_Saviana (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RS_Saviana", "RS", function()
local UnitDebuff = C.API.UnitDebuff
-- Saviana Ragefire
local mod = C:NewMod("RS_Saviana")
mod:SetInstance("RS", "tenientes")

local ENRAGE        = 78722
local CONFLAGRATION = { 74452, 74453, 74454, 74455, 74456 }

local warnEnrage  = mod:NewAnnounce("spell", ENRAGE)
local warnConflag = mod:NewAnnounce("target", 74452)
local specEnrage  = mod:NewSpecial("dispel", ENRAGE, { default = false })
local specConflag = mod:NewSpecial("you", 74452)
local timerEnrage = mod:NewTimer("cd", 24, ENRAGE)
local timerConflag = mod:NewTimer("next", 66, 74452)
local sayConflag  = mod:NewSay(74452)

function mod:OnCombatStart(delay)
    timerEnrage:Start(15 - delay)
    timerConflag:Start(35 - delay)
end

mod:On("SPELL_AURA_APPLIED", ENRAGE, function(self, args)
    warnEnrage:Show()
    specEnrage:Show(args.destName)
    timerEnrage:Start()
end)

mod:On("SPELL_AURA_APPLIED", CONFLAGRATION, function(self, args)
    warnConflag:CombinedShow(0.5, args.destName)
    if args:IsPlayer() then specConflag:Show(); sayConflag:Say() end
    if self:Throttle("conflag", 10) then timerConflag:Start() end
end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(74453, { default = true, kind = "aura", key = "beacon", ids = { 74453 }, color = { 1, 0.35, 0.3 } })
mod:Circle(78722, { default = false, kind = "after", key = "enrage", ids = { 78722 }, dur = 10, color = { 1, 0.75, 0.2 } })
end)

-- Centinela 6: RS_Zarithrian (hecho a mano; fuente tools/jefes_a_mano, envuelto por tools/gen_jefes6.js)
-- luacheck: ignore 211 212 311 631
local C = Centinela
C:DeclareMod("RS_Zarithrian", "RS", function()
local UnitDebuff = C.API.UnitDebuff
-- General Zarithrian
local mod = C:NewMod("RS_Zarithrian")
mod:SetInstance("RS", "tenientes")
mod:SetLocale({
    enUS = { ADDS = "Onyx Flamecallers" },
    esES = { ADDS = "Clamallamas de ónice" },
})
mod:SetYells({
    enUS = { adds = "Turn them to ash, minions!" },
    esES = { adds = "¡Reducidlos a cenizas, esbirros!" },
})

local CLEAVE_ARMOR = 74367
local ROAR         = 74384

local warnCleave = mod:NewAnnounce("stack", CLEAVE_ARMOR)
local warnRoar   = mod:NewAnnounce("cast", ROAR)
local warnAdds   = mod:NewAnnounce("adds", nil, { key = "warn_adds", text = function(m) return m.L.ADDS end })
local specCleave = mod:NewSpecial("taunt", CLEAVE_ARMOR, { default = false })
local timerRoar  = mod:NewTimer("cd", 30, ROAR)
local timerAdds  = mod:NewTimer("next", 45, nil, { key = "timer_adds", text = function(m) return m.L.ADDS end,
                                icon = "Interface\\Icons\\Spell_Fire_Elemental_Totem" })

function mod:OnCombatStart(delay)
    timerRoar:Start(14 - delay)
    timerAdds:Start(15 - delay)
end

mod:OnYell("adds", function(self)
    warnAdds:Show()
    timerAdds:Start()
end)

mod:On("SPELL_AURA_APPLIED_DOSE", CLEAVE_ARMOR, function(self, args)
    local amount = args.amount or 1
    if amount >= 2 then warnCleave:Show(args.destName, amount) end
    if amount >= 4 and not args:IsPlayer() and C.IsTank("player") then specCleave:Show(args.destName) end
end)

mod:On("SPELL_CAST_START", ROAR, function(self)
    warnRoar:Show()
    timerRoar:Start()
end)

-- (6.0) circulos sobre la cabeza de las habilidades del jefe (antes: barras de banda de la 5.0)
mod:Circle(74367, { default = true, kind = "aura", key = "cleave", ids = { 74367 }, color = { 1, 0.35, 0.3 } })
mod:Circle(74384, { default = false, kind = "cast", key = "roar", ids = { 74384 }, dur = 1.5, color = { 1, 0.75, 0.2 } })
end)
